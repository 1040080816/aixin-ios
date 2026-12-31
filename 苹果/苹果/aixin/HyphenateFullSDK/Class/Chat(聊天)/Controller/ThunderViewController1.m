//
//  ThunderViewController1.m
//  hongbao
//
//  Created by luoping on 2017/4/10.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ThunderViewController1.h"
#import "continueTimeVC.h"
#import "MyAPI.h"
@interface ThunderViewController1 ()<UITextFieldDelegate>

@end

@implementation ThunderViewController1

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configUI];
}

-(void)configUI{
    self.navigationItem.title = @"房间设置";
    self.createRoomBtn.layer.cornerRadius = 10;
    self.createRoomBtn.layer.masksToBounds = YES;
    self.xufeiBtn.layer.cornerRadius = 10;
    self.xufeiBtn.layer.masksToBounds = YES;
     [self.roomCardNum setEnabled:NO];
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
    self.roomName.text = self.roomNameString;
    self.redPackageNum.text = self.redPackageNumString;
    self.money.text = self.moneyString;
    self.roomCardNum.text = self.timeString;
    self.roomPd.text = self.roomPdString;
     [self.roomPd setEnabled:NO];
    self.roomPd.textColor = [UIColor lightGrayColor];
    self.roomCardNum.textColor = [UIColor lightGrayColor];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newtime1:) name:@"newtime1" object:nil];
}
//加时间的通知
-(void)newtime1:(NSNotification *)not{
    NSMutableString *time1 = [NSMutableString stringWithFormat:@"%@",self.timeString];
    NSRange r1 = [time1 rangeOfString:@"还剩:"];
    [time1 deleteCharactersInRange:r1];
    int s122 = time1.intValue;
    NSString *time3 = not.object[@"time"];
    int s123 = time3.intValue;
    self.roomCardNum.text = [NSString stringWithFormat:@"还剩:%d",s122+s123];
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
        
    }else if (sender.tag == 2){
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
        }else if (redPackageNum1 <= 1){
            [MBProgressHUD showError:@"红包个数不能低于"];
        }else if (redPackageNum1 >1000){
            [MBProgressHUD showError:@"红包个数不能大于1000"];
        }else if (redPackageMoeny >1000000){
            [MBProgressHUD showError:@"红包金额不能大于1000000"];
        }else if (redPackageMoeny / redPackageNum1 < 0.00999999977){
            [MBProgressHUD showError:@"单个红包金额不能小于0.01"];
        }else if ([MyTool isContainsTwoEmoji:self.roomName.text]) {
            [MBProgressHUD showError:@"房间名称含有非凡字符"];
        }else{
            [self showHudInView:self.view hint:@"正在加载"];
            [MyAPI AppChangeRoomThunderWithName:self.roomName.text WithBagAmount:self.redPackageNum.text WithMoney:self.money.text WithMultiple:[NSString stringWithFormat:@"%.1f",self.num] WithCardNum:nil WithId:self.roomId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                [self hideHud];
                NSDictionary *dic = (NSDictionary *)json;
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                NSString *result = retmodel.retSuccess ? @"1" : @"0";
                NSString *message = retmodel.retMsg;
                if ([result boolValue] == YES){
                    [[NSNotificationCenter defaultCenter]postNotificationName:@"ChangeRoomInfo2" object:@{@"time":self.roomCardNum.text,@"roomName":self.roomName.text,@"money":self.money.text,@"bagAmount":self.redPackageNum.text,@"multiple":[NSString stringWithFormat:@"%.1f",self.num]}];

                    [[NSNotificationCenter defaultCenter]postNotificationName:@"ChangeRoomInfo" object:nil];
                    [self.navigationController popViewControllerAnimated:YES];
                    
                }else{
                    [MBProgressHUD showError:message];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                [self hideHud];
                [MBProgressHUD showError:@"连接超时"];
            }];

            
            
            
        }
        
    }else{
        continueTimeVC *vc = [continueTimeVC new];
        vc.roomId = self.roomId;
        vc.type = self.roomType;
        [self.navigationController pushViewController:vc animated:YES];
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

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
