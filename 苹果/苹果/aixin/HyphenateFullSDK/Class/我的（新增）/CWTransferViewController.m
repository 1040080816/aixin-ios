//
//  CWTransferViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWTransferViewController.h"
#import "ZCZChangePayPSDController.h"
#import "ZCZSixPsdView.h"
#import "ForgetPdViewController.h"

@interface CWTransferViewController ()<UITextFieldDelegate>
{
    UILabel* _ktLabel;
}
@property (nonatomic,strong) ZCZSixPsdView * pwdView;
@end

@implementation CWTransferViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"转账";
    
    self.moneyTF.delegate = self;
    [self.userIcon sd_setImageWithURL:[NSURL URLWithString:self.userModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    self.userNameLB.text = [NSString stringWithFormat:@"%@",self.userModel.nickName];

    // Do any additional setup after loading the view from its nib.
}

-(ZCZSixPsdView *)pwdView{
    if (!_pwdView) {
        _pwdView = [[ZCZSixPsdView alloc]initCreateViewWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
        __weak typeof(self) weakSelf = self;
        _pwdView.sixPsdView_sureAction = ^(NSString *payPsdStr) {
            [weakSelf sureMethod:payPsdStr];
        };
        _pwdView.sixPsdView_forgetPwdAction = ^{
            ForgetPdViewController *vc = [[ForgetPdViewController alloc]init];
            vc.isPayPsd = YES;
            [weakSelf.navigationController pushViewController:vc animated:YES];
        };
    }
    return _pwdView;
}


-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string  {

    if (textField == _moneyTF) {
        NSLog(@"判断是否执行");
        if (textField.text.length > 10) {
            return range.location < 11;
        }else{
            BOOL isHaveDian = YES;
            if ([textField.text rangeOfString:@"."].location==NSNotFound) {
                isHaveDian=NO;
            }
            if ([string length]>0){
                unichar single=[string characterAtIndex:0];//当前输入的字符13
                if ((single >='0' && single<='9') || single=='.')//数据格式正确
                {
                    //首字母不能为小数点
                    if([textField.text length]==0){
                        if(single == '.'){
                            NSLog(@"手指母为点");
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            textField.text = @"0.";
                            return NO;

                        }
                    }
                    if([textField.text length]==1 && [textField.text isEqualToString:@"0"]){
                        if(single != '.'){
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            return NO;

                        }
                    }
                    if (single=='.')
                    {
                        if(!isHaveDian)//text中还没有小数点
                        {
                            isHaveDian=YES;
                            return YES;
                        }else
                        {
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            return NO;
                        }
                    }
                    else
                    {
                        if (isHaveDian)//存在小数点
                        {
                            //判断小数点的位数
                            NSRange ran=[textField.text rangeOfString:@"."];
                            NSInteger tt=range.location-ran.location;
                            if (tt <= 2){
                                return YES;
                            }else{
                                return NO;
                            }
                        }
                        else
                        {
                            return YES;
                        }
                    }
                }else{//输入的数据格式不正确
                    [textField.text stringByReplacingCharactersInRange:range withString:@""];
                    return NO;
                }
            }
            else
            {
                return YES;
            }
        }

    }else{
        return YES;
    }
}

- (IBAction)zhuangzhangMethod:(id)sender {
    if (dAppManager.currentUser.isPayPwd != 1) {
        ZCZChangePayPSDController * payPSDVC = [[ZCZChangePayPSDController alloc]init];
        payPSDVC.isAddPsd = 0;
        [self.navigationController pushViewController:payPSDVC animated:YES];
        return;
    }
    if (self.moneyTF.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入转账金额"];
        return;
    }
    if ([self.moneyTF.text integerValue] <= 0) {
        [SVProgressHUD showInfoWithStatus:@"转账金额必须大于0"];
        return;
    }
    [self.view endEditing:YES];
    [self.pwdView show];
}

-(void)sureMethod:(NSString *)paypwd{
    WS(weakSelf)
    [SVProgressHUD showWithStatus:@"正在转账..."];
    [MyAPI AppTranforMoneyWithPayPassword:paypwd WithFriendUserId:[self.userModel.userid stringByReplacingOccurrencesOfString:@"-aixin" withString:@""] WithMoney:_moneyTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [SVProgressHUD dismiss];
        
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [SVProgressHUD showSuccessWithStatus:@"转账成功"];
            
            [weakSelf sendMsg:weakSelf.moneyTF.text WithNameId:weakSelf.userModel.userid];
            
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"error=%@",error);
        [SVProgressHUD dismiss];
    }];
}

-(void)sendMsg:(NSString *)money WithNameId:(NSString *)nameId{
    
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[nameId stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:@"turn",@"msgType",money,@"money",@"对方已收到转账",@"MsgContent",peopleModel.nickname,@"nickname", peopleModel.avatarUrl,@"avatarurl",peopleModel.phone,@"phone",nil];
    [self.delegate TransforDelegateWithParams:params];
}

#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
            weakSelf.userModel = dAppManager.currentUser;
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
        
//        NSDictionary *dic = (NSDictionary *)json;
//        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//        NSLog(@"---------%@",dic);
//        if ([result isEqualToString:@"0"]){
//            ZCZUserModel *model = [ZCZUserModel mj_objectWithKeyValues:[dic objectForKey:@"obj"]];
//            weakSelf.userModel = model;
//            [MyTool saveUserModel:model];
//        }else{
//            
//            [MBProgressHUD showError:message];
//        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
