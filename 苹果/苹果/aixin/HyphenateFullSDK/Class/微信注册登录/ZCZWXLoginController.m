//
//  ZCZWXLoginController.m
//  hongbao
//
//  Created by admin on 2017/12/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZWXLoginController.h"
#import "WXApi.h"
#import "ZCZLoginViewController.h"
#import "ZCZWXRegisterViewController.h"

#import "ApplyViewController.h"
#import "EMNavigationController.h"
#import "AppDelegate.h"
#import "ChatDemoHelper.h"
#import "ZCZFirDetailModel.h"

@interface ZCZWXLoginController ()

@property (nonatomic,strong) NSArray <ZCZFirDetailModel *> *dataSource;

@end

@implementation ZCZWXLoginController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.navigationController.navigationBar setHidden:YES];
    [self applicationWillEnterForeground];
}


-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
      [self.navigationController.navigationBar setHidden:NO];
}

- (IBAction)WXLoginAction:(UIButton *)sender {
    {
        //构造SendAuthReq结构体
        SendAuthReq* req =[[SendAuthReq alloc ] init ];
        req.scope = @"snsapi_userinfo" ;
        req.state = @"123" ;
        //第三方向微信终端发送一个SendAuthReq消息结构
        [WXApi sendReq:req];
    }
    
}

- (IBAction)loginAction:(UIButton *)sender {
    ZCZLoginViewController *vc = [ZCZLoginViewController new];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(Noti_wechatLoginBlockMethod:) name:mainNoti_wechatLoginBlockMethod object:nil];
    //刚从后台回来
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(applicationWillEnterForeground)
                                                 name:UIApplicationWillEnterForegroundNotification
                                               object:nil];
   
    
}



#pragma mark - 刚从后台回来调用的方法
-(void)applicationWillEnterForeground{
    
    //判断是否可以自动登录
    if ([MyTool isNULL:self.userModel.phone]) {
        return;
    }
//    WS(weakself)
//    [MyAPI AppWXAutoLoginWithPhone:self.userModel.phone SuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
//                    [MyTool saveLastLoginUserName:self.userModel.phone];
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
////                [weakself showHint:message];
//            }
//        }else{
//
//
//
//            [weakself hideHud];
//            [MBProgressHUD showError:message toView:self.view];
//        }
//    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//        [self hideHud];
//        [MBProgressHUD showError:@"登录失败"];
//        NSLog(@"%@",error);
//    }];
}


-(void)Noti_wechatLoginBlockMethod:(NSNotification *)noti{
    NSLog(@"noti.object = %@",noti.object);
    if ([noti.object isKindOfClass:[SendAuthResp class]]) {
        SendAuthResp *model = [SendAuthResp mj_objectWithKeyValues:noti.object];
        
        [self WXLoginSuccessBackWithCode:model.code];
    }
}

#pragma mark - 微信登陆后，进行登录
-(void)WXLoginSuccessBackWithCode:(NSString *)code{
    WS(weakself)
//    [self showHudInView:self.view hint:@"登录中"];
//    [MyAPI AppWXLoginSuccessWithCode:code SuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
//                    [MyTool saveLastLoginUserName:self.userModel.phone];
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
//            
//            if ([result isEqualToString:@"301"]) {
//                ZCZWXRegisterViewController *vc = [ZCZWXRegisterViewController new];
//                vc.code = code;
//                [weakself.navigationController pushViewController:vc animated:YES];
//            }
//            [weakself hideHud];
//            [MBProgressHUD showError:message toView:self.view];
//        }
//    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//        [self hideHud];
//        [MBProgressHUD showError:@"注册失败"];
//        NSLog(@"%@",error);
//    }];
}


@end
