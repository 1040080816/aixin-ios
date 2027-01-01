//
//  ProViewController.m
//  hongbao
//
//  Created by luoping on 2017/4/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ProViewController.h"
#import "NavView.h"
#import <WebKit/WebKit.h>
@interface ProViewController ()<WKNavigationDelegate>
@property (nonatomic,strong)WKWebView *webView;
@end

@implementation ProViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    NavView *nav = [[NavView alloc]initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 64)];
    [nav createNavWithBackWithlefTitle:nil WithLeftImage:@"yes" WithMianTitle:@"协议" WithRightTitle:nil WithLeftSEL:@selector(backClick) WithRightSEL:nil WithViewCtr:self WithColor:[UIColor redColor]];
    [self.view addSubview:nav];

    
    [self simpleUIWebViewTest];
    //     self.eqImg.image = [LBXScanWrapper createQRWithString:@"http://www.hfappkf.com" size:self.eqImg.bounds.size];
}
-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
    
}
- (void)simpleUIWebViewTest {
    WKWebView *webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 64, SWidth,SHeight-64)];
    
    // 2.创建URL
    NSURL *url = [NSURL URLWithString:self.url];
    // 3.创建Request
    NSURLRequest *request =[NSURLRequest requestWithURL:url];
    // 4.加载网页
    [webView loadRequest:request];
    // 5.最后将webView添加到界面
    [self.view addSubview:webView];
    self.webView.navigationDelegate = self;
    self.webView = webView;
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
//开始加载网页
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation{
    
}
//网页加载完成
-(void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
    [self hideHud];
}
//网页加载错误
- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error{
    if (error.code == NSURLErrorCancelled) return;
    [self hideHud];
    [MBProgressHUD showError:@"网络异常，请稍后重试"];
    [self.navigationController popViewControllerAnimated:YES];
}
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error{
    if (error.code == NSURLErrorCancelled) return;
    [self hideHud];
    [MBProgressHUD showError:@"网络异常，请稍后重试"];
    [self.navigationController popViewControllerAnimated:YES];
}


@end

