//
//  ZCZMianWebViewController.m
//  hongbao
//
//  Created by admin on 2017/12/26.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZMianWebViewController.h"
#import "ZCZMainWebURLProtocol.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import <AlipaySDK/AlipaySDK.h>

#define AFNET_CachePolicy NSURLRequestReloadIgnoringLocalCacheData

@interface ZCZMianWebViewController ()<UIWebViewDelegate,UIActionSheetDelegate,UIGestureRecognizerDelegate>{
    JSContext * _webviewContext;
}

@property (nonatomic,assign) BOOL isAllowSave;

@property (nonatomic,copy) NSString *promptUrlString;

@end

@implementation ZCZMianWebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    _promptUrlString = @"";
    self.webView.delegate = self;
    self.webView.backgroundColor = [UIColor colorWithRed:255/255.0 green:77/255.0 blue:87/255.0 alpha:1.0];
    self.webView.scrollView.backgroundColor = [UIColor colorWithRed:255/255.0 green:77/255.0 blue:87/255.0 alpha:1.0];
    if (@available(iOS 11.0, *)) {
        self.webView.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    self.webView.scrollView.contentInset = UIEdgeInsetsZero;
    self.webView.scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
    self.webView.delegate = self;
    
    [self getwebUrl];
    
    //    UILongPressGestureRecognizer *longPressGestureRecognizer = [[UILongPressGestureRecognizer alloc]
    //                                  initWithTarget:self
    //                                  action:@selector(showSavePromptView)];
    //
    //    /* numberOfTouchesRequired这个属性保存了有多少个手指点击了屏幕,因此你要确保你每次的点击手指数目是一样的,默认值是为 0. */
    //    longPressGestureRecognizer.numberOfTouchesRequired = 1;
    //    /* Maximum 100 pixels of movement allowed before the gesture is recognized */
    //    /*最大100像素的运动是手势识别所允许的*/
    //    longPressGestureRecognizer.allowableMovement = 100.0f;
    //    /*这个参数表示,两次点击之间间隔的时间长度。*/
    //    longPressGestureRecognizer.minimumPressDuration = 1.0;
    //    [self.webView addGestureRecognizer:longPressGestureRecognizer];
    
    if ([self.title isEqualToString:@"推广海报"]) {
        UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
        rightBtn.title=@"保存二维码";
        rightBtn.target = self;
        rightBtn.action = @selector(showSavePromptView);
        self.navigationItem.rightBarButtonItem = rightBtn;
    }
    
    _isAllowSave = YES;
}

-   (void)getwebUrl
{
    if ([self.title isEqualToString:@"充值"]) {
        NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%@",dAppManager.commonModel.rechargeUrl,dAppManager.currentUser.token]]];
        
        [request setValue:dAppManager.currentUser.token forHTTPHeaderField:@"token"];
        [request setValue:@"ios" forHTTPHeaderField:@"clienttype"];
        NSURLRequest *newRequest = [request copy];
        [self.webView loadRequest:newRequest];
    }else{
        NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/share/share.html?url=%@%@",mainUrl_Base,dAppManager.commonModel.shareUrl,dAppManager.currentUser.inviteCode]]];
        
        [request setValue:dAppManager.currentUser.token forHTTPHeaderField:@"token"];
        [request setValue:@"ios" forHTTPHeaderField:@"clienttype"];
        NSURLRequest *newRequest = [request copy];
        [self.webView loadRequest:newRequest];
    }
//    [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/dictionary/getByParentAndItem",mainUrl_Base] params:@{@"parentCode":@"COMMON_CONFIG",@"itemCode":@"CHARGE_URL"} success:^(NSURLSessionDataTask * _Nonnull task, id  _Nonnull responseObject) {
//        NSDictionary *dic = (NSDictionary *)responseObject;
//
//        if ([dic[@"result"] integerValue]==0&&![dic[@"obj"] isEqualToString:@""]){
//            NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%@",dic[@"obj"],[MyTool getToken]]]];
//            [request setValue:self.userModel.token forHTTPHeaderField:@"token"];
//            [request setValue:@"ios" forHTTPHeaderField:@"clienttype"];
//            NSURLRequest *newRequest = [request copy];
//            [self.webView loadRequest:newRequest];
//        }
//    } failure:^(NSURLSessionDataTask * _Nonnull task, NSError * _Nonnull error) {
//        [MBProgressHUD showError:[error description]];
//    }];
}

// 允许多个手势并发
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}

