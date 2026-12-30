//
//  ShopViewController.m
//  hongbao
//
//  Created by luoping on 2017/4/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ShopViewController.h"

@interface ShopViewController ()<UIWebViewDelegate>
@property (nonatomic,strong)UIWebView *webView;
@end

@implementation ShopViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.automaticallyAdjustsScrollViewInsets = YES;
    self.navigationItem.title = self.navTitle;
    [self simpleUIWebViewTest];
    //     self.eqImg.image = [LBXScanWrapper createQRWithString:@"http://www.hfappkf.com" size:self.eqImg.bounds.size];
}
-(void)viewWillDisappear:(BOOL)animated{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"shop" object:nil];
   
}
- (void)simpleUIWebViewTest {
    UIWebView *webView = [[UIWebView alloc] initWithFrame:CGRectMake(0, 0, SWidth,SHeight)];
    // 2.创建URL
    NSURL *url = [NSURL URLWithString:self.url];
    // 3.创建Request
    NSURLRequest *request =[NSURLRequest requestWithURL:url];
    // 4.加载网页
    [webView loadRequest:request];
    // 5.最后将webView添加到界面
    [self.view addSubview:webView];
    self.webView.delegate = self;
    self.webView = webView;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
//开始加载网页
- (void)webViewDidStartLoad:(UIWebView *)webView{
}
//网页加载完成
-(void)webViewDidFinishLoad:(UIWebView *)webView{
    [self hideHud];
}
//网页加载错误
- (void)webView:(UIWebView *)webView didFailLoadWithError:(NSError *)error{
    [self hideHud];
    [MBProgressHUD showError:@"网络异常，请稍后重试"];
    [self.navigationController popViewControllerAnimated:YES];
}
@end
