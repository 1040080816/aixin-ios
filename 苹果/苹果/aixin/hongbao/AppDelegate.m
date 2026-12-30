//
//  AppDelegate.m
//  hongbao
//
//  Created by luoping on 2017/1/23.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "AppDelegate.h"
#import "ChatViewController.h"
#import "ZCZFirDetailModel.h"

#import "EMNavigationController.h"
#import "ChatDemoHelper.h"
#import <UMShare/UMShare.h>
#import "LaunchIntroductionView.h"
#import "AppDelegate+EaseMob.h"
#import "AppDelegate+Parse.h"
#import "WXApi.h"
#import "ZCZUserModel.h"
#import "AppDelegate+EaseMobDebug.h"
#import <AlipaySDK/AlipaySDK.h>
#import <Bugly/Bugly.h>
#import "UIViewController+HUD.h"

static NSString *const kAppVersion = @"appVersion";
@interface AppDelegate ()<EMClientDelegate,WXApiDelegate,EMChatManagerDelegate>

@property (nonatomic, weak) MainViewController *mainVC;

@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor whiteColor];
    
    //SVProgressHUD
    [SVProgressHUD setMinimumDismissTimeInterval:1.0];
    [SVProgressHUD setDefaultStyle:SVProgressHUDStyleDark];
    
    //注册腾讯BUG提交SDK
    [Bugly startWithAppId:@"ee2ee519b7"];
    
    [self.window makeKeyAndVisible];
    
    //微信
    [WXApi registerApp:@"wx5d425a3b75a30734"];
    
    //注册友盟分享
    [self registerUMShare];
    
    [dAppManager InitChatUserInfo];
    
    NSString *apnsCertName = nil;
#if DEBUG
    apnsCertName = EaseMobAppApnsCertName_debug;
#else
    apnsCertName = EaseMobAppApnsCertName_relese;
#endif
    
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *appkey = [ud stringForKey:@"identifier_appkey"];
    if (!appkey) {
        appkey = EaseMobAppKey;
        [ud setObject:appkey forKey:@"identifier_appkey"];
    }
    
    NSLog(@"EaseKey=%@",appkey);
    
    [self easemobApplication:application
didFinishLaunchingWithOptions:launchOptions
                      appkey:appkey
                apnsCertName:apnsCertName
                 otherConfig:@{kSDKConfigEnableConsoleLogger:[NSNumber numberWithBool:YES]}];
    
    [self getNowVersion];
    
    return YES;
}




-(void)registerUMShare{
    
    [[UMSocialManager defaultManager] openLog:YES];
    
    //[UMSocialGlobal shareInstance].isUsingWaterMark = YES;
    [UMSocialGlobal shareInstance].isClearCacheWhenGetUserInfo = NO;
    
    /* 打开调试日志 */
    //    [[UMSocialManager defaultManager] openLog:YES];
    
    [[UMSocialManager defaultManager] setUmSocialAppkey:@"5a5ef198a40fa3189900000c"];
    
    [self configUSharePlatforms];
    
    [self confitUShareSettings];
    
    
}


- (void)configUSharePlatforms
{
    
    //设置微信的appKey和appSecret
    [[UMSocialManager defaultManager] setPlaform:UMSocialPlatformType_WechatSession appKey:@"wx5d425a3b75a30734" appSecret:@"340e93022af366c57b7c659c55a2e10fc7218c2f" redirectURL:@"http://mobile.umeng.com/social"];
    
    //设置分享到QQ互联的appKey和appSecret
//    [[UMSocialManager defaultManager] setPlaform:UMSocialPlatformType_QQ appKey:@"101450672"  appSecret:@"ee89437ec9041dd2fd1fa93fffccfd1e" redirectURL:@"http://mobile.umeng.com/social"];
    
    //    /* 设置微信的appKey和appSecret */
    //    [[UMSocialManager defaultManager] setPlaform:UMSocialPlatformType_WechatSession appKey:@"wxdfa3df5407d590e4" appSecret:@"babcee4fb9f305adf792196f9eef9a26" redirectURL:@"http://mobile.umeng.com/social"];
    //
    //
    //
    //    /* 设置分享到QQ互联的appID
    //     * U-Share SDK为了兼容大部分平台命名，统一用appKey和appSecret进行参数设置，而QQ平台仅需将appID作为U-Share的appKey参数传进即可。
    //     */
    //    [[UMSocialManager defaultManager] setPlaform:UMSocialPlatformType_QQ appKey:@"1105368252"/*设置QQ平台的appID*/  appSecret:@"KzJ7dmRQsrTVFCpp" redirectURL:@"http://mobile.umeng.com/social"];
    //
    
    
}




- (void)confitUShareSettings
{
    /*
     * 打开图片水印
     */
    //[UMSocialGlobal shareInstance].isUsingWaterMark = YES;
    
    /*
     * 关闭强制验证https，可允许http图片分享，但需要在info.plist设置安全域名
     <key>NSAppTransportSecurity</key>
     <dict>
     <key>NSAllowsArbitraryLoads</key>
     <true/>
     </dict>
     */
    //[UMSocialGlobal shareInstance].isUsingHttpsWhenShareContent = NO;
    
}



- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    [[EMClient sharedClient] applicationDidEnterBackground:application];
}


- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    [[EMClient sharedClient] applicationWillEnterForeground:application];
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
}


- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

//仅支持iOS9以上系统，iOS8及以下系统不会回调
- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options
{
    
    NSLog(@"====options：%@,%@,%@",url.absoluteString,url.host,url.port);
    
    if ([url.host containsString:@"roomId"]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_Share_gotoSearchVC object:url.host userInfo:nil];
    }
    
 
    
    //6.3的新的API调用，是为了兼容国外平台(例如:新版facebookSDK,VK等)的调用[如果用6.2的api调用会没有回调],对国内平台没有影响
    if ([url.host isEqualToString:@"oauth"] || [url.host isEqualToString:@"pay"]){
//        微信登录/支付
        return [WXApi handleOpenURL:url delegate:self];
    }else if ([url.host isEqualToString:@"safepay"]) {
        //跳转支付宝钱包进行支付，处理支付结果
                [[AlipaySDK defaultService] processOrderWithPaymentResult:url standbyCallback:^(NSDictionary *resultDic) {
                    NSLog(@"result = %@",resultDic);
                    //创建一个消息对象
                    NSNotification * notice = [NSNotification notificationWithName:@"Alipay_Pay" object:nil userInfo:resultDic];
                    //发送消息
                    [[NSNotificationCenter defaultCenter]postNotification:notice];
                }];
    }else if ([url.host containsString:@"response_from_qq"] || [url.host containsString:@"platformId=wechat"] || [url.host containsString:@"response"]){
        
        
        BOOL result = [[UMSocialManager defaultManager]  handleOpenURL:url options:options];
        
        if (!result) {
            // 其他如支付等SDK的回调
        }else{
            
            NSLog(@"%@",url.absoluteString);
            //            url    NSURL *    @"wx3bc0bb2ed432005f://platformId=wechat"    0x00000001c40d55b0
            //            url    NSURL *    @"tencent101450672://response_from_qq?source=qq&source_scheme=mqqapi&error=0&version=1&sdkv=3.1"    0x00000001c40ff980
            if ([url.absoluteString containsString:@"error=0"] || [url.absoluteString containsString:@"wx"]) {
                //创建一个消息对象
                NSNotification * notice = [NSNotification notificationWithName: @"UMShare_back" object:@"1" userInfo:@{@"url.host":url.host}];
                //发送消息
                [[NSNotificationCenter defaultCenter]postNotification:notice];
            }else{
                //创建一个消息对象
                NSNotification * notice = [NSNotification notificationWithName: @"UMShare_back" object:@"0" userInfo:@{@"url.host":url.host}];
                //发送消息
                [[NSNotificationCenter defaultCenter]postNotification:notice];
            }
            
            return [[UMSocialManager defaultManager] handleOpenURL:url];
        }
        return result;
        
        
    }
    return NO;
}

//ios8
- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(NSString *)sourceApplication annotation:(id)annotation
{
    
    
    NSLog(@"=====openURL：%@",url.host);
    
    
    if ([url.host isEqualToString:@"oauth"] || [url.host isEqualToString:@"pay"]){
        //微信登录/支付
        return [WXApi handleOpenURL:url delegate:self];
    }else if ([url.host isEqualToString:@"safepay"]) {
//        跳转支付宝钱包进行支付，处理支付结果
                [[AlipaySDK defaultService] processOrderWithPaymentResult:url standbyCallback:^(NSDictionary *resultDic) {
                    NSLog(@"result = %@",resultDic);
                    //创建一个消息对象
                    NSNotification * notice = [NSNotification notificationWithName:@"Alipay_Pay" object:nil userInfo:resultDic];
                    //发送消息
                    [[NSNotificationCenter defaultCenter]postNotification:notice];
                }];
    }else{
        BOOL result = [[UMSocialManager defaultManager] handleOpenURL:url sourceApplication:sourceApplication annotation:annotation];
        
        
        if (!result) {
            // 其他如支付等SDK的回调
        }
        return result;
    }
    return NO;
}