-(BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType{
    
    NSString *urlString = [[request URL]  absoluteString];
    NSLog(@"====urlString:%@",urlString);
    if ([[request URL].absoluteString hasPrefix:@"alipay://alipayclient/"]) {
        if ([[UIApplication sharedApplication] canOpenURL:[request URL]]) {
            [[UIApplication sharedApplication] openURL:[request URL] options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
                
//                NSString *orderInfo = [[AlipaySDK defaultService] fetchOrderInfoFromH5PayUrl:[request URL].absoluteString];
//                NSLog(@"orderInfo----%@",orderInfo);
//
//                if (orderInfo.length > 0) {
//                    // 调用支付接口进行支付
//                    [[AlipaySDK defaultService]payUrlOrder:orderInfo fromScheme:@"com.haoniu.CW.YuanXiao" callback:^(NSDictionary* result) {
//                        // 处理返回结果
//                        NSString* resultCode = result[@"resultCode"];
//                        //建议操作: 根据resultCode做处理
//
//                        NSLog(@"%@",resultCode);
//
//                        // returnUrl 代表 第三方App需要跳转的成功页URL
//                        NSString* returnUrl = result[@"returnUrl"];
//
//                        NSLog(@"第三方url----%@",returnUrl);
//                        //建议操作: 打开returnUrl
//                    }];
//                }
                
            }];
        }
        return NO;
    }
    
//    NSString * orderInfo = [[AlipaySDK defaultService] fetchOrderInfoFromH5PayUrl:[request.URL absoluteString]];
//    NSLog(@"orderInfo:%@",orderInfo);
//    if (orderInfo.length > 0) {
//
//        [[AlipaySDK defaultService] payUrlOrder:orderInfo fromScheme:@"com.tiaosui.tiaoSuiAPP" callback:^(NSDictionary *resultDic) {
//            NSLog(@"resultDic = %@",resultDic);
//            [[NSNotificationCenter defaultCenter] removeObserver:@"Alipay_Pay"];
//            //创建一个消息对象
//            NSNotification * notice = [NSNotification notificationWithName:@"Alipay_Pay" object:nil userInfo:resultDic];
//            //发送消息
//            [[NSNotificationCenter defaultCenter]postNotification:notice];
//        }];
//        return NO;
//    }
    
//    _promptUrlString = [NSString stringWithFormat:@"%@！！！%@",_promptUrlString,urlString];
//
//    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"提示"
//                                                    message:_promptUrlString
//                                                   delegate:nil cancelButtonTitle:@"确认" otherButtonTitles:nil];
//    [alert show];
    
    NSMutableURLRequest *mutableRequest = [request mutableCopy];
    
    NSDictionary *requestHeaders = request.allHTTPHeaderFields;
    
    //alipays://platformapi/startapp?saId=10000007&clientVersion=3.7.0.0718&qrcode=https%3A%2F%2Fqr.alipay.com%2FFKX034527BJMFH2L7L0502%3F_s%3Dweb-other
//    https://qr.alipay.com/FKX04806QHHDXSEZ2UJM8A
//    alipays://platformapi/startapp?saId=10000007&clientVersion=3.7.0.0718&qrcode=https%3A%2F%2Fqr.alipay.com%2FFKX04806QHHDXSEZ2UJM8A%3F_s%3Dweb-other
    if ( [urlString containsString:@"alipays://platformapi/startapp"]) {
        //-----------方法1------------
        NSRange range = [urlString rangeOfString:@"alipays://platformapi/startapp"]; //截取的字符串起始位置
        NSString * resultStr = [urlString substringFromIndex:range.location]; //截取字符串
        
        NSURL *alipayURL = [NSURL URLWithString:resultStr];
        
        [[UIApplication sharedApplication] openURL:alipayURL options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
            
        }];
        return YES;
    }
    
    if ( [urlString containsString:@"https://ds.alipay.com/"]) {
        //-----------方法1------------
        NSRange range = [urlString rangeOfString:@"https://ds.alipay.com/"]; //截取的字符串起始位置
        NSString * resultStr = [urlString substringFromIndex:range.location]; //截取字符串
        
        NSURL *alipayURL = [NSURL URLWithString:resultStr];
        
        [[UIApplication sharedApplication] openURL:alipayURL options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
            
        }];
        return YES;
    }
    
    
    if ( [urlString containsString:@"wxp://"]) {
        //-----------方法1------------
        NSRange range = [urlString rangeOfString:@"wxp://"]; //截取的字符串起始位置
        NSString * resultStr = [urlString substringFromIndex:range.location]; //截取字符串
        
        NSURL *alipayURL = [NSURL URLWithString:resultStr];
        
        [[UIApplication sharedApplication] openURL:alipayURL options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
            
        }];
        
        //-----------方法2------------
        
        //        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlString] options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
        //        }];
        
        
        return YES;
    }
    
    if ([urlString containsString:@"about:blank"]) {
////        if ([self.webView canGoBack]) {
////            [self.webView goBack];
////        }else{
//            [self.navigationController popViewControllerAnimated:YES];
////        }
        return NO;
    }
    
    // 判断请求头是否已包含，如果不判断该字段会导致webview加载时死循环
    
    if (requestHeaders[@"token"] && requestHeaders[@"clienttype"]) {
        
        return YES;
        
    } else {
        
        [mutableRequest setValue:[MyTool getToken] forHTTPHeaderField:@"token"];
        
        [mutableRequest setValue:@"ios" forHTTPHeaderField:@"clienttype"];
        
        request = [mutableRequest copy];
        
        [webView loadRequest:request];
        
        return NO;
        
    }
    
    return YES;
}

