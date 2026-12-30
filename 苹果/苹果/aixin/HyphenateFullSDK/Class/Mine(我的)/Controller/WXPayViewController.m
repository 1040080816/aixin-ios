//
//  WXPayViewController.m
//  hongbao
//
//  Created by luoping on 2017/5/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "WXPayViewController.h"
#import "MyAPI.h"
#import "WXModel.h"

@interface WXPayViewController ()<UITextFieldDelegate>

@end

@implementation WXPayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"充值";
    [self.tf2 setEnabled:NO];
    self.tf1.keyboardType = UIKeyboardTypeDecimalPad;
    self.tf1.delegate = self;
    self.tf2.delegate = self;
    self.btn.layer.cornerRadius = 5;
    self.btn.layer.masksToBounds = YES;
    self.btn1.selected = YES;
    [self.tf1 addTarget:self action:@selector(change) forControlEvents:UIControlEventEditingChanged];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(endEditing1)];
    [self.view addGestureRecognizer:tap];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(notiAction1) name:@"paysuccess" object:nil];
     [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(notiAction2) name:@"payfail" object:nil];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(void)endEditing1{
    [self.view endEditing:YES];
}

-(void)notiAction1{
    [MBProgressHUD showSuccess:@"支付成功"];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"shop" object:nil];
    [self.navigationController popViewControllerAnimated:YES];
}
-(void)notiAction2{
    [MBProgressHUD showSuccess:@"支付失败"];
}
-(void)change{
    float f1 =  self.tf1.text.floatValue;
    self.tf2.text = [NSString stringWithFormat:@"%.2f",f1];
}
- (IBAction)payClick:(UIButton *)sender {
    
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string  {
    
    if (textField == self.tf1) {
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
      
    }else{
        return YES;
    }
    
}

@end
