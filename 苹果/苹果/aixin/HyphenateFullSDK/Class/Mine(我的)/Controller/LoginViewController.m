//
//  LoginViewController.m
//  RedPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//
#import "LoginViewController.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>
#import "ZCZRegisterViewController.h"
#import "MBProgressHUD+Add.h"
#import <Hyphenate/Hyphenate.h>
#import "MyAPI.h"
#import "MyTool.h"
#import "AppDelegate.h"
#import "MainViewController.h"
#import "EMNavigationController.h"
#import "ApplyViewController.h"
#import "ChatDemoHelper.h"
#import "LoginModel.h"
#import "ForgetPdViewController.h"
#import "ChatViewController2.h"
#import "ZCZHomeListModel.h"
#import "DHResultModel.h"
@interface LoginViewController ()<UITextFieldDelegate,UIApplicationDelegate>
@property (nonatomic,strong)UILabel *label1;
@property (nonatomic,strong)UILabel *label2;
@property (nonatomic,strong)UITextField *phoneTF;
@property (nonatomic,strong)UITextField *pdTF;
@property (nonatomic,strong)UIImageView *img1;
@property (nonatomic,strong)UIButton *loginBtn;
@end

@implementation LoginViewController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
//    if (![MyTool isObjectNULL:_phoneTF]) {
//        if (![MyTool isNULL:[MyTool getLastLoginUserName]]) {
//            self.phoneTF.text = [MyTool getLastLoginUserName];
//        }
//    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self config];
   
}
-(void)LoadDate{
    //暂时不用了，审核状态直接在我的页面读取数据判断
    return;
    __weak typeof(self) weakSelf = self;
    
    [MyAPI AppStatusWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic =  (NSDictionary *)json;
        NSLog(@"AppStatusWithSuccessBlock.dic:%@",dic);
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        NSString *data1 = [NSString stringWithFormat:@"%@",dic[@"data"]];
        
        if ([result boolValue] == YES){
           
            NSLog(@"data为%@",data1);
            [MyTool SetInfoWith:@"checknew" AndValue:data1];
            [weakSelf login];
        }
        
      } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
          [weakSelf hideHud];
          [MBProgressHUD showError:@"登录失败,请稍后重试"];
    }];
}
-(void)config{
    self.view.backgroundColor = [UIColor whiteColor];
    UIImageView *bgImageView = [[UIImageView alloc]initWithFrame:self.view.frame];
    bgImageView.image = [UIImage imageNamed:@"img_loginBg"];
    [self.navigationController.navigationBar setHidden:YES];
    [self.view addSubview:bgImageView];
    UIImageView *img1 = [[UIImageView alloc]init];
    img1.image = [UIImage imageNamed:@"img_registerIcon"];
    [self.view addSubview:img1];
    [img1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view.mas_centerX);
        make.top.equalTo(self.view).offset(self.view.height*0.1);
        make.height.mas_equalTo(self.view.width*0.77);
        make.width.mas_equalTo(self.view.width*0.77);
    }];
    self.img1 = img1;
    img1.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(tapClick:)];
    [self.view addGestureRecognizer:tap];
    //输入手机号
    UITextField *tf = [[UITextField alloc]init];
    tf.backgroundColor = [UIColor colorWithRed:240/255.0 green:212/255.0 blue:205/255.0 alpha:1.0];
    tf.layer.cornerRadius = 10;
    tf.delegate = self;
    tf.textColor = [UIColor colorWithRed:204/255.0 green:75/255.0 blue:64/255.0 alpha:1.0];
    tf.textAlignment = NSTextAlignmentCenter;
    tf.keyboardType = UIKeyboardTypeNumberPad;
    tf.layer.masksToBounds = YES;
    tf.placeholder = @"输入用户名";
    
    self.phoneTF = tf;
    
    [img1 addSubview:tf];
    
    if (![MyTool isNULL:[MyTool getLastLoginUserName]]) {
        self.phoneTF.text = [MyTool getLastLoginUserName];
    }
    
    [tf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(img1.mas_left).offset(20);
        make.right.equalTo(img1.mas_right).offset(-20);
        make.top.equalTo(img1).offset(self.view.width*0.77*0.15);
        make.height.mas_equalTo(self.view.width*0.77*0.17);
    }];
