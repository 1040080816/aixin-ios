//
//  ZCZLoginViewController.m
//  hongbao
//
//  Created by admin on 2017/12/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZLoginViewController.h"
#import "ForgetPdViewController.h"
#import "ZCZRegisterViewController.h"

#import "ApplyViewController.h"
#import "EMNavigationController.h"
#import "AppDelegate.h"
#import "ChatDemoHelper.h"
#import "YZViewController.h"


#pragma mark - 账号注册与资料设置

@interface CWProfileSetupVC : UIViewController <UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITextFieldDelegate>
@property (nonatomic, strong) UIImageView *avatarImg;
@property (nonatomic, strong) UITextField *nicknameTF;
@property (nonatomic, strong) NSData *avatarData;
@end

@implementation CWProfileSetupVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"设置资料";
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.view.backgroundColor = [UIColor colorWithRed:248/255.0 green:248/255.0 blue:248/255.0 alpha:1.0];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"完成" style:UIBarButtonItemStyleDone target:self action:@selector(cw_done)];
    self.navigationItem.hidesBackButton = YES;

    self.avatarImg = [[UIImageView alloc] init];
    self.avatarImg.image = [UIImage imageNamed:@"defaoutUser"];
    self.avatarImg.backgroundColor = [UIColor colorWithWhite:0.9 alpha:1.0];
    self.avatarImg.layer.cornerRadius = 40.0f;
    self.avatarImg.layer.masksToBounds = YES;
    self.avatarImg.contentMode = UIViewContentModeScaleAspectFill;
    self.avatarImg.userInteractionEnabled = YES;
    [self.avatarImg addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cw_pickAvatar)]];
    [self.view addSubview:self.avatarImg];
    [self.avatarImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(40);
        make.centerX.equalTo(self.view);
        make.width.height.mas_equalTo(80);
    }];

    UILabel *hint = [[UILabel alloc] init];
    hint.text = @"点击更换头像";
    hint.font = [MyTool FONT:13];
    hint.textColor = [UIColor grayColor];
    hint.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:hint];
    [hint mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarImg.mas_bottom).offset(10);
        make.centerX.equalTo(self.view);
    }];

    self.nicknameTF = [[UITextField alloc] init];
    self.nicknameTF.placeholder = @"请输入昵称";
    self.nicknameTF.borderStyle = UITextBorderStyleRoundedRect;
    self.nicknameTF.font = [MyTool FONT:15];
    self.nicknameTF.text = dAppManager.currentUser.nickName;
    self.nicknameTF.delegate = self;
    [self.view addSubview:self.nicknameTF];
    [self.nicknameTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(hint.mas_bottom).offset(30);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(44);
    }];
}

- (void)cw_pickAvatar {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.allowsEditing = YES;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *, id> *)info {
    UIImage *image = info[UIImagePickerControllerEditedImage];
    if (image == nil) {
        image = info[UIImagePickerControllerOriginalImage];
    }
    [picker dismissViewControllerAnimated:YES completion:^{
        if (image) {
            self.avatarImg.image = image;
            self.avatarData = UIImageJPEGRepresentation(image, 0.7f);
        }
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)cw_done {
    [self.view endEditing:YES];
    NSString *nick = [self.nicknameTF.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (nick.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入昵称"];
        return;
    }
    [SVProgressHUD showWithStatus:@"正在保存..."];
    __weak typeof(self) weakSelf = self;
    if (self.avatarData.length > 0) {
        [MyAPI AppChangeHeadImageWithUser_headimgurl:self.avatarData WithloginName:@"" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [weakSelf cw_saveNickname:nick];
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakSelf cw_saveNickname:nick];
        }];
    } else {
        [weakSelf cw_saveNickname:nick];
    }
}

- (void)cw_saveNickname:(NSString *)nick {
    __weak typeof(self) weakSelf = self;
    NSString *oldNick = dAppManager.currentUser.nickName;
    if (oldNick && [oldNick isEqualToString:nick]) {
        [SVProgressHUD showSuccessWithStatus:@"设置成功"];
        [weakSelf dismissViewControllerAnimated:YES completion:nil];
        return;
    }
    [MyAPI AppChangeNickName:nick WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            dAppManager.currentUser.nickName = nick;
            [MyTool saveUserModel:dAppManager.currentUser];
            [MyTool SetInfoWith:@"check" AndValue:@"1"];
            [SVProgressHUD showSuccessWithStatus:@"设置成功"];
        } else {
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
        [weakSelf dismissViewControllerAnimated:YES completion:nil];
    } WithFailure:^(NSError *error) {
        [SVProgressHUD showErrorWithStatus:@"保存失败"];
        [weakSelf dismissViewControllerAnimated:YES completion:nil];
    }];
}

