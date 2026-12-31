//
//  ThunderViewController.m
//  hongbao
//
//  Created by luoping on 2017/4/10.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ThunderViewController.h"
#import "MyAPI.h"
#import "AppDelegate.h"
@interface ThunderViewController ()<UITextFieldDelegate>
@property (nonatomic,assign)float num;
@end

@implementation ThunderViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configUI];

}
-(void)configUI{
    self.num = 1;
    self.navigationItem.title = @"踩雷房间";
    self.createRoomBtn.layer.cornerRadius = 10;
    self.createRoomBtn.layer.masksToBounds = YES;
    self.peilvLabel.text = [NSString stringWithFormat:@"赔率:%.1f",self.num];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(endEdit)];
    [self.view addGestureRecognizer:tap];
    self.roomName.delegate = self;
    self.redPackageNum.delegate = self;
    self.money.delegate = self;
    self.roomCardNum.delegate = self;
    self.roomPd.delegate = self;
    self.roomName.font = [MyTool FONT:16];
    self.redPackageNum.font = [MyTool FONT:16];
    self.money.font = [MyTool FONT:16];
    self.redPackageNum.font = [MyTool FONT:16];
    self.peilvLabel.font = [MyTool FONT:16];
    self.roomCardNum.font = [MyTool FONT:16];
    self.roomPd.font = [MyTool FONT:16];
    self.createRoomBtn.titleLabel.font = [MyTool FONT:16];
    if (![MyTool JudgeIsEmpty:self.roomCardNumString]) {
        self.roomCardNum.text = self.roomCardNumString;
    }

}
//结束编辑
-(void)endEdit{
    [self.view endEditing:YES];
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
    self.scrollView.contentSize = CGSizeMake(SWidth,SHeight-64);
    [self.scrollView setContentOffset:CGPointMake(0,-64) animated:YES];
    //动画结束
    [UIView commitAnimations];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)btnClick:(UIButton *)sender {
    if (sender.tag == 0) {
        if (self.num <=1) {
             [MBProgressHUD showError:@"赔率不能小于1"];
        }else{
            self.num -= 0.5;
            self.peilvLabel.text = [NSString stringWithFormat:@"赔率:%.1f",self.num];
        }
    }else if (sender.tag == 1){
        if (self.num >= 5) {
            [MBProgressHUD showError:@"赔率不能大于5"];
        }else{
            self.num += 0.5;
            self.peilvLabel.text = [NSString stringWithFormat:@"赔率:%.1f",self.num];
        }

    }else{
        float redPackageNum1 = self.redPackageNum.text.floatValue;
        float redPackageMoeny = self.money.text.floatValue;
        if ([MyTool JudgeIsEmpty:self.roomName.text]) {
            [MBProgressHUD showError:@"请输入房间名称"];
        }else if ([MyTool JudgeIsEmpty:self.redPackageNum.text]) {
            [MBProgressHUD showError:@"请输入红包个数"];
        }else if ([MyTool JudgeIsEmpty:self.money.text]) {
            [MBProgressHUD showError:@"请输入红包金额"];
        }else if ([MyTool JudgeIsEmpty:self.roomCardNum.text]) {
            [MBProgressHUD showError:@"请输入房卡序列号"];
        }else if (redPackageMoeny / redPackageNum1 < 0.00999999977){
            [MBProgressHUD showError:@"单个红包金额不能小于0.01"];
        }else if (redPackageNum1 <= 1){
            
            [MBProgressHUD showError:@"红包个数不能低于2"];
        }else if (redPackageNum1 >1000){
            [MBProgressHUD showError:@"红包个数不能大于1000"];
        }else if (redPackageMoeny >1000000){
            [MBProgressHUD showError:@"红包金额不能大于1000000"];
        }else{
            NSString *username = [MyTool GetInfoWith:@"username"];
            NSString *peilv = [NSString stringWithFormat:@"%.1f",self.num];
            [self showHudInView:self.view hint:@"正在加载"];
          __weak typeof(self) weakself = self;
            [MyAPI AppCreateRoomThunderWithName:self.roomName.text WithBagAmount:self.redPackageNum.text WithMoney:self.money.text  WithMultiple:peilv WithRoomPwd:self.roomPd.text WithLoginName:username WithCardNum:self.roomCardNum.text WithType:homeName_CL  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                [self hideHud];
                NSDictionary *dic = (NSDictionary *)json;
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                NSString *result = retmodel.retSuccess ? @"1" : @"0";
                NSString *message = retmodel.retMsg;
                if ([result boolValue] == YES){
                    
                    [[NSNotificationCenter defaultCenter]postNotificationName:@"NewRoom" object:nil];
                    [weakself.navigationController popToRootViewControllerAnimated:NO];
                    AppDelegate *app = (AppDelegate *)[[UIApplication  sharedApplication] delegate];
                    app.mainController.selectedIndex = 0;
                    [app.mainController setRightImte];
                    
                }else{
                    [MBProgressHUD showError:message];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                [weakself hideHud];
                [MBProgressHUD showError:@"连接超时"];
            }];
            
            
        

        }

    }
}
-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
    self.scrollView.contentSize = CGSizeMake(SWidth,SHeight-64);
    [self.scrollView setContentOffset:CGPointMake(0,-64) animated:YES];
    //动画结束
    [UIView commitAnimations];
    return  YES;
}
-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string  {
    
    if (textField == self.money) {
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
        
    }else{
        return YES;
    }
}
- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    
    self.scrollView.contentSize = CGSizeMake(SWidth,SHeight +216);//原始滑动距离增加键盘高度
    CGPoint pt = [textField convertPoint:CGPointMake(0, 0) toView:self.scrollView];//把当前的textField的坐标映射到scrollview上
    if(self.scrollView.contentOffset.y-pt.y+64<=20 && textField != self.roomName)//判断最上面不要去滚动
        [self.scrollView setContentOffset:CGPointMake(0, pt.y-64-20) animated:YES];
    
    
}
@end