- (BOOL)application:(UIApplication *)application handleOpenURL:(NSURL *)url
{
    
    NSLog(@"=====handleOpenURL");
    
    
    if ([url.host isEqualToString:@"oauth"] || [url.host isEqualToString:@"pay"]){
        //微信登录/支付
        return [WXApi handleOpenURL:url delegate:self];
    }else if ([url.host isEqualToString:@"safepay"]) {
//        跳转支付宝钱包进行支付，处理支付结果
                [[AlipaySDK defaultService] processOrderWithPaymentResult:url standbyCallback:^(NSDictionary *resultDic) {
                    NSLog(@"result = %@",resultDic);
                    //创建一个消息对象
                    NSNotification * notice = [NSNotification notificationWithName:@"Alipay_Pay" object:nil userInfo:resultDic];
                    //发送消息
                    [[NSNotificationCenter defaultCenter]postNotification:notice];
                }];
    }else if ([url.host containsString:@"response_from_qq"] || [url.host containsString:@"platformId=wechat"] || [url.host containsString:@"response"]){
        BOOL result = [[UMSocialManager defaultManager] handleOpenURL:url];
        
        if (!result) {
            // 其他如支付等SDK的回调
        }else{
            NSLog(@"%@",url.absoluteString);
            
            if ([url.absoluteString containsString:@"error=0"] || [url.absoluteString containsString:@"wx"]) {
                //创建一个消息对象
                NSNotification * notice = [NSNotification notificationWithName: @"UMShare_back" object:@"1" userInfo:@{url.host:@"url.host"}];
                //发送消息
                [[NSNotificationCenter defaultCenter]postNotification:notice];
            }else{
                //创建一个消息对象
                NSNotification * notice = [NSNotification notificationWithName: @"UMShare_back" object:@"0" userInfo:@{url.host:@"url.host"}];
                //发送消息
                [[NSNotificationCenter defaultCenter]postNotification:notice];
            }
            return [[UMSocialManager defaultManager] handleOpenURL:url];
        }
        return result;
    }
    return NO;
}

#pragma mark -  微信代理调用的方法
-(void) onReq:(BaseReq *)resp{
    NSLog(@"===resp:%@,%@",[resp mj_keyValues],[resp class]);
    
    if ([resp isKindOfClass:[SendAuthResp class]]) {
        //微信登录
        [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_wechatLoginBlockMethod object:resp];
    }else if ([resp isKindOfClass:[PayResp class]]){
        //微信支付
        //        errCode = 0;
        //        returnKey = "";
        //        type = 0;
//        [[NSNotificationCenter defaultCenter] postNotificationName:@"wechatPayBlockMethod" object:[NSString stringWithFormat:@"%d",resp.errCode]];
    }
}

-(void)onResp:(BaseResp *)resp{
    NSLog(@"===resp:%@,%@",[resp mj_keyValues],[resp class]);
    
    if ([resp isKindOfClass:[SendAuthResp class]]) {
        switch (resp.errCode) {
            case 0://用户同意
            {
              
                //微信登录
                [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_wechatLoginBlockMethod object:resp];
            }
                break;
            case -4://用户拒绝授权
               {
                   [MBProgressHUD showMessage:@"用户拒绝授权"];
               }
                break;
            case -2://用户取消
                    [MBProgressHUD showMessage:@"用户取消"];
                break;
            default:
                break;
        }
    }else if ([resp isKindOfClass:[PayResp class]]){
        //微信支付
        //        errCode = 0;
        //        returnKey = "";
        //        type = 0;
        [[NSNotificationCenter defaultCenter] postNotificationName:@"wechatPayBlockMethod" object:[NSString stringWithFormat:@"%d",resp.errCode]];
    }
}
-(void)getNowVersion{
    __weak typeof(self) weakSelf = self;
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/common/versionUpdate",mainUrl_Base] Param:@{@"type":@"iOS"} Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
        DHResultModel * remodel = [DHResultModel dh_setModelByData:error];
        if (remodel.retSuccess) {
            [weakSelf receiveData:remodel.retData];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
}

-   (void)receiveData:(NSDictionary*)dict
{
    if ([dict[@"updateState"] integerValue]==1) {
        //获取APP自身版本号
        NSString *localVersion = [NSString stringWithFormat:@"%@",[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"]];
        if (![dict[@"verInformat"] isEqualToString:localVersion]) {
            UIAlertController *alertVc = [UIAlertController alertControllerWithTitle:@"提示" message:@"您的App不是最新版本，请问是否更新?" preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction *action2 = [UIAlertAction actionWithTitle:@"去更新" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
                //跳转到AppStore，该App下载界面
                NSURL *url = [NSURL URLWithString:dict[@"updateAddress"]];
                [[UIApplication sharedApplication]openURL:url];
            }];
            [alertVc addAction:action2];
            [[UIApplication sharedApplication].keyWindow.rootViewController presentViewController:alertVc animated:YES completion:nil];
        }
    }
    else
    {
        //获取APP自身版本号
        NSString *localVersion = [NSString stringWithFormat:@"%@",[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"]];
        if (![dict[@"verInformat"] isEqualToString:localVersion]) {
            UIAlertController *alertVc = [UIAlertController alertControllerWithTitle:@"提示" message:@"您的App不是最新版本，请问是否更新?" preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction *action1 = [UIAlertAction actionWithTitle:@"暂不更新" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                //                    [alertVc dismissViewControllerAnimated:YES completion:nil];
            }];
            [alertVc addAction:action1];
            UIAlertAction *action2 = [UIAlertAction actionWithTitle:@"去更新" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
                //跳转到AppStore，该App下载界面
                NSURL *url = [NSURL URLWithString:dict[@"updateAddress"]];
                [[UIApplication sharedApplication]openURL:url];
            }];
            [alertVc addAction:action2];
            [[UIApplication sharedApplication].keyWindow.rootViewController presentViewController:alertVc animated:YES completion:nil];
        }
    }
}

@end