@end

@interface CWRegisterAccountVC : UIViewController <UITextFieldDelegate>
@property (nonatomic, strong) UITextField *accountTF;
@property (nonatomic, strong) UITextField *pwdTF;
@property (nonatomic, strong) UITextField *pwd2TF;
@property (nonatomic, strong) UITextField *captchaTF;
@property (nonatomic, strong) UIImageView *captchaImg;
@property (nonatomic, assign) NSInteger randomNum;
@end

@implementation CWRegisterAccountVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"注册账号";
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.view.backgroundColor = [UIColor colorWithRed:248/255.0 green:248/255.0 blue:248/255.0 alpha:1.0];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"取消" style:UIBarButtonItemStylePlain target:self action:@selector(cw_cancel)];

    self.accountTF = [self cw_field:@"请输入账号（不超过11位）" secure:NO];
    self.pwdTF = [self cw_field:@"请输入密码（6-16位英文+数字）" secure:YES];
    self.pwd2TF = [self cw_field:@"请确认密码" secure:YES];
    self.captchaTF = [self cw_field:@"请输入图形验证码" secure:NO];

    self.captchaImg = [[UIImageView alloc] init];
    self.captchaImg.backgroundColor = [UIColor whiteColor];
    self.captchaImg.contentMode = UIViewContentModeScaleAspectFit;
    self.captchaImg.userInteractionEnabled = YES;
    [self.captchaImg addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cw_refreshCaptcha)]];

    UIButton *regBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [regBtn setTitle:@"注册" forState:UIControlStateNormal];
    [regBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    regBtn.backgroundColor = [UIColor colorWithRed:0.0078 green:0.7294 blue:0.0 alpha:1.0];
    regBtn.titleLabel.font = [MyTool FONT:16];
    regBtn.layer.cornerRadius = 6.0f;
    regBtn.layer.masksToBounds = YES;
    [regBtn addTarget:self action:@selector(cw_register) forControlEvents:UIControlEventTouchUpInside];

    [self.view addSubview:self.accountTF];
    [self.view addSubview:self.pwdTF];
    [self.view addSubview:self.pwd2TF];
    [self.view addSubview:self.captchaTF];
    [self.view addSubview:self.captchaImg];
    [self.view addSubview:regBtn];

    [self.accountTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(24);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(44);
    }];
    [self.pwdTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.accountTF.mas_bottom).offset(12);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(44);
    }];
    [self.pwd2TF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pwdTF.mas_bottom).offset(12);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(44);
    }];
    [self.captchaImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pwd2TF.mas_bottom).offset(12);
        make.right.equalTo(self.view).offset(-20);
        make.width.mas_equalTo(100);
        make.height.mas_equalTo(44);
    }];
    [self.captchaTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pwd2TF.mas_bottom).offset(12);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.captchaImg.mas_left).offset(-10);
        make.height.mas_equalTo(44);
    }];
    [regBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.captchaTF.mas_bottom).offset(24);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(46);
    }];

    [self cw_refreshCaptcha];
}

- (UITextField *)cw_field:(NSString *)placeholder secure:(BOOL)secure {
    UITextField *tf = [[UITextField alloc] init];
    tf.placeholder = placeholder;
    tf.borderStyle = UITextBorderStyleRoundedRect;
    tf.font = [MyTool FONT:15];
    tf.secureTextEntry = secure;
    tf.delegate = self;
    return tf;
}

