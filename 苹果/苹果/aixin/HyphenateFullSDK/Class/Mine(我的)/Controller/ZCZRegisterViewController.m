//
//  ZCZRegisterViewController.m
//  hongbao
//
//  Created by admin on 2017/12/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZRegisterViewController.h"
#import <Masonry/Masonry.h>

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
        if (self.pwdTF2 && ![self.pwdTF.text isEqualToString:self.pwdTF2.text]) {
            [SVProgressHUD showInfoWithStatus:@"两次密码不一致"];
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
        if (_forget_pwdTF.text.length < 6 || _forget_pwdTF.text.length > 16) {
            [SVProgressHUD showInfoWithStatus:_forget_pwdTF.placeholder];
            return;
        }
        if (self.forget_pwdTF2 && ![self.forget_pwdTF.text isEqualToString:self.forget_pwdTF2.text]) {
            [SVProgressHUD showInfoWithStatus:@"两次密码不一致"];
            return;
        }
        WS(weakSelf);
        [MyAPI AppForGetPasswordWithPhone:self.forget_phoneTF.text WithpassWord:self.forget_pwdTF.text WithCaptcha:self.txTF2.text WithRandom:[NSString stringWithFormat:@"%d", self.num] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
    [self.navigationController setNavigationBarHidden:NO animated:NO];
    self.num = (arc4random() % 100000);
    if (self.type==1){
        [self.codeImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.num]]];
    }else{
        [self.codeImg2 sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.num]]];
    }
}

- (IBAction)getTXYZMMethod:(UIButton *)sender {
    
}



- (void)loadView {
    self.view = [[UIView alloc] initWithFrame:[UIScreen mainScreen].bounds];
}

