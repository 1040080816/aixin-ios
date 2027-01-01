//
//  ForgetPdViewController.m
//  hongbao
//
//  Created by luoping on 2017/2/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ForgetPdViewController.h"
#import "MyAPI.h"
#import "ZCZChangePayPSDController.h"

@interface ForgetPdViewController ()
@property (nonatomic,strong)UITextField *phoneTF;
@property (nonatomic,strong)UIImageView *txIcon;
@property (nonatomic,strong)UITextField *yzTF;
@property (nonatomic,strong)UIButton *getCodeBtn;
@property(nonatomic,strong)UIButton *registerBtn;
@property (nonatomic,strong)UITextField *loginPwdTF;
//定时器
@property (strong,nonatomic)NSTimer *timer;
// 时间
@property(assign ,nonatomic)int num;
// 时间
@property(assign ,nonatomic)int numredom;
@end

@implementation ForgetPdViewController

- (void)viewDidLoad {
    [super viewDidLoad];

  
    [self configUI];
}
-(void)configUI{
    self.view.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];//[UIColor colorWithRed:247/255.0 green:247/255.0 blue:247/255.0 alpha:1.0];
    if (_isPayPsd) {
        self.title = @"找回支付密码";
        [self configPayPsdUI];
    }else{
         self.title = @"忘记密码";
        [self configOldUI];
    }
}

// 找回支付密码：校验登录密码
-(void)configPayPsdUI{
    UIView *view1 = [[UIView alloc]init];
    view1.backgroundColor = [UIColor whiteColor];
    view1.layer.masksToBounds = YES;
    view1.layer.cornerRadius = 4;
    [self.view addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(20);
        make.left.equalTo(self.view).offset(15);
        make.right.equalTo(self.view).offset(-15);
        make.height.mas_equalTo(40);
    }];
    self.loginPwdTF = [[UITextField alloc]init];
    self.loginPwdTF.placeholder = @"请输入登录密码";
    self.loginPwdTF.font = [MyTool FONT:14];
    self.loginPwdTF.secureTextEntry = YES;
    [view1 addSubview:self.loginPwdTF];
    [self.loginPwdTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(view1).offset(24);
        make.right.equalTo(view1).offset(-24);
        make.top.bottom.equalTo(view1);
    }];

    self.registerBtn = [[UIButton alloc]init];
    [self.registerBtn setTitle:@"确认" forState:UIControlStateNormal];
    [self.registerBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.registerBtn.selected = NO;
    [self.registerBtn setBackgroundColor:DH_Color_UIColorFromRGB(0xD63D1D)];
    [self.registerBtn addTarget:self action:@selector(registerBtnClick) forControlEvents:UIControlEventTouchUpInside];
    self.registerBtn.layer.cornerRadius = 3;
    self.registerBtn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.registerBtn.layer.masksToBounds = YES;
    [self.view addSubview:self.registerBtn];
    [self.registerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1.mas_bottom).offset(30);
        make.left.equalTo(self.view).offset(15);
        make.right.equalTo(self.view).offset(-15);
        make.height.mas_equalTo(40);
    }];
}

-(void)configOldUI{
    UIView *view1 = [[UIView alloc]init];
    view1.backgroundColor = [UIColor whiteColor];
    view1.layer.masksToBounds = YES;
    view1.layer.cornerRadius = 4;
    [self.view addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(20);
        make.left.equalTo(self.view).offset(15);
        make.right.equalTo(self.view).offset(-15);
        make.height.mas_equalTo(40);
    }];
    self.phoneTF = [[UITextField alloc]init];
    self.phoneTF.placeholder = @"图形验证码";
    self.phoneTF.font = [MyTool FONT:14];
    self.phoneTF.keyboardType = UIKeyboardTypeNumberPad;
    [view1 addSubview:self.phoneTF];
    [self.phoneTF mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(view1).offset(24);
        make.top.bottom.equalTo(view1);
        make.right.equalTo(view1).offset(-90);
    }];
    self.numredom = (arc4random() % 100000);
    self.txIcon = [[UIImageView alloc] init];
    self.txIcon.backgroundColor = [UIColor whiteColor];
    [self.txIcon sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.numredom]]];
    self.txIcon.contentMode = UIViewContentModeScaleAspectFit;
    [view1 addSubview:self.txIcon];
    [self.txIcon mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1).offset(5);
        make.bottom.equalTo(view1).offset(-5);
        make.right.equalTo(view1).offset(-10);
        make.width.mas_equalTo(75);
    }];
    self.txIcon.userInteractionEnabled = NO;
    //点击手势
    UITapGestureRecognizer *r5 = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(doTapChange:)];
    r5.numberOfTapsRequired = 1;
    [self.txIcon addGestureRecognizer:r5];
    
    
    UIView *view2 = [[UIView alloc]init];
    view2.backgroundColor = [UIColor whiteColor];
    view2.layer.masksToBounds = YES;
    view2.layer.cornerRadius = 4;
    [self.view addSubview:view2];
    [view2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1.mas_bottom).offset(15);
        make.left.equalTo(self.view).offset(15);
        make.right.equalTo(self.view).offset(-15);
        make.height.mas_equalTo(40);
    }];
    
    self.yzTF = [[UITextField alloc]init];
    self.yzTF.placeholder = @"请输入验证码";
    self.yzTF.font = [MyTool FONT:14];
    self.yzTF.keyboardType = UIKeyboardTypeNumberPad;
    [view2 addSubview:self.yzTF];
    [self.yzTF mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(view2).offset(24);
        make.top.bottom.equalTo(view2);
        make.right.equalTo(view2).offset(-90);
    }];
    
    self.getCodeBtn = [[UIButton alloc]init];
    [self.getCodeBtn setTitle:@"获取验证码" forState:UIControlStateNormal];
    [self.getCodeBtn setTitleColor:DH_Color_UIColorFromRGB(0xD63D1D) forState:UIControlStateNormal];
    [self.getCodeBtn addTarget:self action:@selector(getyz) forControlEvents:UIControlEventTouchUpInside];
    self.getCodeBtn.titleLabel.font = [MyTool FONT:12];
    [view2 addSubview:self.getCodeBtn];
    [self.getCodeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.right.equalTo(view2);
        make.width.mas_equalTo(85);
    }];
    
    self.registerBtn = [[UIButton alloc]init];
    [self.registerBtn setTitle:@"确认" forState:UIControlStateNormal];
    [self.registerBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.registerBtn.selected = NO;
    [self.registerBtn setBackgroundColor:DH_Color_UIColorFromRGB(0xD63D1D)];
    [self.registerBtn addTarget:self action:@selector(registerBtnClick) forControlEvents:UIControlEventTouchUpInside];
    self.registerBtn.layer.cornerRadius = 3;
    self.registerBtn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.registerBtn.layer.masksToBounds = YES;
    [self.view addSubview:self.registerBtn];
    [self.registerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view2.mas_bottom).offset(30);
        make.left.equalTo(self.view).offset(15);
        make.right.equalTo(self.view).offset(-15);
        make.height.mas_equalTo(40);
    }];


}

