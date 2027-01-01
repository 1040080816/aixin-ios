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

@interface ZCZMianWebViewController ()<WKNavigationDelegate, WKScriptMessageHandler, UIGestureRecognizerDelegate>{
}

@property (nonatomic,assign) BOOL isAllowSave;

@property (nonatomic,copy) NSString *promptUrlString;

@end

@implementation ZCZMianWebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    _promptUrlString = @"";
    WKWebView *webView = [[WKWebView alloc] initWithFrame:self.view.bounds];
    webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    webView.navigationDelegate = self;
    webView.opaque = NO;
    [self.view addSubview:webView];
    self.webView = webView;
    self.view.backgroundColor = [UIColor colorWithRed:255/255.0 green:77/255.0 blue:87/255.0 alpha:1.0];
    self.webView.scrollView.backgroundColor = [UIColor colorWithRed:255/255.0 green:77/255.0 blue:87/255.0 alpha:1.0];
    if (@available(iOS 14.0, *)) {
        self.webView.backgroundColor = [UIColor colorWithRed:255/255.0 green:77/255.0 blue:87/255.0 alpha:1.0];
    }
    if (@available(iOS 11.0, *)) {
        self.webView.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    self.webView.scrollView.contentInset = UIEdgeInsetsZero;
    self.webView.scrollView.scrollIndicatorInsets = UIEdgeInsetsZero;
    WKUserContentController *ucc = self.webView.configuration.userContentController;
    NSString *shim = @"window.app = window.app || {}; window.app.saveImageView = function(){ window.webkit.messageHandlers.app.postMessage(saveImageView); };";
    [ucc addUserScript:[[WKUserScript alloc] initWithSource:shim injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:NO]];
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

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"app"];
}
- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"app"];
}

-   (void)getwebUrl
{
    if ([self.title isEqualToString:@"充值"]) {
        NSString *baseUrl = self.customRechargeUrl.length > 0 ? self.customRechargeUrl : dAppManager.commonModel.rechargeUrl;
        NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%@",baseUrl,dAppManager.currentUser.token]]];
        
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

- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    NSURLRequest *request = navigationAction.request;
    NSString *urlString = request.URL.absoluteString;
    NSLog(@"====urlString:%@", urlString);
    if ([urlString hasPrefix:@"alipay://alipayclient/"]) {
        if ([[UIApplication sharedApplication] canOpenURL:request.URL]) {
            [[UIApplication sharedApplication] openURL:request.URL options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
            }];
        }
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    if ([urlString containsString:@"alipays://platformapi/startapp"]) {
        NSRange range = [urlString rangeOfString:@"alipays://platformapi/startapp"];
        NSString *resultStr = [urlString substringFromIndex:range.location];
        NSURL *alipayURL = [NSURL URLWithString:resultStr];
        [[UIApplication sharedApplication] openURL:alipayURL options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
        }];
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    if ([urlString containsString:@"https://ds.alipay.com/"]) {
        NSRange range = [urlString rangeOfString:@"https://ds.alipay.com/"];
        NSString *resultStr = [urlString substringFromIndex:range.location];
        NSURL *alipayURL = [NSURL URLWithString:resultStr];
        [[UIApplication sharedApplication] openURL:alipayURL options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
        }];
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    if ([urlString containsString:@"wxp://"]) {
        NSRange range = [urlString rangeOfString:@"wxp://"];
        NSString *resultStr = [urlString substringFromIndex:range.location];
        NSURL *alipayURL = [NSURL URLWithString:resultStr];
        [[UIApplication sharedApplication] openURL:alipayURL options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
        }];
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    if ([urlString containsString:@"about:blank"]) {
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    NSDictionary *requestHeaders = request.allHTTPHeaderFields;
    if (requestHeaders[@"token"] && requestHeaders[@"clienttype"]) {
        decisionHandler(WKNavigationActionPolicyAllow);
        return;
    }
    NSMutableURLRequest *mutableRequest = [request mutableCopy];
    [mutableRequest setValue:[MyTool getToken] forHTTPHeaderField:@"token"];
    [mutableRequest setValue:@"ios" forHTTPHeaderField:@"clienttype"];
    [webView loadRequest:mutableRequest];
    decisionHandler(WKNavigationActionPolicyCancel);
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

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error{
    NSLog(@"%@",error);
}
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error{
    NSLog(@"%@",error);
}



- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
}
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    if ([message.body isEqualToString:@"saveImageView"]) {
        [self saveImageView];
    }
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
            UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
            [actionSheet addAction:[UIAlertAction actionWithTitle:@"保存到相册" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                [self saveImageView];
            }]];
            [actionSheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
            [self presentViewController:actionSheet animated:YES completion:nil];
        });
    });
}

-(void)saveImageView{
    [self.webView takeSnapshotWithConfiguration:nil completionHandler:^(UIImage * _Nullable snapshotImage, NSError * _Nullable error) {
        if (error || !snapshotImage) {
            [MBProgressHUD showError:@"保存失败"];
            return;
        }
        UIImageWriteToSavedPhotosAlbum(snapshotImage, self, @selector(imageSavedToPhotosAlbum:didFinishSavingWithError:contextInfo:), nil);
    }];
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