//    UILabel *lb1 = [[UILabel alloc]init];
//    lb1.text = @"输入用户名";
//    lb1.textColor = [UIColor colorWithRed:204/255.0 green:75/255.0 blue:64/255.0 alpha:1.0];
//    lb1.textAlignment = NSTextAlignmentCenter;
//    lb1.userInteractionEnabled = NO;
//    [img1 addSubview:lb1];
//    [lb1 mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(img1.mas_left).offset(20);
//        make.right.equalTo(img1.mas_right).offset(-20);
//        make.top.equalTo(img1).offset(self.view.width*0.77*0.15);
//        make.height.mas_equalTo(self.view.width*0.77*0.17);
//    }];
//    self.label1 = lb1;
    //输入密码
    UITextField *tf1 = [[UITextField alloc]init];
    tf1.backgroundColor = [UIColor colorWithRed:240/255.0 green:212/255.0 blue:205/255.0 alpha:1.0];
    tf1.delegate =self;
    tf1.placeholder = @"输入密码";
    self.pdTF = tf1;
    tf1.textColor = [UIColor colorWithRed:204/255.0 green:75/255.0 blue:64/255.0 alpha:1.0];
    tf1.secureTextEntry = YES;
    tf1.textAlignment =  NSTextAlignmentCenter;;
    tf1.layer.cornerRadius = 10;
    tf1.layer.masksToBounds = YES;
    
    [img1 addSubview:tf1];
    [tf1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(img1.mas_left).offset(20);
        make.right.equalTo(img1.mas_right).offset(-20);
        make.top.equalTo(tf.mas_bottom).offset(self.view.width*0.77*0.15*0.5);
        make.height.mas_equalTo(self.view.width*0.77*0.17);
    }];