-(void)doTapChange:(UITapGestureRecognizer *)tapGes{
    self.numredom = (arc4random() % 100000);
    [self.txIcon sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.numredom]]];
    
    self.yzTF.text = @"";
    self.num = 0;
    [self.getCodeBtn setTitle: @"获取验证码" forState:UIControlStateNormal];
    [self.getCodeBtn setEnabled:YES];
    [self.timer invalidate];
}

//获取验证码
-(void)getyz{
    if (![self.phoneTF.text isEqualToString:@""]) {
        [SVProgressHUD showWithStatus:@"正在发送"];
        WS(weakself)
        [MyAPI AppGetPhoneCodeWithPhone:[NSString stringWithFormat:@"%@",dAppManager.currentUser.phone] WithMark:@"updatePayPwd" WithCaptcha:self.phoneTF.text WithRandoms:[NSString stringWithFormat:@"%d",self.numredom] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [SVProgressHUD dismiss];
                weakself.num = 60;
                [weakself.getCodeBtn setEnabled:NO];
                [[UIApplication sharedApplication] beginBackgroundTaskWithExpirationHandler:nil];
                weakself.timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(timeOver) userInfo:nil repeats:YES];
                [[NSRunLoop currentRunLoop] addTimer:weakself.timer forMode:NSRunLoopCommonModes];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后尝试"];
        }];
    }else{
        [SVProgressHUD showInfoWithStatus:@"请输入图形验证码"];
    }
}
//倒计时
-(void)timeOver{
    [self.getCodeBtn setTitle: [NSString stringWithFormat:@"剩余%.2d秒",self.num] forState:UIControlStateNormal];
    self.num -= 1;
    if (self.num == 0) {
        //         self.getCodeBtn.width = 100;
        [self.getCodeBtn setTitle: @"获取验证码" forState:UIControlStateNormal];
        [self.getCodeBtn setEnabled:YES];
        [self.timer invalidate];
    }
}

-(void)backClick{
    
    [self.navigationController popViewControllerAnimated:YES];
    [self.tabBarController.tabBar setHidden:NO];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(void)registerBtnClick{
    if (self.isPayPsd == 1) {
        if (self.loginPwdTF.text.length == 0) {
            [SVProgressHUD showInfoWithStatus:@"请输入登录密码"];
            return;
        }
        [self.view endEditing:YES];
        WS(weakSelf)
        [SVProgressHUD showWithStatus:@"正在验证"];
        [MyAPI AppVerifyLoginPwdWithPhone:[NSString stringWithFormat:@"%@",dAppManager.currentUser.phone] WithPwd:self.loginPwdTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [SVProgressHUD dismiss];
                ZCZChangePayPSDController * payPSDVC = [[ZCZChangePayPSDController alloc]init];
                payPSDVC.isAddPsd = 2;
                payPSDVC.loginPwd = weakSelf.loginPwdTF.text;
                [weakSelf.navigationController pushViewController:payPSDVC animated:NO];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后尝试"];
        }];
    }else{
        if (self.phoneTF.text.length == 0) {
            [SVProgressHUD showInfoWithStatus:@"请输入图形验证码"];
            return;
        }
        if (self.yzTF.text.length == 0) {
            [SVProgressHUD showInfoWithStatus:@"请输入手机验证码"];
            return;
        }
        [self.view endEditing:YES];
        ZCZChangePayPSDController * payPSDVC = [[ZCZChangePayPSDController alloc]init];
        payPSDVC.isAddPsd = 2;
        payPSDVC.authCode = self.yzTF.text;
        [self.navigationController pushViewController:payPSDVC animated:NO];
    }
}
@end