- (void)cw_cancel {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)cw_refreshCaptcha {
    self.randomNum = (NSInteger)(arc4random() % 900000) + 100000;
    NSString *url = [NSString stringWithFormat:@"%@/common/getCaptcha?random=%ld", mainUrl_Base, (long)self.randomNum];
    [self.captchaImg sd_setImageWithURL:[NSURL URLWithString:url]];
}

- (BOOL)cw_isValidPassword:(NSString *)pwd {
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"^(?=.*[A-Za-z])(?=.*\\d).{6,16}$" options:0 error:nil];
    return [regex firstMatchInString:pwd options:0 range:NSMakeRange(0, pwd.length)] != nil;
}

- (void)cw_register {
    [self.view endEditing:YES];
    NSString *account = [self.accountTF.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *pwd = self.pwdTF.text;
    NSString *pwd2 = self.pwd2TF.text;
    NSString *captcha = [self.captchaTF.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (account.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入账号"];
        return;
    }
    if (account.length > 11) {
        [SVProgressHUD showInfoWithStatus:@"账号长度不能超过11位"];
        return;
    }
    if (pwd.length < 6 || pwd.length > 16 || ![self cw_isValidPassword:pwd]) {
        [SVProgressHUD showInfoWithStatus:@"密码需为6-16位英文加数字"];
        return;
    }
    if (![pwd isEqualToString:pwd2]) {
        [SVProgressHUD showInfoWithStatus:@"两次密码不一致"];
        return;
    }
    if (captcha.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入图形验证码"];
        return;
    }
    [SVProgressHUD showWithStatus:@"正在注册..."];
    __weak typeof(self) weakSelf = self;
    [MyAPI AppRegisterAccountWithAccount:account WithPassword:pwd WithCaptcha:captcha WithRandom:[NSString stringWithFormat:@"%ld", (long)self.randomNum] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [weakSelf cw_autoLoginWithAccount:account password:pwd];
        } else {
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            [weakSelf cw_refreshCaptcha];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后重试"];
        [weakSelf cw_refreshCaptcha];
    }];
}

- (void)cw_autoLoginWithAccount:(NSString *)account password:(NSString *)pwd {
    __weak typeof(self) weakSelf = self;
    [MyAPI AppLoginWithUsername:account WithPassword:pwd WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *retmodel = [ZCZUserModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            ZCZUserModel *user = [ZCZUserModel mj_objectWithKeyValues:retmodel.retData];
            if (![MyTool isNULL:user.userid]) {
                EMError *error = [[EMClient sharedClient] loginWithUsername:[NSString stringWithFormat:@"%@-aixin", user.userid] password:@"123456"];
                if (error) {
                    [SVProgressHUD showInfoWithStatus:error.errorDescription];
                } else {
                    dAppManager.currentUser = retmodel.retData;
                    [MyTool saveLastLoginUserName:user.phone];
                    [MyTool saveUserModel:user];
                    [MyTool SetInfoWith:@"check" AndValue:@"1"];
                    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
                    peopleModel.avatarUrl = user.avatarUrl;
                    peopleModel.userid = user.userid;
                    peopleModel.nickname = user.nickName;
                    peopleModel.phone = [MyTool isNULL:user.phone] ? @"客服" : user.phone;
                    peopleModel.proxy = user.proxy;
                    [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
                    [[EMClient sharedClient].options setIsAutoLogin:YES];
                    [[ApplyViewController shareController] loadDataSourceFromLocalDB];
                    MainViewController *mainController = [[MainViewController alloc] init];
                    EMNavigationController *navigationController = [[EMNavigationController alloc] initWithRootViewController:mainController];
                    [ChatDemoHelper shareHelper].mainVC = mainController;
                    [[ChatDemoHelper shareHelper] asyncGroupFromServer];
                    [[ChatDemoHelper shareHelper] asyncConversationFromDB];
                    [[ChatDemoHelper shareHelper] asyncPushOptions];
                    navigationController.navigationBar.accessibilityIdentifier = @"navigationbar";
                    AppDelegate *appDele = (AppDelegate *)[UIApplication sharedApplication].delegate;
                    appDele.window.rootViewController = navigationController;
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        CWProfileSetupVC *profile = [[CWProfileSetupVC alloc] init];
                        UINavigationController *pnav = [[UINavigationController alloc] initWithRootViewController:profile];
                        pnav.modalPresentationStyle = UIModalPresentationFullScreen;
                        [navigationController presentViewController:pnav animated:YES completion:nil];
                    });
                }
            } else {
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } else {
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError *error) {
        [SVProgressHUD showErrorWithStatus:@"登录失败，请手动登录"];
    }];
}

@end

@interface ZCZLoginViewController ()

@end

@implementation ZCZLoginViewController

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleDefault;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.navigationController.navigationBar setHidden:YES];
}

