//
//  ZCZWXRegisterViewController.m
//  hongbao
//
//  Created by admin on 2017/12/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZWXRegisterViewController.h"
#import "NSString+RegexCategory.h"

#import "ApplyViewController.h"
#import "EMNavigationController.h"
#import "AppDelegate.h"
#import "ChatDemoHelper.h"

@interface ZCZWXRegisterViewController ()

@property (nonatomic,assign) NSInteger timeCount;
@end

@implementation ZCZWXRegisterViewController{
    __weak IBOutlet UIButton *l_timeButton;
    
    NSString *registerPhone;
    //1 找回密码
    NSInteger _flag;
    //
    
    __weak IBOutlet UIButton *l_ForgetTimeButton;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.navigationController.navigationBar setHidden:YES];
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self.navigationController.navigationBar setHidden:NO];
}


- (IBAction)enterAction:(UIButton *)sender {
    
}

- (IBAction)backAction:(UIButton *)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)getCodeAction:(UIButton *)sender {
    if (![_phoneTF.text isMobileNumber]) {
        [self showHint:@"手机号码格式不正确"];
        return;
    }
    if (_timeCount > 0) {
        return;
    }
    WS(weakself)
//    [MyAPI AppGetPhoneCodeWithPhone:self.phoneTF.text WithMark:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//        [MBProgressHUD hideHUDForView:weakself.view];
//        NSDictionary *dic = (NSDictionary *)json;
//        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//        NSLog(@"---------%@",dic);
//        if ([result isEqualToString:@"0"]){
//            [weakself showHint:message];
//            [weakself getVerifyCode];
//        }else{
//            [weakself showHint:message];
//        }
//    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//        [MBProgressHUD hideHUDForView:self.view];
//        [weakself showHint:@"验证码发送失败"];
//    }];
}

