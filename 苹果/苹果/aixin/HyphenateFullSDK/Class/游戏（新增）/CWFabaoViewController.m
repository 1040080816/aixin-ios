//
//  CWFabaoViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/20.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWFabaoViewController.h"
#import "SendSingleView.h"
#import "ZCZSixPsdView.h"
#import "ForgetPdViewController.h"
#import "ZCZChangePayPSDController.h"

@interface CWFabaoViewController ()<UITextFieldDelegate>
{
    UITextField* _moneyTF;
    
    UIScrollView* _scView;
    
    UITextField* _pointTF;
    
    UILabel* _priceLabel;
}
@property (nonatomic,strong) ZCZSixPsdView * pwdView;

///**雷点*/
//@property (nonatomic,copy) NSString *inputRayPointStr;

@property (nonatomic,assign) BOOL isEnableSendRed;

@end

@implementation CWFabaoViewController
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

-(void)sureMethod:(NSString *)paypwd{
    __weak typeof(self) weakSelf = self;
    [SVProgressHUD showWithStatus:@"正在发包..."];
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/redPacket/createMineRedPacket",mainUrl_Base] Param:@{@"type":@"1",@"thunderPoint":_pointTF.text,@"payPassword":paypwd,@"huanXinGroupId":self.huanxinGroupId,@"money":_moneyTF.text} Result:^(id obj, id  _Nullable responseObject) {
        
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            [SVProgressHUD dismiss];
            //[SVProgressHUD showSuccessWithStatus:@"发包成功"];
            if (weakSelf.block) {
                weakSelf.block();
            }
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"发包失败"];
    }];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"发红包";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    [self createView];
    
    _isEnableSendRed = YES;
    
    // Do any additional setup after loading the view from its nib.
}

#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
}

-(void)waitReloadEnableSendRed{
    _isEnableSendRed = YES;
}