-(void)applicationWebLoad:(NSString *)urlString

{
    
    UIApplication *application=[UIApplication sharedApplication];
    
    NSURL *url =[NSURL URLWithString:urlString];
    
    if ([application canOpenURL:url]) {
        [application openURL:url];
    }
    else
        
    {
        NSLog(@"open url failed");
    }
    
}

- (void)webView:(UIWebView *)webView didFailLoadWithError:(NSError *)error{
    
    NSLog(@"%@",error);
}



-(void)webViewDidFinishLoad:(UIWebView *)webView{
    
    //禁止复制粘贴
    // Disable user selection
    //[webView stringByEvaluatingJavaScriptFromString:@"document.documentElement.style.webkitUserSelect='none';"];
    // Disable callout
    //[webView stringByEvaluatingJavaScriptFromString:@"document.documentElement.style.webkitTouchCallout='none';"];
    
    _webviewContext = [webView valueForKeyPath:@"documentView.webView.mainFrame.javaScriptContext"];
    _webviewContext[@"app"] = self;
}

-(void)waitAllowSave{
    _isAllowSave = YES;
}

-(void)showSavePromptView{
    
    if (!_isAllowSave) {
        return;
    }else{
        _isAllowSave = NO;
        [self performSelector:@selector(waitAllowSave) withObject:nil afterDelay:2];
    }
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        dispatch_async(dispatch_get_main_queue(),^{
            UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"取消" destructiveButtonTitle:nil otherButtonTitles:@"保存到相册", nil];
            actionSheet.delegate = self;
            actionSheet.tag = 1001;
            [actionSheet showInView:self.view];
        });
    });
}

#pragma mark - UIActionSheet delegate
- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (actionSheet.tag==1001) {
        
        if (buttonIndex == 0)
        {
            [self saveImageView];
            
        }else if (buttonIndex == 1){
            
        }else
        {
            //取消
        }
    }
    
}


-(void)saveImageView{
    
    
    CGSize imageSize = [[UIScreen mainScreen] bounds].size;
    
    if (NULL != &UIGraphicsBeginImageContextWithOptions) {
        UIGraphicsBeginImageContextWithOptions(imageSize,NO, 0);
    } else {
        UIGraphicsBeginImageContext(imageSize);
    }
    
    
    
    CGContextRef context =UIGraphicsGetCurrentContext();
    
    for (UIWindow *window in [[UIApplication sharedApplication] windows]) {
        
        if (![window respondsToSelector:@selector(screen)] || [window screen] == [UIScreen mainScreen]) {
            
            CGContextSaveGState(context);
            
            CGContextTranslateCTM(context, [window center].x, [window center].y);
            
            CGContextConcatCTM(context, [window transform]);
            
            CGContextTranslateCTM(context, -[window bounds].size.width*[[window layer] anchorPoint].x, -[window bounds].size.height*[[window layer] anchorPoint].y);
            [[window layer]renderInContext:context];
            CGContextRestoreGState(context);
        }
    }
    
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    
    UIGraphicsEndImageContext();
    
    UIImageWriteToSavedPhotosAlbum(image,self, @selector(imageSavedToPhotosAlbum:didFinishSavingWithError:contextInfo:),nil);
}

- (void)imageSavedToPhotosAlbum:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo

{
    NSString *msg = nil ;
    if (!error) {
        msg = @"保存图片成功" ;
    }else{
        msg = @"保存图片失败" ;
    }
    [self showHint:msg];
    
}

//回调方法
- (void)image: (UIImage *) image didFinishSavingWithError: (NSError *) error contextInfo: (void *) contextInfo
{
    NSString *msg = nil ;
    if(error != NULL){
        msg = @"保存图片失败" ;
    }else{
        msg = @"保存图片成功" ;
    }
    [self showHint:msg];
}


@end