- (IBAction)forgetPsdAction:(UIButton *)sender {
    ZCZRegisterViewController *vc = [[ZCZRegisterViewController alloc]init];
    vc.type = 2;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:nav animated:YES completion:nil];
}

- (IBAction)loginAction:(UIButton *)sender {
    if ([MyTool isNULL:_phoneTF.text]) {
        [SVProgressHUD showInfoWithStatus:_phoneTF.placeholder];
        return;
    }
    if ([MyTool isNULL:_pwdTF.text]) {
        [SVProgressHUD showInfoWithStatus:_pwdTF.placeholder];
        return;
    }
    [self.view endEditing:YES];
    [SVProgressHUD showWithStatus:@"登录中"];
    __weak typeof(self) weakself = self;
    [MyAPI AppLoginWithUsername:self.phoneTF.text WithPassword:self.pwdTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [ZCZUserModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            weakself.userModel = [ZCZUserModel mj_objectWithKeyValues:retmodel.retData];
            if ([self.userModel.smsVerification integerValue]==1) {
                UIAlertController *alertView = [UIAlertController alertControllerWithTitle:@"提示" message:@"账号登录验证" preferredStyle:UIAlertControllerStyleAlert];
                [alertView addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    YZViewController *vc = [[YZViewController alloc] init];
                    vc.phone = self->_phoneTF.text;
                    [vc setModalTransitionStyle:UIModalTransitionStyleFlipHorizontal];
                    [self presentViewController:vc animated:YES completion:^{
                    }];
                }]];
                [self presentViewController:alertView animated:YES completion:nil];
            }else{
                if (![MyTool isNULL:weakself.userModel.userid]){
                    EMNavigationController *navigationController = nil;
                    EMError *error = [[EMClient sharedClient] loginWithUsername:[NSString stringWithFormat:@"%@-aixin",weakself.userModel.userid] password:@"123456"];
                    if (error) {
                        NSLog(@"errorDescription:%@",error.errorDescription);
                        [SVProgressHUD showInfoWithStatus:error.errorDescription];
//                        NSMutableDictionary *params = [NSMutableDictionary dictionary];
//                        [params setObject:@"2" forKey:@"type"];
//                        [params setObject:self.phoneTF.text forKey:@"phone"];
//                        [params setObject:self.userModel.id forKey:@"userId"];
//                        [params setObject:[NSString stringWithFormat:@"%d",error.code] forKey:@"errorCode"];
//                        if ([MyTool isNULL:error.errorDescription]) {
//                            [params setObject:@"" forKey:@"errorText"];
//                        }else{
//                            [params setObject:[NSString stringWithFormat:@"%@",error.errorDescription] forKey:@"errorText"];
//                        }
//
//                        //提交错误记录的接口
//                        [MyAPI AppSubmitLoginErrLogWithParam:params WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//
//
//                        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//                            [MBProgressHUD showError:@"请求失败，请稍后重试"];
//                        }];
                    }else{
                        [SVProgressHUD showSuccessWithStatus:@"登录成功"];
                        dAppManager.currentUser = retmodel.retData;
                        [MyTool saveLastLoginUserName:weakself.userModel.phone];
                        [MyTool saveUserModel:weakself.userModel];
                        [MyTool SetInfoWith:@"check" AndValue:@"1"];
                        //保存用户信息
                        ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
                        peopleModel.avatarUrl = weakself.userModel.avatarUrl;
                        peopleModel.userid = weakself.userModel.userid;
                        peopleModel.nickname = weakself.userModel.nickName;
                        peopleModel.phone = [MyTool isNULL:weakself.userModel.phone]?@"客服":weakself.userModel.phone;
                        peopleModel.proxy = weakself.userModel.proxy;
                        [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
                        
                        //自动登陆默认是关闭的
                        //设置自动登陆
                        [[EMClient sharedClient].options setIsAutoLogin:YES];
                        //切换到主界面
                        [[ApplyViewController shareController] loadDataSourceFromLocalDB];
                        MainViewController *mainController = [[MainViewController alloc] init];
                        navigationController = [[EMNavigationController alloc] initWithRootViewController:mainController];
                        // 环信UIdemo中有用到Parse，您的项目中不需要添加，可忽略此处
                        [ChatDemoHelper shareHelper].mainVC = mainController;
                        [[ChatDemoHelper shareHelper] asyncGroupFromServer];
                        [[ChatDemoHelper shareHelper] asyncConversationFromDB];
                        [[ChatDemoHelper shareHelper] asyncPushOptions];
                        
                        navigationController.navigationBar.accessibilityIdentifier = @"navigationbar";
                        AppDelegate *appDele = [UIApplication sharedApplication].delegate;
                        appDele.window.rootViewController = navigationController;
                    }
                    
                }else{
                    [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
                }
            }
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"登录失败"];
    }];
}

