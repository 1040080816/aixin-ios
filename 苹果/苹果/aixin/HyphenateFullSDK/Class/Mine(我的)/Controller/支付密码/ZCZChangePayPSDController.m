//
//  ZCZChangePayPSDController.m
//  hongbao
//
//  Created by admin on 2017/11/15.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZChangePayPSDController.h"

@interface ZCZChangePayPSDController ()<ZCZTextFieldDelegate>
{
    NSInteger _flag;
}
@end

@implementation ZCZChangePayPSDController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"支付密码";
    
    _payPsdMainView.layer.masksToBounds = YES;
    _payPsdMainView.layer.borderWidth = 1;
    _payPsdMainView.layer.borderColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0].CGColor;//RGB(129, 194, 248).CGColor;
    
    _payPsdTF_one.ZCZ_delegate = self;
    _payPsdTF_two.ZCZ_delegate = self;
    _payPsdTF_three.ZCZ_delegate = self;
    _payPsdTF_four.ZCZ_delegate = self;
    _payPsdTF_five.ZCZ_delegate = self;
    _payPsdTF_six.ZCZ_delegate = self;
    
    [_payPsdTF_one addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
    [_payPsdTF_two addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
    [_payPsdTF_three addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
    [_payPsdTF_four addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
    [_payPsdTF_five addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
    [_payPsdTF_six addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
    
    //[self createView];
}

-   (void)createView
{
    _flag=0;
    
    [self checkIsEditAction];
    
    self.navigationItem.rightBarButtonItem = ({
        BlockButton *naviBtn = [BlockButton buttonWithType:UIButtonTypeCustom];
        if (self.isAddPsd==1) {
            [naviBtn setTitle:@"确定" forState:UIControlStateNormal];
        }
        else
        {
            [naviBtn setTitle:@"下一步" forState:UIControlStateNormal];
            self.setLabel.text=@"请输入旧6位数字支付密码";
        }
        naviBtn.frame = CGRectMake(0,0,40,20);
        [naviBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        naviBtn.titleLabel.font = [MyTool FONT:14];
        
        WS(weakSelf)
        naviBtn.block = ^(BlockButton *btn) {
            if (self.isAddPsd==1) {
                [weakSelf addPayPsdAction];
            }
            else
            {
                if (_flag==0) {
                    
                    if ([self.payPsdTF_six.text isEqualToString:@""]) {
                        [self showHint:@"请输入旧6位数字支付密码"];
                    }
                    else
                    {
                        _flag=1;
                        [btn setTitle:@"确定" forState:UIControlStateNormal];
                        self.setLabel.text=@"请输入新6位数字支付密码";
                        
                        [self.view endEditing:NO];
                        
                        [DHKeyWindow() endEditing:NO];
                        
                        self.oldPayPsdStr=[NSString stringWithFormat:@"%@%@%@%@%@%@",_payPsdTF_one.text,_payPsdTF_two.text,_payPsdTF_three.text,_payPsdTF_four.text,_payPsdTF_five.text,_payPsdTF_six.text];
                        
                        _payPsdTF_one.text=@"";
                        _payPsdTF_two.text=@"";
                        _payPsdTF_three.text=@"";
                        _payPsdTF_four.text=@"";
                        _payPsdTF_five.text=@"";
                        _payPsdTF_six.text=@"";
                        
                        _payPsdTF_one.enabled=YES;
                        _payPsdTF_two.enabled=YES;
                        _payPsdTF_three.enabled=YES;
                        _payPsdTF_four.enabled=YES;
                        _payPsdTF_five.enabled=YES;
                        _payPsdTF_six.enabled=YES;
                        
                        [self checkIsEditAction];
                    }
                }
                else
                {
                    [weakSelf addPayPsdAction];
                }
            }
        };
        
        UIBarButtonItem * naviButtonItem = [[UIBarButtonItem alloc] initWithCustomView:naviBtn];
        naviButtonItem;
    });
}

-(void)setEnableWithInteger:(NSInteger)integer{
    _payPsdTF_one.userInteractionEnabled = NO;
    _payPsdTF_two.userInteractionEnabled= NO;
    _payPsdTF_three.userInteractionEnabled = NO;
    _payPsdTF_four.userInteractionEnabled = NO;
    _payPsdTF_five.userInteractionEnabled = NO;
    _payPsdTF_six.userInteractionEnabled= NO;
    if (integer == 1) {
        _payPsdTF_one.userInteractionEnabled = YES;
        [_payPsdTF_one becomeFirstResponder];
    }else if (integer == 2) {
        _payPsdTF_two.userInteractionEnabled = YES;
        [_payPsdTF_two becomeFirstResponder];
    }else if (integer == 3) {
        _payPsdTF_three.userInteractionEnabled = YES;
        [_payPsdTF_three becomeFirstResponder];
    }else if (integer == 4) {
        _payPsdTF_four.userInteractionEnabled = YES;
        [_payPsdTF_four becomeFirstResponder];
    }else if (integer == 5) {
        _payPsdTF_five.userInteractionEnabled = YES;
        [_payPsdTF_five becomeFirstResponder];
    }else if (integer == 6) {
        _payPsdTF_six.userInteractionEnabled = YES;
        [_payPsdTF_six becomeFirstResponder];
    }
}

-(void)ZCZTextFieldDeleteBackward:(ZCZTextField *)textField{
    
    if (![MyTool isNULL:_payPsdTF_six.text]) {
        _payPsdTF_six.text = nil;
        
        [self setEnableWithInteger:6];
    }else if (![MyTool isNULL:_payPsdTF_five.text]) {
        _payPsdTF_five.text = nil;
        
        [self setEnableWithInteger:5];
    }else if (![MyTool isNULL:_payPsdTF_four.text]) {
        _payPsdTF_four.text = nil;
        
        [self setEnableWithInteger:4];
    }else if (![MyTool isNULL:_payPsdTF_three.text]) {
        _payPsdTF_three.text = nil;
        
        [self setEnableWithInteger:3];
    }else if (![MyTool isNULL:_payPsdTF_two.text]) {
        _payPsdTF_two.text = nil;
        
        [self setEnableWithInteger:2];
    }else if (![MyTool isNULL:_payPsdTF_one.text]) {
        _payPsdTF_one.text = nil;
        
        [self setEnableWithInteger:1];
    }
}

#pragma mark - 键盘开始响应
-(void)bottomKeywordAction{
    [self checkIsEditAction];
}

-(void)checkIsEditAction{
    
    if ([MyTool isNULL:_payPsdTF_one.text]&&(_payPsdTF_one.text.length<1)) {
        [self setEnableWithInteger:1];
        return;
    }
    if ([MyTool isNULL:_payPsdTF_two.text]&&(_payPsdTF_two.text.length<1)) {
        [self setEnableWithInteger:2];
        return;
    }
    if ([MyTool isNULL:_payPsdTF_three.text]&&(_payPsdTF_three.text.length<1)) {
        [self setEnableWithInteger:3];
        return;
    }
    if ([MyTool isNULL:_payPsdTF_four.text]&&(_payPsdTF_four.text.length<1)) {
        [self setEnableWithInteger:4];
        return;
    }
    if ([MyTool isNULL:_payPsdTF_five.text]&&(_payPsdTF_five.text.length<1)) {
        [_payPsdTF_five becomeFirstResponder];
        [self setEnableWithInteger:5];
        return;
    }
    if ([MyTool isNULL:_payPsdTF_six.text]&&(_payPsdTF_six.text.length<1)) {
        [self setEnableWithInteger:6];
        return;
    }else{
//        _payPsdTF_six.enabled = NO;
        [self.view endEditing:YES];
        [_payPsdTF_six resignFirstResponder];
        [self addPayPsdAction];
    }
}

//-(void)checkIsEditAction{
//    if ([MyTool isNULL:_payPsdTF_one.text]&&(_payPsdTF_one.text.length<1)) {
//        [_payPsdTF_one becomeFirstResponder];
//        _payPsdTF_one.enabled = YES;
//        return;
//    }else{
//        _payPsdTF_one.enabled = NO;
//    }
//    if ([MyTool isNULL:_payPsdTF_two.text]&&(_payPsdTF_two.text.length<1)) {
//        [_payPsdTF_two becomeFirstResponder];
//        _payPsdTF_two.enabled = YES;
//        return;
//    }else{
//        _payPsdTF_two.enabled = NO;
//    }
//    if ([MyTool isNULL:_payPsdTF_three.text]&&(_payPsdTF_three.text.length<1)) {
//        [_payPsdTF_three becomeFirstResponder];
//        _payPsdTF_three.enabled = YES;
//        return;
//    }else{
//        _payPsdTF_three.enabled = NO;
//    }
//    if ([MyTool isNULL:_payPsdTF_four.text]&&(_payPsdTF_four.text.length<1)) {
//        [_payPsdTF_four becomeFirstResponder];
//        _payPsdTF_four.enabled = YES;
//        return;
//    }else{
//        _payPsdTF_four.enabled = NO;
//    }
//    if ([MyTool isNULL:_payPsdTF_five.text]&&(_payPsdTF_five.text.length<1)) {
//        [_payPsdTF_five becomeFirstResponder];
//        _payPsdTF_five.enabled = YES;
//        return;
//    }else{
//        _payPsdTF_five.enabled = NO;
//    }
//    if ([MyTool isNULL:_payPsdTF_six.text]&&(_payPsdTF_six.text.length<1)) {
//        [_payPsdTF_six becomeFirstResponder];
//        _payPsdTF_six.enabled = YES;
//        return;
//    }else{
//        _payPsdTF_six.enabled = NO;
//    }
//}

#pragma mark - 开始添加或者修改密码
-(void)addPayPsdAction{
    NSString *payPsdStr = [NSString stringWithFormat:@"%@%@%@%@%@%@",_payPsdTF_one.text,_payPsdTF_two.text,_payPsdTF_three.text,_payPsdTF_four.text,_payPsdTF_five.text,_payPsdTF_six.text];
    WS(weakSelf)
    if (_isAddPsd==0) {
        [MyAPI AppAddPayPsd:payPsdStr WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [SVProgressHUD showSuccessWithStatus:@"设置成功"];
                dAppManager.currentUser.isPayPwd = 1;
                [dAppManager saveToUSERDEFAULT];
                [weakSelf.navigationController popViewControllerAnimated:YES];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showInfoWithStatus:@"设置失败"];
        }];
    }else if (_isAddPsd==2) {
        if (self.loginPwd.length > 0) {
            [MyAPI AppForgetPayPsd:payPsdStr WithLoginPwd:self.loginPwd WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
                if (retmodel.retSuccess) {
                    [SVProgressHUD showSuccessWithStatus:@"修改成功"];
                    [weakSelf.navigationController popToViewController:weakSelf.navigationController.viewControllers[weakSelf.navigationController.viewControllers.count-3] animated:YES];
                }else{
                    [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
                    [weakSelf.navigationController popViewControllerAnimated:NO];
                }
            } WithFailure:^(NSError * _Nonnull error) {
                [SVProgressHUD showErrorWithStatus:@"请求失败"];
                [weakSelf.navigationController popViewControllerAnimated:NO];
            }];
            return;
        }
        [MyAPI AppForgetPayPsd:payPsdStr WithPhoneCode:self.authCode WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [SVProgressHUD showSuccessWithStatus:@"修改成功"];
                [weakSelf.navigationController popToViewController:weakSelf.navigationController.viewControllers[weakSelf.navigationController.viewControllers.count-3] animated:YES];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
                [weakSelf.navigationController popViewControllerAnimated:NO];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"请求失败"];
            [weakSelf.navigationController popViewControllerAnimated:NO];
        }];
    }else{
        [MyAPI AppChangePayPsd:payPsdStr WithOldPayPsdStr:_oldPayPsdStr WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [SVProgressHUD showSuccessWithStatus:@"修改成功"];
                [weakSelf.navigationController popToViewController:weakSelf.navigationController.viewControllers[weakSelf.navigationController.viewControllers.count-3] animated:YES];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
                [weakSelf.navigationController popViewControllerAnimated:NO];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"请求失败"];
        }];
    }
}

@end