//    UILabel *lb2 = [[UILabel alloc]init];
//    lb2.text = @"输入密码";
//    lb2.textColor = [UIColor colorWithRed:204/255.0 green:75/255.0 blue:64/255.0 alpha:1.0];
//    lb2.textAlignment = NSTextAlignmentCenter;
//    lb2.userInteractionEnabled = NO;
//    [img1 addSubview:lb2];
//    self.label2 = lb2;
//    [lb2 mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(img1.mas_left).offset(20);
//        make.right.equalTo(img1.mas_right).offset(-20);
//        make.top.equalTo(tf.mas_bottom).offset(self.view.width*0.77*0.15*0.5);
//        make.height.mas_equalTo(self.view.width*0.77*0.17);
//    }];
    //忘记密码
    UIButton *btn1 = [[UIButton alloc]init];
    [btn1 setTitle:@"忘记密码？" forState:UIControlStateNormal];
    [btn1 setTitleColor:[UIColor colorWithRed:240/255.0 green:212/255.0 blue:205/255.0 alpha:1.0] forState:UIControlStateNormal];
    [btn1 addTarget:self action:@selector(forgetPd) forControlEvents:UIControlEventTouchUpInside];
    [img1 addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(img1).offset(-20);
        make.height.mas_equalTo(30);
        make.top.equalTo(tf1.mas_bottom).offset(15);
        make.width.mas_equalTo(100);
    }];
    btn1.titleLabel.font = [MyTool FONT:14];
    // 登录按钮
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 setTitle:@"登录" forState:UIControlStateNormal];
    [btn2 setTitleColor:[UIColor colorWithRed:204/255.0 green:75/255.0 blue:64/255.0 alpha:1.0] forState:UIControlStateNormal];
    btn2.backgroundColor = [UIColor colorWithRed:240/255.0 green:212/255.0 blue:205/255.0 alpha:1.0];
    [btn2 addTarget:self action:@selector(loginClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn2];
    btn2.layer.cornerRadius = self.view.width*0.77*0.25*0.5;
    btn2.layer.masksToBounds = YES;
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(img1.mas_centerX);
        make.top.equalTo(img1.mas_bottom).offset(-self.view.width*0.77*0.22);
        make.height.width.mas_equalTo(self.view.width*0.77*0.25);
    }];
    self.loginBtn = btn2;
    UIButton *btn3 = [[UIButton alloc]init];
    [btn3 setTitle:@"还没有账号，立即注册" forState:UIControlStateNormal];
    [btn3 addTarget:self action:@selector(registerClick) forControlEvents:UIControlEventTouchUpInside];
    btn3.titleLabel.font = [MyTool FONT:14];
    [self.view addSubview:btn3];
    [btn3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(bgImageView.mas_bottom).offset(-20);
        make.left.equalTo(bgImageView.mas_left).offset(20);
         make.right.equalTo(bgImageView.mas_right).offset(-20);
        make.height.mas_equalTo(30);
    }];
    NSString *lastcount = [MyTool GetInfoWith:@"lastcount"];
    if (![MyTool JudgeIsEmpty:lastcount]) {
      self.label1.alpha = 0;
        self.phoneTF.text = lastcount;
    }

}
-(void)registerClick{
    ZCZRegisterViewController *vc = [[ZCZRegisterViewController alloc]init];
    [vc setModalTransitionStyle:UIModalTransitionStyleFlipHorizontal];
    [self presentViewController:vc animated:YES completion:^{
        
    }];

}
-(void)tapClick:(UITapGestureRecognizer *)tap{
    [tap.view endEditing:YES];
    [self.img1 mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view.mas_centerX);
        make.top.equalTo(self.view).offset(self.view.height*0.31);
        make.height.mas_equalTo(self.view.width*0.77);
        make.width.mas_equalTo(self.view.width*0.77);
    }];
}
-(void)loginClick{
    //1.判断是否为空
    if (self.phoneTF.text.length == 0 || self.pdTF.text.length == 0) {
        
        [MBProgressHUD showError:@"用户名或密码为空"];
        return;
    }else{
//         [self LoadDate];
         [MyTool SetInfoWith:@"check" AndValue:@"1"];
        [self login];
        
    }

}
-(void)login{
    [self showHudInView:self.view hint:@"正在登录"];
    
    __weak typeof(self) weakself = self;
    [MyAPI AppLoginWithUsername:self.phoneTF.text WithPassword:self.pdTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakself hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            weakself.userModel = [ZCZUserModel mj_objectWithKeyValues:retmodel.retData];
            
            [MyTool SetInfoWith:@"check" AndValue:@"1"];
            
            [MyTool saveLastLoginUserName:weakself.userModel.phone];
            
            [MyTool saveUserModel:self.userModel];

            if (![MyTool isNULL:self.userModel.userid]){
                EMNavigationController *navigationController = nil;
                
                EMError *error = [[EMClient sharedClient] loginWithUsername:self.userModel.userid password:@"123456"];
                
                if (error) {
                    NSLog(@"%@",error.errorDescription);
                    
                    [MBProgressHUD showError:error.errorDescription  toView:self.view];
                }else{
                    //自动登陆默认是关闭的
                    //设置自动登陆
                    [[EMClient sharedClient].options setIsAutoLogin:YES];
                    [MBProgressHUD showSuccess:@"登录成功" toView:weakself.view];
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
                    [self autoEnterInviteRoomWithNavigationController:navigationController];
                }
                
            }else{
                [weakself hideHud];
                [MBProgressHUD showError:message];
            }
        }else{
            
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [weakself hideHud];
        [MBProgressHUD showError:@"登录失败"];
    }];

}
-(void)forgetPd{

    [self.navigationController pushViewController: [ForgetPdViewController new] animated:YES];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(BOOL)textFieldShouldBeginEditing:(UITextField *)textField{
    if (textField == self.phoneTF) {
        self.label1.alpha = 0;
        [self.img1 mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.view.mas_centerX);
            make.top.equalTo(self.view).offset(self.view.height*0.31-80);
            make.height.mas_equalTo(self.view.width*0.77);
            make.width.mas_equalTo(self.view.width*0.77);
        }];
    }else{
        self.label2.alpha = 0;
        [self.img1 mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.view.mas_centerX);
            make.top.equalTo(self.view).offset(self.view.height*0.31-80);
            make.height.mas_equalTo(self.view.width*0.77);
            make.width.mas_equalTo(self.view.width*0.77);
        }];
    }

    return  YES;
}
-(BOOL)textFieldShouldEndEditing:(UITextField *)textField{
    NSLog(@"结束编辑的时候");
    if (textField == self.phoneTF && textField.text.length == 0) {
        self.label1.alpha = 1;
    }
    if (textField == self.pdTF && textField.text.length == 0)
    {
        self.label2.alpha = 1;
    }
    return YES;
}

- (void)autoEnterInviteRoomWithNavigationController:(EMNavigationController *)navigationController {
    NSString *key = [NSString stringWithFormat:@"autoEnterInviteRoom_%@", self.userModel.userid];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:key]) {
        return;
    }
    [MyAPI AppGetUserInviteRoomWithPage:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHObjectListModel *ret = [DHObjectListModel dh_setModelByData:json];
        if (!ret.retSuccess || ![ret.retData isKindOfClass:[DHObjectListModel class]]) {
            return;
        }
        DHObjectListModel *obj = (DHObjectListModel *)ret.retData;
        if (obj.list.count == 0) {
            return;
        }
        ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:obj.list.firstObject];
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:key];
        [[NSUserDefaults standardUserDefaults] synchronize];
        dispatch_async(dispatch_get_main_queue(), ^{
            ChatViewController2 *chatVC = [[ChatViewController2 alloc] initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeChatRoom roomType:[model.type integerValue]];
            chatVC.roomId = model.huanxinGroupId;
            [navigationController pushViewController:chatVC animated:YES];
        });
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
    }];
}

@end
