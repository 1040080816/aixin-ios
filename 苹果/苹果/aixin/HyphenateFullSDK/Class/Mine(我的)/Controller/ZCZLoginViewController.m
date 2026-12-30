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

@interface ZCZLoginViewController ()<UIAlertViewDelegate>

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
    [vc setModalTransitionStyle:UIModalTransitionStyleFlipHorizontal];
    [self presentViewController:vc animated:YES completion:^{
        
    }];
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
                UIAlertView* alertView=[[UIAlertView alloc] initWithTitle:@"提示" message:@"账号登录验证" delegate:self cancelButtonTitle:@"确定" otherButtonTitles:nil];
                [alertView show];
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
                        [weakself.navigationController popViewControllerAnimated:YES];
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

-   (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    YZViewController *vc = [[YZViewController alloc]init];
    vc.phone=_phoneTF.text;
    [vc setModalTransitionStyle:UIModalTransitionStyleFlipHorizontal];
    [self presentViewController:vc animated:YES completion:^{
        
    }];
}

- (IBAction)registerAction:(UIButton *)sender {
    ZCZRegisterViewController *vc = [[ZCZRegisterViewController alloc]init];
    vc.type = 1;
    [vc setModalTransitionStyle:UIModalTransitionStyleFlipHorizontal];
    [self presentViewController:vc animated:YES completion:^{
        
    }];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    if (![MyTool isNULL:[MyTool getLastLoginUserName]]){
        self.phoneTF.text = [MyTool getLastLoginUserName];
    }
}


@end
