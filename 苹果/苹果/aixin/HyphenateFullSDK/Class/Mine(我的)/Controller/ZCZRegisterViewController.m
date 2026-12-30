//
//  ZCZRegisterViewController.m
//  hongbao
//
//  Created by admin on 2017/12/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZRegisterViewController.h"

@interface ZCZRegisterViewController ()

@end


@implementation ZCZRegisterViewController{
    NSString *registerPhone;
    //1 找回密码
    NSInteger _flag;
    //
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleDefault;
}

- (IBAction)backAction:(UIButton *)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)getCodeAction:(UIButton *)sender {
    if (self.type==1) {
//        注册
        if (_phoneTF.text.length != 11) {
            [SVProgressHUD showInfoWithStatus:@"请输入11位手机号码"];
            return;
        }
        if (_txTF.text.length == 0 ) {
            [SVProgressHUD showInfoWithStatus:@"请输入图像验证码"];
            return;
        }
        WS(weakself)
        [MyAPI AppGetPhoneCodeWithPhone:self.phoneTF.text WithMark:@"register" WithCaptcha:_txTF.text WithRandoms:[NSString stringWithFormat:@"%d",self.num] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [weakself getVerifyCode];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后尝试"];
        }];
    }
    else
    {
        if (_forget_phoneTF.text.length != 11) {
            [SVProgressHUD showInfoWithStatus:@"请输入11位手机号码"];
            return;
        }
        if (_txTF2.text.length == 0 ) {
            [SVProgressHUD showInfoWithStatus:@"请输入图像验证码"];
            return;
        }
        WS(weakself)
        [MyAPI AppGetPhoneCodeWithPhone:self.forget_phoneTF.text WithMark:@"updatePwd" WithCaptcha:_txTF2.text WithRandoms:[NSString stringWithFormat:@"%d",self.num] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [weakself getVerifyCode];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后尝试"];
        }];
    }
}

- (IBAction)registerAction:(UIButton *)sender {
    if (self.type == 1) {
        if ([MyTool isNULL:_phoneTF.text]) {
            [SVProgressHUD showInfoWithStatus:_phoneTF.placeholder];
            return;
        }
        if (self.txTF.text.length == 0) {
            [SVProgressHUD showInfoWithStatus:self.txTF.placeholder];
            return;
        }
        if ([MyTool isNULL:_codeTF.text]) {
            [SVProgressHUD showInfoWithStatus:_codeTF.placeholder];
            return;
        }
        if ([MyTool isNULL:_nickNameTF.text]) {
            [SVProgressHUD showInfoWithStatus:_nickNameTF.placeholder];
            return;
        }
        
        if (_pwdTF.text.length < 6 || _pwdTF.text.length > 16) {
            [SVProgressHUD showInfoWithStatus:_pwdTF.placeholder];
            return;
        }

        [SVProgressHUD showWithStatus:@"正在注册..."];
        WS(weakSelf)
        [MyAPI AppRegisterWithPhone:self.phoneTF.text WithPassword:self.pwdTF.text WithAuthCode:self.codeTF.text WithInviteCode:nil WithnickName:self.nickNameTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [SVProgressHUD showSuccessWithStatus:retmodel.retMsg];
                [weakSelf dismissViewControllerAnimated:YES completion:nil];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [self hideHud];
            [SVProgressHUD showErrorWithStatus:@"注册失败"];
            NSLog(@"%@",error);
        }];
    }else{
        if ([MyTool isNULL:_forget_phoneTF.text]) {
            [SVProgressHUD showInfoWithStatus:_forget_phoneTF.placeholder];
            return;
        }
        if (self.txTF2.text.length == 0) {
            [SVProgressHUD showInfoWithStatus:self.txTF.placeholder];
            return;
        }
        if ([MyTool isNULL:_forget_codeTF.text]) {
            [SVProgressHUD showInfoWithStatus:_forget_codeTF.placeholder];
            return;
        }
        if (_forget_pwdTF.text.length < 6 || _forget_pwdTF.text.length > 16) {
            [SVProgressHUD showInfoWithStatus:_forget_pwdTF.placeholder];
            return;
        }
        WS(weakSelf);
        [MyAPI AppForGetPasswordWithPhone:self.forget_phoneTF.text WithpassWord:self.forget_pwdTF.text Withcode:self.forget_codeTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [SVProgressHUD showSuccessWithStatus:retmodel.retMsg];
                [weakSelf dismissViewControllerAnimated:YES completion:nil];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [weakSelf hideHud];
            [SVProgressHUD showInfoWithStatus:@"修改失败，请稍后重试"];
        }];
    }
}

-   (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    self.num = (arc4random() % 100000);
    if (self.type==1){
        [self.codeImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.num]]];
    }else{
        [self.codeImg2 sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.num]]];
    }
}

- (IBAction)getTXYZMMethod:(UIButton *)sender {
    
}



- (void)viewDidLoad {
    [super viewDidLoad];
    
    if (self.type == 1) {
        self.forgetView.hidden = YES;
    }else{
        self.contentView.hidden = YES;
        if (![MyTool isNULL:[MyTool getLastLoginUserName]]) {
            self.forget_phoneTF.text = [MyTool getLastLoginUserName];
        }
    }
    
    UITapGestureRecognizer * tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(getTXYZM)];
    [self.codeImg2 addGestureRecognizer:tap];
}

-(void)getTXYZM{
    self.num = (arc4random() % 100000);
    if (self.type==1) {
        [self.codeImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.num]]];
    }else{
        [self.codeImg2 sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.num]]];
    }
}

-(void)getVerifyCode{
    __block int timeout=59; //倒计时时间
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    dispatch_source_t _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0,queue);
    dispatch_source_set_timer(_timer,dispatch_walltime(NULL, 0),1.0*NSEC_PER_SEC, 0); //每秒执行
    dispatch_source_set_event_handler(_timer, ^{
        if(timeout<=0){ //倒计时结束，关闭
            dispatch_source_cancel(_timer);
            dispatch_async(dispatch_get_main_queue(), ^{
                if (self.type == 1) {
                    [self.sendCodeBtn setTitle:@"获取验证码" forState:UIControlStateNormal];
                    self.sendCodeBtn.userInteractionEnabled = YES;
                }else{
                    [self.forget_sendCodeBtn setTitle:@"获取验证码" forState:UIControlStateNormal];
                    self.forget_sendCodeBtn.userInteractionEnabled = YES;
                }
            });
        }else{
            //            int minutes = timeout / 60;
            int seconds = timeout % 60;
            NSString *strTime = [NSString stringWithFormat:@"%.2d", seconds];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (self.type == 1) {
                    [self.sendCodeBtn setTitle:[NSString stringWithFormat:@"已发送(%@)",strTime] forState:UIControlStateNormal];
                    self.sendCodeBtn.userInteractionEnabled = NO;
                }else{
                    [self.forget_sendCodeBtn setTitle:[NSString stringWithFormat:@"已发送(%@)",strTime] forState:UIControlStateNormal];
                    self.forget_sendCodeBtn.userInteractionEnabled = NO;
                }
            });
            timeout--;
        }
    });
    dispatch_resume(_timer);
}

@end
