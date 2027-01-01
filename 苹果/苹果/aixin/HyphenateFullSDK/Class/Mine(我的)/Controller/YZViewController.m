//
//  YZViewController.m
//  hongbao
//
//  Created by admin on 2019/1/2.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "YZViewController.h"
#import "ApplyViewController.h"
#import "EMNavigationController.h"
#import "AppDelegate.h"
#import "ChatDemoHelper.h"

@interface YZViewController ()

@end

@implementation YZViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    _phoneTF.text=_phone;
    
    // Do any additional setup after loading the view from its nib.
}

- (IBAction)backAct:(UIButton *)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)getCodeAction:(UIButton *)sender {
    if (self.phoneTF.text.length != 11) {
        [self showHint:@"请输入11位手机号码"];
        return;
    }
    
    WS(weakself)
    [MyAPI AppGetPhoneCodeWithPhone:self.phoneTF.text WithMark:@"2" WithCaptcha:_txTF.text WithRandoms:[NSString stringWithFormat:@"%d",self.num] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [MBProgressHUD hideHUDForView:weakself.view];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        if ([result isEqualToString:@"0"]){
            [weakself getVerifyCode];
            [weakself showHint:message];
        }else{
            [weakself showHint:message];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [self showHint:@"请求失败，请稍后尝试"];
        [MBProgressHUD hideHUDForView:self.view];
    }];
}

-   (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    self.num = (arc4random() % 100000);
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/common/getCaptcha?random=%d",mainUrl_Base,self.num]]];
    NSURLRequest *newRequest = [request copy];
    if (!self.txView) {
        WKWebView *webView = [[WKWebView alloc] initWithFrame:CGRectMake(160, 7, 108, 40)];
        webView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleBottomMargin;
        UIView *container = [self.view viewWithTag:1001];
        [container addSubview:webView];
        self.txView = webView;
    }
    [self.txView loadRequest:newRequest];
}

-(void)getVerifyCode{
    __block int timeout=59; //倒计时时间
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    dispatch_source_t _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0,queue);
    dispatch_source_set_timer(_timer,dispatch_walltime(NULL, 0),1.0*NSEC_PER_SEC, 0); //每秒执行
    dispatch_source_set_event_handler(_timer, ^{
        if(timeout<=0){ //倒计时结束，关闭
            dispatch_source_cancel(_timer);
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.sendCodeBtn setTitle:@"获取验证码" forState:UIControlStateNormal];
                self.sendCodeBtn.userInteractionEnabled = YES;
            });
        }else{
            //            int minutes = timeout / 60;
            int seconds = timeout % 60;
            NSString *strTime = [NSString stringWithFormat:@"%.2d", seconds];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.sendCodeBtn setTitle:[NSString stringWithFormat:@"已发送(%@)",strTime] forState:UIControlStateNormal];
                self.sendCodeBtn.userInteractionEnabled = NO;
            });
            timeout--;
        }
    });
    dispatch_resume(_timer);
}

- (IBAction)btnAct:(UIButton *)sender {
    
    if ([MyTool isNULL:_phoneTF.text]) {
        [self showHint:_phoneTF.placeholder];
        return;
    }
    
    if ([MyTool isNULL:_txTF.text]) {
        [self showHint:_txTF.placeholder];
        return;
    }
    
    if ([MyTool isNULL:_codeTF.text]) {
        [self showHint:_codeTF.placeholder];
        return;
    }
    
    [self showHudInView:self.view hint:@"正在验证"];
    __weak typeof(self) weakself = self;
    NSDictionary* dict=@{@"captcha":_txTF.text,@"randoms":[NSString stringWithFormat:@"%d",self.num],@"phone":_phoneTF.text,@"phoneCode":_codeTF.text};
    
       [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/user/smsValidateCapha",mainUrl_Base] params:dict success:^(NSURLSessionDataTask * _Nonnull task, id  _Nonnull responseObject) {
           NSDictionary* dic=responseObject;
           
           [weakself hideHud];
           NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
           
           if ([dic[@"result"] integerValue]==0) {
               if (![MyTool isNULL:self.userModel.userid]){
                   EMNavigationController *navigationController = nil;
                   
                   EMError *error = [[EMClient sharedClient] loginWithUsername:[NSString stringWithFormat:@"%@-aixin",self.userModel.userid] password:@"123456"];
                   
                   if (error) {
                       NSLog(@"errorDescription:%@",error.errorDescription);
                       
                       [MBProgressHUD showError:@"登录失败,请重新登录" toView:self.view];
                       
                       NSMutableDictionary *params = [NSMutableDictionary dictionary];
                       [params setObject:@"2" forKey:@"type"];
                       [params setObject:self.phoneTF.text forKey:@"phone"];
                       [params setObject:self.userModel.userid forKey:@"userId"];
                       [params setObject:[NSString stringWithFormat:@"%d",error.code] forKey:@"errorCode"];
                       if ([MyTool isNULL:error.errorDescription]) {
                           [params setObject:@"" forKey:@"errorText"];
                       }else{
                           [params setObject:[NSString stringWithFormat:@"%@",error.errorDescription] forKey:@"errorText"];
                       }
                       
                       //提交错误记录的接口
                       [MyAPI AppSubmitLoginErrLogWithParam:params WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                           
                       } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                           [MBProgressHUD showError:@"请求失败，请稍后重试"];
                       }];
                   }else{
                       [MyTool saveLastLoginUserName:weakself.phoneTF.text];
                       //自动登陆默认是关闭的
                       //设置自动登陆
                       [[EMClient sharedClient].options setIsAutoLogin:YES];
                       [MBProgressHUD showSuccess:@"登录成功" toView:weakself.view];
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
                   [weakself hideHud];
                   [weakself showHint:message];
               }
           }
           else{
               
               [MBProgressHUD showError:message];
           }
       } failure:^(NSURLSessionDataTask * _Nonnull task, NSError * _Nonnull error) {
           [weakself hideHud];
       }];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