-   (void)createView
{
    UIView* view2=[[UIView alloc] initWithFrame:CGRectMake(15, 30, SCREEN_WIDTH-30, 50)];
    view2.backgroundColor=[UIColor whiteColor];
    view2.layer.cornerRadius=5.0f;
    view2.layer.masksToBounds=YES;
    [self.view addSubview:view2];
    
    UILabel* label2=[[UILabel alloc] initWithFrame:CGRectMake(10, 0, 100, 50)];
    label2.text=@"总金额";
    [view2 addSubview:label2];
    
    _moneyTF=[[UITextField alloc] initWithFrame:CGRectMake(view2.frame.size.width/2, 15, view2.frame.size.width/2-40, 20)];
    _moneyTF.textAlignment=NSTextAlignmentRight;
    _moneyTF.font=[UIFont systemFontOfSize:15.0f];
    _moneyTF.placeholder=@"0.00";
    _moneyTF.keyboardType=UIKeyboardTypeNumberPad;
    [_moneyTF addTarget:self action:@selector(changedTextField:) forControlEvents:UIControlEventEditingChanged];
    [view2 addSubview:_moneyTF];
    
    UILabel* label22=[[UILabel alloc] initWithFrame:CGRectMake(view2.frame.size.width-35, 15, 20, 20)];
    label22.text=@"元";
    label22.textAlignment=NSTextAlignmentRight;
    [view2 addSubview:label22];
    
    UILabel* labell=[[UILabel alloc] initWithFrame:CGRectMake(15, CGRectGetMaxY(view2.frame)+10, SCREEN_WIDTH-30, 20)];
    labell.textColor=[UIColor grayColor];
    labell.font=[UIFont systemFontOfSize:13.0f];
    labell.text=[NSString stringWithFormat:@"红包发布范围：%@-%@元",self.moneyMin,self.moneyMax];
    [self.view addSubview:labell];
    
    UIView* view1=[[UIView alloc] initWithFrame:CGRectMake(15, CGRectGetMaxY(labell.frame)+20, SCREEN_WIDTH-30, 50)];
    view1.backgroundColor=[UIColor whiteColor];
    view1.layer.cornerRadius=5.0f;
    view1.layer.masksToBounds=YES;
    [self.view addSubview:view1];
    
    UILabel* label1=[[UILabel alloc] initWithFrame:CGRectMake(10, 0, 100, 50)];
    label1.text=@"红包个数";
    [view1 addSubview:label1];
    
    UILabel* label11=[[UILabel alloc] initWithFrame:CGRectMake(view1.frame.size.width/2, 15, view1.frame.size.width/2-15, 20)];
    label11.text=[NSString stringWithFormat:@"%@  个",self.amount];
    label11.textAlignment=NSTextAlignmentRight;
    [view1 addSubview:label11];
    
    UIView* view3=[[UIView alloc] initWithFrame:CGRectMake(15, CGRectGetMaxY(view1.frame)+20, SCREEN_WIDTH-30, 50)];
    view3.backgroundColor=[UIColor whiteColor];
    view3.layer.cornerRadius=5.0f;
    view3.layer.masksToBounds=YES;
    [self.view addSubview:view3];
    
    UILabel* label3=[[UILabel alloc] initWithFrame:CGRectMake(10, 0, 100, 50)];
    label3.text=@"雷数";
    [view3 addSubview:label3];
    
    _pointTF=[[UITextField alloc] initWithFrame:CGRectMake(view1.frame.size.width/2, 15, view1.frame.size.width/2-15, 20)];
    _pointTF.textAlignment=NSTextAlignmentRight;
    _pointTF.font=[UIFont systemFontOfSize:15.0f];
    _pointTF.placeholder=@"请输入雷点";
    _pointTF.delegate=self;
    _pointTF.keyboardType=UIKeyboardTypeNumberPad;
    [view3 addSubview:_pointTF];
    
    UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(15, CGRectGetMaxY(view3.frame)+10, SCREEN_WIDTH-30, 20)];
    label.textColor=[UIColor grayColor];
    label.font=[UIFont systemFontOfSize:13.0f];
    label.text=@"雷数存在0~9";
    [self.view addSubview:label];
    
    _priceLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(view3.frame)+50, SCREEN_WIDTH, 30)];
    _priceLabel.text=@"￥0.00";
    _priceLabel.textAlignment=NSTextAlignmentCenter;
    _priceLabel.font=[UIFont systemFontOfSize:30.0f];
    [self.view addSubview:_priceLabel];
    
    UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame=CGRectMake(15, CGRectGetMaxY(view3.frame)+120, SCREEN_WIDTH-30, 50);
    btn.backgroundColor=DH_Color_COLOR(221, 70, 49, 1);
    btn.layer.cornerRadius=5.0f;
    btn.layer.masksToBounds=YES;
    [btn setTitle:@"塞钱进红包" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font=[UIFont systemFontOfSize:15.0f];
    [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
    
    UILabel* tsLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(btn.frame)+20, SCREEN_WIDTH, 15)];
    tsLabel.text=@"未领取的红包，将3分钟后退款";
    tsLabel.textAlignment=NSTextAlignmentCenter;
    tsLabel.font=[UIFont systemFontOfSize:15.0f];
    [self.view addSubview:tsLabel];
}

-   (void)btnAct:(UIButton*)btn
{
    if ([_moneyTF.text isEqualToString:@""]) {
        [MBProgressHUD showError:@"请先输入红包金额"];
        return;
    }
    if ([_pointTF.text isEqualToString:@""]) {
        [MBProgressHUD showError:@"请先输入雷点"];
        return;
    }
    
    [self.view endEditing:YES];
    if (dAppManager.currentUser.isPayPwd != 1) {
        ZCZChangePayPSDController *vc = [[ZCZChangePayPSDController alloc]init];
        vc.isAddPsd = 0;
        [self.navigationController pushViewController:vc animated:YES];
    }
    else
    {
        //需要支付密码
        [self.pwdView show];
    }
}

-(void)changedTextField:(UITextField*)textField
{
    _priceLabel.text=[NSString stringWithFormat:@"￥%@",textField.text];
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    if (textField == _pointTF) {
        //这里的if时候为了获取删除操作,如果没有次if会造成当达到字数限制后删除键也不能使用的后果.
        if (range.length == 1 && string.length == 0) {
            return YES;
        }
        //so easy
        else if (_pointTF.text.length >= 1) {
            _pointTF.text = [textField.text substringToIndex:1];
            return NO;
        }
    }
    else
    {
        NSLog(@"判断是否执行");
        if (textField.text.length > 7) {
            return range.location < 8;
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
    }
    return YES;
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