- (void)cancelAction {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (UITextField *)cw_field:(NSString *)placeholder secure:(BOOL)secure keyboardType:(UIKeyboardType)keyboardType {
    UITextField *tf = [[UITextField alloc] init];
    tf.placeholder = placeholder;
    tf.borderStyle = UITextBorderStyleRoundedRect;
    tf.font = [MyTool FONT:15];
    tf.secureTextEntry = secure;
    tf.keyboardType = keyboardType;
    return tf;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.type == 1 ? @"注册账号" : @"找回密码";
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.view.backgroundColor = [UIColor colorWithRed:248/255.0 green:248/255.0 blue:248/255.0 alpha:1.0];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"取消" style:UIBarButtonItemStylePlain target:self action:@selector(cancelAction)];

    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:scrollView];
    [scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];

    UIView *contentView = [[UIView alloc] init];
    [scrollView addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(scrollView);
        make.width.equalTo(scrollView);
    }];

    UITextField *phoneTF = [self cw_field:@"请输入手机号" secure:NO keyboardType:UIKeyboardTypeNumberPad];
    UITextField *captchaTF = [self cw_field:@"请输入图形验证码" secure:NO keyboardType:UIKeyboardTypeDefault];
    UIImageView *captchaImg = [[UIImageView alloc] init];
    captchaImg.backgroundColor = [UIColor whiteColor];
    captchaImg.contentMode = UIViewContentModeScaleAspectFit;
    captchaImg.userInteractionEnabled = YES;
    [captchaImg addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(getTXYZM)]];
    UITextField *codeTF = nil;
    UIButton *codeBtn = nil;
    if (self.type == 1) {
        codeTF = [self cw_field:@"请输入验证码" secure:NO keyboardType:UIKeyboardTypeNumberPad];
        codeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [codeBtn setTitle:@"获取验证码" forState:UIControlStateNormal];
        [codeBtn setTitleColor:[UIColor colorWithRed:0.0078 green:0.7294 blue:0.0 alpha:1.0] forState:UIControlStateNormal];
        codeBtn.titleLabel.font = [MyTool FONT:13];
        codeBtn.layer.cornerRadius = 6.0f;
        codeBtn.layer.borderWidth = 0.5f;
        codeBtn.layer.borderColor = [UIColor colorWithRed:0.0078 green:0.7294 blue:0.0 alpha:1.0].CGColor;
        [codeBtn addTarget:self action:@selector(getCodeAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    UITextField *pwdTF = [self cw_field:(self.type == 1 ? @"请输入密码（6-16位英文+数字）" : @"请输入新密码（6-16位英文+数字）") secure:YES keyboardType:UIKeyboardTypeDefault];
    UITextField *pwd2TF = [self cw_field:(self.type == 1 ? @"请确认密码" : @"请确认新密码") secure:YES keyboardType:UIKeyboardTypeDefault];
    UITextField *nickNameTF = nil;
    if (self.type == 1) {
        nickNameTF = [self cw_field:@"请输入昵称" secure:NO keyboardType:UIKeyboardTypeDefault];
    }
    UIButton *submitBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [submitBtn setTitle:(self.type == 1 ? @"注册" : @"确认") forState:UIControlStateNormal];
    [submitBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    submitBtn.backgroundColor = [UIColor colorWithRed:0.0078 green:0.7294 blue:0.0 alpha:1.0];
    submitBtn.titleLabel.font = [MyTool FONT:16];
    submitBtn.layer.cornerRadius = 6.0f;
    submitBtn.layer.masksToBounds = YES;
    [submitBtn addTarget:self action:@selector(registerAction:) forControlEvents:UIControlEventTouchUpInside];

    [contentView addSubview:phoneTF];
    [contentView addSubview:captchaTF];
    [contentView addSubview:captchaImg];
    if (codeTF) {
        [contentView addSubview:codeTF];
        [contentView addSubview:codeBtn];
    }
    [contentView addSubview:pwdTF];
    [contentView addSubview:pwd2TF];
    if (nickNameTF) {
        [contentView addSubview:nickNameTF];
    }
    [contentView addSubview:submitBtn];

    self.phoneTF = phoneTF;
    self.forget_phoneTF = phoneTF;
    self.txTF = captchaTF;
    self.txTF2 = captchaTF;
    self.codeTF = codeTF;
    self.forget_codeTF = codeTF;
    self.pwdTF = pwdTF;
    self.forget_pwdTF = pwdTF;
    self.pwdTF2 = pwd2TF;
    self.forget_pwdTF2 = pwd2TF;
    self.nickNameTF = nickNameTF;
    self.codeImg = captchaImg;
    self.codeImg2 = captchaImg;
    self.sendCodeBtn = codeBtn;
    self.forget_sendCodeBtn = codeBtn;

    [phoneTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(24);
        make.left.equalTo(contentView).offset(20);
        make.right.equalTo(contentView).offset(-20);
        make.height.mas_equalTo(44);
    }];
    [captchaImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(phoneTF.mas_bottom).offset(12);
        make.right.equalTo(contentView).offset(-20);
        make.width.mas_equalTo(100);
        make.height.mas_equalTo(44);
    }];
    [captchaTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(phoneTF.mas_bottom).offset(12);
        make.left.equalTo(contentView).offset(20);
        make.right.equalTo(captchaImg.mas_left).offset(-10);
        make.height.mas_equalTo(44);
    }];
    if (codeTF) {
        [codeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(captchaImg.mas_bottom).offset(12);
            make.right.equalTo(contentView).offset(-20);
            make.width.mas_equalTo(100);
            make.height.mas_equalTo(44);
        }];
        [codeTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(captchaImg.mas_bottom).offset(12);
            make.left.equalTo(contentView).offset(20);
            make.right.equalTo(codeBtn.mas_left).offset(-10);
            make.height.mas_equalTo(44);
        }];
    }
    if (nickNameTF) {
        [nickNameTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(codeTF.mas_bottom).offset(12);
            make.left.equalTo(contentView).offset(20);
            make.right.equalTo(contentView).offset(-20);
            make.height.mas_equalTo(44);
        }];
        [pwdTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(nickNameTF.mas_bottom).offset(12);
            make.left.equalTo(contentView).offset(20);
            make.right.equalTo(contentView).offset(-20);
            make.height.mas_equalTo(44);
        }];
    } else {
        [pwdTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(captchaImg.mas_bottom).offset(12);
            make.left.equalTo(contentView).offset(20);
            make.right.equalTo(contentView).offset(-20);
            make.height.mas_equalTo(44);
        }];
    }
    [pwd2TF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(pwdTF.mas_bottom).offset(12);
        make.left.equalTo(contentView).offset(20);
        make.right.equalTo(contentView).offset(-20);
        make.height.mas_equalTo(44);
    }];
    [submitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(pwd2TF.mas_bottom).offset(24);
        make.left.equalTo(contentView).offset(20);
        make.right.equalTo(contentView).offset(-20);
        make.height.mas_equalTo(46);
        make.bottom.equalTo(contentView).offset(-30);
    }];

    if (self.type == 2 && ![MyTool isNULL:[MyTool getLastLoginUserName]]) {
        self.forget_phoneTF.text = [MyTool getLastLoginUserName];
    }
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