- (IBAction)registerAction:(UIButton *)sender {
    CWRegisterAccountVC *vc = [[CWRegisterAccountVC alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:nav animated:YES completion:nil];
}

- (UIButton *)cw_findVisibleButtonTitled:(NSString *)title inView:(UIView *)view {
    if (view.hidden) {
        return nil;
    }
    for (UIView *v in view.subviews) {
        if ([v isKindOfClass:[UIButton class]] && !v.hidden) {
            UIButton *b = (UIButton *)v;
            if ([[b titleForState:UIControlStateNormal] isEqualToString:title]) {
                return b;
            }
        }
        UIButton *found = [self cw_findVisibleButtonTitled:title inView:v];
        if (found) {
            return found;
        }
    }
    return nil;
}

- (void)cw_addRegisterButton {
    UIButton *forgetBtn = [self cw_findVisibleButtonTitled:@"找回密码" inView:self.view];
    if (forgetBtn == nil || forgetBtn.superview == nil) {
        return;
    }
    UIButton *regBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [regBtn setTitle:@"立即注册" forState:UIControlStateNormal];
    [regBtn setTitleColor:[UIColor colorWithRed:0.0078 green:0.6 blue:0.0 alpha:1.0] forState:UIControlStateNormal];
    regBtn.titleLabel.font = [MyTool FONT:16];
    [regBtn addTarget:self action:@selector(registerAction:) forControlEvents:UIControlEventTouchUpInside];
    regBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [forgetBtn.superview addSubview:regBtn];
    [regBtn.heightAnchor constraintEqualToConstant:32].active = YES;
    [regBtn.widthAnchor constraintEqualToConstant:80].active = YES;
    [regBtn.trailingAnchor constraintEqualToAnchor:forgetBtn.superview.trailingAnchor constant:-16].active = YES;
    [regBtn.centerYAnchor constraintEqualToAnchor:forgetBtn.centerYAnchor].active = YES;
}


- (void)viewDidLoad {
    [super viewDidLoad];
    if (![MyTool isNULL:[MyTool getLastLoginUserName]]){
        self.phoneTF.text = [MyTool getLastLoginUserName];
    }
    [self cw_addRegisterButton];
}


@end