- (IBAction)registerAction:(UIButton *)sender {
    
//    if ([MyTool isNULL:_phoneTF.text]) {
//        [self showHint:_phoneTF.placeholder];
//        return;
//    }
//    
//    if ([MyTool isNULL:_codeTF.text]) {
//        [self showHint:_codeTF.placeholder];
//        return;
//    }
//    
//   
//    if ([MyTool isNULL:_inviteCodeTF.text]) {
//        [self showHint:_inviteCodeTF.placeholder];
//        return;
//    }
//    
//    [self showHudInView:self.view hint:@"正在注册"];
//    WS(weakself)
//    [MyAPI AppWXRegisterWithCode:_code WithPhone:_phoneTF.text WithInviteCode:_inviteCodeTF.text WithPhoneCode:_codeTF.text SuccessBlock:^(NSURLSessionDataTask *data, id json) {
//        [weakself hideHud];
//        NSDictionary *dic = (NSDictionary *)json;
//        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//        NSLog(@"---------%@",dic);
//        
//        if ([result isEqualToString:@"0"]){
//            weakself.userModel = [ZCZUserModel mj_objectWithKeyValues:dic[@"obj"]];
//            
//            [MyTool SetInfoWith:@"check" AndValue:@"1"];
//            
//            [MyTool saveLastLoginUserName:weakself.userModel.phone];
//            
//            [MyTool saveToken:weakself.userModel.token];
//            
//            [MyTool saveUserModel:weakself.userModel];
//            
//            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
//            peopleModel.avatarUrl = weakself.userModel.avatarUrl;
//            peopleModel.id = weakself.userModel.id;
//            peopleModel.nickname = weakself.userModel.nickname;
//            peopleModel.phone = [MyTool isNULL:weakself.userModel.phone]?@"客服":weakself.userModel.phone;
//            peopleModel.proxy = weakself.userModel.proxy;
//            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.id];
//            
//            if (![MyTool isNULL:self.userModel.id]){
//                EMNavigationController *navigationController = nil;
//                
//                EMError *error = [[EMClient sharedClient] loginWithUsername:self.userModel.id password:@"123456"];
//                
//                if (error) {
//                    NSLog(@"%@",error.errorDescription);
//                    
//                    //                  [MBProgressHUD showError:error.errorDescription  toView:self.view];
//                    [MBProgressHUD showError:@"登录失败,请重新登录" toView:self.view];
//                    NSMutableDictionary *params = [NSMutableDictionary dictionary];
//                    [params setObject:@"2" forKey:@"type"];
//                    [params setObject:self.userModel.phone forKey:@"phone"];
//                    [params setObject:self.userModel.id forKey:@"userId"];
//                    [params setObject:[NSString stringWithFormat:@"%d",error.code] forKey:@"errorCode"];
//                    if ([MyTool isNULL:error.errorDescription]) {
//                        [params setObject:@"" forKey:@"errorText"];
//                    }else{
//                        [params setObject:[NSString stringWithFormat:@"%@",error.errorDescription] forKey:@"errorText"];
//                    }
//                    
//                    //提交错误记录的接口
//                    [MyAPI AppSubmitLoginErrLogWithParam:params WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//                        
//                        
//                    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//                        [MBProgressHUD showError:@"请求失败，请稍后重试"];
//                    }];
//                }else{
//                    
//                    [MyTool saveLastLoginUserName:weakself.phoneTF.text];
//                    //自动登陆默认是关闭的
//                    //设置自动登陆
//                    [[EMClient sharedClient].options setIsAutoLogin:YES];
//                    [MBProgressHUD showSuccess:@"登录成功" toView:weakself.view];
//                    [weakself.navigationController popViewControllerAnimated:YES];
//                    //切换到主界面
//                    [[ApplyViewController shareController] loadDataSourceFromLocalDB];
//                    MainViewController *mainController = [[MainViewController alloc] init];
//                    navigationController = [[EMNavigationController alloc] initWithRootViewController:mainController];
//                    // 环信UIdemo中有用到Parse，您的项目中不需要添加，可忽略此处
//                    [ChatDemoHelper shareHelper].mainVC = mainController;
//                    [[ChatDemoHelper shareHelper] asyncGroupFromServer];
//                    [[ChatDemoHelper shareHelper] asyncConversationFromDB];
//                    [[ChatDemoHelper shareHelper] asyncPushOptions];
//                    
//                    navigationController.navigationBar.accessibilityIdentifier = @"navigationbar";
//                    AppDelegate *appDele = [UIApplication sharedApplication].delegate;
//                    appDele.window.rootViewController = navigationController;
//                }
//                
//            }else{
//                [weakself hideHud];
//                [weakself showHint:message];
//            }
//        }else{
//            
//            [MBProgressHUD showError:message];
//        }
//    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//        [self hideHud];
//        [MBProgressHUD showError:@"注册失败"];
//        NSLog(@"%@",error);
//    }];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.contentView.layer.masksToBounds = YES;
    self.contentView.layer.cornerRadius = 4;
    
    self.enterBtn.layer.masksToBounds = YES;
    self.enterBtn.layer.cornerRadius = self.enterBtn.frame.size.height/2;
}

-(void)getVerifyCode{
    _timeCount = 60;
    __weak typeof(self) weakSelf = self;
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    dispatch_source_t _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0,queue);
    dispatch_source_set_timer(_timer,dispatch_walltime(NULL, 0),1.0*NSEC_PER_SEC, 0); //每秒执行
    dispatch_source_set_event_handler(_timer, ^{
        
        if(weakSelf.timeCount<=0){ //倒计时结束，关闭
            dispatch_source_cancel(_timer);
            dispatch_async(dispatch_get_main_queue(), ^{
                
                //设置界面的按钮显示 根据自己需求设置
                [l_timeButton setTitle:@"获取验证码" forState:UIControlStateNormal];
                l_timeButton.userInteractionEnabled = YES;
                //                l_timeButton.backgroundColor = [UIColor whiteColor];
            });
        }else{
            //            int minutes = timeout / 60;
            int seconds = weakSelf.timeCount % 60;
            NSString *strTime = [NSString stringWithFormat:@"%.2d", seconds];
            dispatch_async(dispatch_get_main_queue(), ^{
                //设置界面的按钮显示 根据自己需求设置
                [l_timeButton setTitle:[NSString stringWithFormat:@"已发送(%@)",strTime] forState:UIControlStateNormal];
                l_timeButton.userInteractionEnabled = NO;
                //                l_timeButton.backgroundColor = RGBJ(128);
                
            });
            weakSelf.timeCount--;
        }
    });
    dispatch_resume(_timer);
    
}


@end
