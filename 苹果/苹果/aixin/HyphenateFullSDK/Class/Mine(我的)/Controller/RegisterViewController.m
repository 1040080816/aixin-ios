//
//  RegisterViewController.m
//  RedPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RegisterViewController.h"
#import "UIView+Util.h"
#import "NavView.h"
#import <Masonry/Masonry.h>
#import "MBProgressHUD+Add.h"
#import "MyAPI.h"
#import "MyTool.h"
#import "AppDelegate.h"
#import "MainViewController.h"
#import "EMNavigationController.h"
#import "ApplyViewController.h"
#import "ChatDemoHelper.h"
#import "LoginModel.h"
#import "ProViewController.h"
#define NUM @"0123456789"
#define ALPHA @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
#define ALPHANUM @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
@interface RegisterViewController ()<UITextFieldDelegate>
@property(nonatomic,strong)UIButton *registerBtn;
@property (nonatomic,strong)UITextField *phoneTF;
@property (nonatomic,strong)UITextField *nickNameTF;
@property (nonatomic,strong)UITextField *pdTF;
@property (nonatomic,strong)UITextField *yzTF;
@property (nonatomic,strong)UITextField *recommendTF;
@property (nonatomic,strong)UIButton *getCodeBtn;
@property (nonatomic,assign)BOOL isDis;
//定时器
@property (strong,nonatomic)NSTimer *timer;
// 时间
@property(assign ,nonatomic)int num;
@end

@implementation RegisterViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self config];
    self.isDis = NO;
}

-(void)endEditing1{
    [self.view endEditing:YES];
}

-(void)config{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(endEditing1)];
    [self.view addGestureRecognizer:tap];
    self.view.backgroundColor  = [UIColor colorWithRed:247/255.0 green:247/255.0 blue:247/255.0 alpha:1.0];
    NavView *nav = [[NavView alloc]initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 64)];
    [nav createNavWithBackWithlefTitle:nil WithLeftImage:@"yes" WithMianTitle:@"注册" WithRightTitle:nil WithLeftSEL:@selector(backClick) WithRightSEL:nil WithViewCtr:self WithColor:[UIColor redColor]];
    [self.view addSubview:nav];
    UIView *view3 = [[UIView alloc]init];
    view3.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:view3];
    [view3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(nav.mas_bottom).offset(10);
        make.left.equalTo(self.view).offset(10);
        make.right.equalTo(self.view).offset(-10);
        make.height.mas_equalTo(50);
    }];
    UIImageView *icon4 = [[UIImageView alloc]init];
    icon4.image = [UIImage imageNamed:@"111q@2x"];
    [view3 addSubview:icon4];
    UITextField *unTf = [[UITextField alloc]init];
//    unTf.placeholder = @"请输入用户名(小写字母或者数字)";
    unTf.placeholder = @"请输入推荐码";
    unTf.keyboardType = UIKeyboardTypeDefault;
//    unTf.delegate = self;
    self.recommendTF = unTf;
    [view3 addSubview:unTf];
    [icon4 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view3).offset(15);
        make.left.equalTo(view3).offset(12);
        make.width.mas_equalTo(20);
        make.height.mas_equalTo(21);
        
    }];
    [unTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view3).offset(15);
        make.left.equalTo(icon4.mas_right).offset(12);
        make.right.equalTo(view3);
        make.height.mas_equalTo(21);
    }];

        UIView *view1 = [[UIView alloc]init];
    view1.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view3.mas_bottom).offset(20);
        make.left.equalTo(self.view).offset(10);
        make.right.equalTo(self.view).offset(-10);
        make.height.mas_equalTo(100);
    }];
    UIColor *lineColor = [UIColor colorWithRed:219/255.0 green:219/255.0 blue:219/255.0 alpha:1.0];
    UIImageView *icon1 = [[UIImageView alloc]init];
    icon1.image = [UIImage imageNamed:@"phone@2x"];
    [view1 addSubview:icon1];
    UITextField *countTf = [[UITextField alloc]init];
    countTf.placeholder = @"请输入11位手机号码";
    countTf.keyboardType = UIKeyboardTypeNumberPad;
    self.phoneTF = countTf;
    [view1 addSubview:countTf];;
    UIView *line1 = [[UIView alloc]init];
    line1.backgroundColor = lineColor;
    [view1 addSubview:line1];
    [icon1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1).offset(15);
        make.left.equalTo(view1).offset(15);
        make.width.mas_equalTo(13);
        make.height.mas_equalTo(21);
        
    }];
    [countTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1).offset(15);
        make.left.equalTo(icon1.mas_right).offset(15);
        make.right.equalTo(view1);
        make.height.mas_equalTo(21);

    }];
    [line1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(view1);
        make.top.equalTo(view1).offset(50);
        make.height.mas_equalTo(1);
    }];
    //
    UIImageView *icon2 = [[UIImageView alloc]init];
    icon2.image = [UIImage imageNamed:@"lock@2x"];
    [view1 addSubview:icon2];
    UITextField *pdTf = [[UITextField alloc]init];
    pdTf.placeholder = @"请设置密码（6-16个字符）";
    pdTf.secureTextEntry = YES;
    self.pdTF = pdTf;
    [view1 addSubview:pdTf];;
    UIView *line2 = [[UIView alloc]init];
    line2.backgroundColor = lineColor;
    [view1 addSubview:line2];
    [icon2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(line1).offset(15);
        make.left.equalTo(view1).offset(15);
        make.width.mas_equalTo(13);
        make.height.mas_equalTo(21);
        
    }];
    [pdTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(line1).offset(15);
        make.left.equalTo(icon2.mas_right).offset(15);
        make.right.equalTo(view1);
        make.height.mas_equalTo(21);
        
    }];
    [line2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(view1);
        make.bottom.equalTo(view1);
        make.height.mas_equalTo(1);
    }];
    //用户名
//    UIView *viewTop = [[UIView alloc]init];
//    viewTop.backgroundColor = [UIColor whiteColor];
//    [self.view addSubview:viewTop];
//    [viewTop mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(view1.mas_bottom).offset(20);
//        make.left.equalTo(self.view).offset(10);
//        make.right.equalTo(self.view).offset(-10);
//        make.height.mas_equalTo(50);
//    }];
//    UIImageView *iconTop = [[UIImageView alloc]init];
//    iconTop.image = [UIImage imageNamed:@"111q@2x"];
//    [viewTop addSubview:iconTop];
//    UITextField *nickNameTF = [[UITextField alloc]init];
//    nickNameTF.placeholder = @"请输入昵称";
//    nickNameTF.autocorrectionType = UITextAutocorrectionTypeNo;
//    self.nickNameTF = nickNameTF;
//    [viewTop addSubview:nickNameTF];
//    [iconTop mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(viewTop).offset(15);
//        make.left.equalTo(viewTop).offset(12);
//        make.width.mas_equalTo(20);
//        make.height.mas_equalTo(21);
//
//    }];
//    [nickNameTF mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(viewTop).offset(15);
//        make.left.equalTo(iconTop.mas_right).offset(12);
//        make.right.equalTo(viewTop);
//        make.height.mas_equalTo(21);
//
//    }];
    

    UIView *view2 = [[UIView alloc]init];
    view2.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:view2];
    [view2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1.mas_bottom).offset(10);
        make.left.equalTo(self.view).offset(10);
        make.right.equalTo(self.view).offset(-10);
        make.height.mas_equalTo(50);
    }];
    UIImageView *icon3 = [[UIImageView alloc]init];
    icon3.image = [UIImage imageNamed:@"suo@2x"];
    [view2 addSubview:icon3];
    UITextField *yzTf = [[UITextField alloc]init];
    yzTf.placeholder = @"请输入短信验证码";
    yzTf.keyboardType = UIKeyboardTypeNumberPad;
    self.yzTF = yzTf;
    [view2 addSubview:yzTf];;
    [icon3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view2).offset(15);
        make.left.equalTo(view2).offset(12);
        make.width.mas_equalTo(20);
        make.height.mas_equalTo(21);
        
    }];
    
    UIButton *btn1 = [[UIButton alloc]init];
    [btn1 setTitle:@"获取验证码" forState:UIControlStateNormal];
    [btn1 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [btn1 setBackgroundColor:[UIColor redColor]];
    [btn1 addTarget:self action:@selector(getyz) forControlEvents:UIControlEventTouchUpInside];
    btn1.layer.cornerRadius = 15;
    btn1.titleLabel.font = [UIFont systemFontOfSize:15];
    btn1.layer.masksToBounds = YES;
    self.getCodeBtn = btn1;
    [view2 addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view2).offset(5);
        make.right.equalTo(view2).offset(-10);
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(100);
    }];
    [yzTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view2).offset(15);
        make.left.equalTo(icon3.mas_right).offset(12);
        make.right.equalTo(btn1.mas_left);
        make.height.mas_equalTo(21);
        
    }];
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 setBackgroundColor:[UIColor whiteColor]];
    btn2.layer.borderWidth = 1;
    btn2.selected = YES;
    [btn2 setImage:[UIImage imageNamed:@"d5c347c165f972e3c9a5ff264c9b61d5@2x"] forState:UIControlStateSelected];
   
    [btn2 addTarget:self action:@selector(surePro:) forControlEvents:UIControlEventTouchUpInside];
    btn2.layer.borderColor = lineColor.CGColor;
    [self.view addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(yzTf.mas_bottom).offset(25);
        make.left.equalTo(self.view).offset(15);
        make.width.mas_equalTo(13);
        make.height.mas_equalTo(13);
    }];
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = @"已经看过并且同意";
    label1.font = [UIFont systemFontOfSize:12];
    label1.textColor = [UIColor colorWithRed:183/255.0 green:183/255.0 blue:183/255.0 alpha:1.0];
    [self.view addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(yzTf.mas_bottom).offset(20);
        make.left.equalTo(btn2.mas_right).offset(10);
        make.width.mas_equalTo(100);
        make.height.mas_equalTo(20);
    }];
    UILabel *label2 = [[UILabel alloc]init];
    label2.text = @"《抢红包APP使用协议》";
    label2.font = [UIFont systemFontOfSize:12];
    label2.textColor = [UIColor colorWithRed:216/255.0 green:76/255.0 blue:80/255.0 alpha:1.0];
    [self.view addSubview:label2];
    [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(yzTf.mas_bottom).offset(20);
        make.left.equalTo(label1.mas_right);
        make.right.equalTo(self.view);
        make.height.mas_equalTo(20);
    }];
    UIButton *btn3 = [[UIButton alloc]init];
    [btn3 setTitle:@"立即注册" forState:UIControlStateNormal];
    [btn3 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn3.selected = NO;
    [btn3 setBackgroundColor:[UIColor  colorWithRed:172/255.0 green:172/255.0 blue:172/255.0 alpha:1.0]];
    
    [btn3 addTarget:self action:@selector(registerBtnClick) forControlEvents:UIControlEventTouchUpInside];
    btn3.layer.cornerRadius = 15;
    btn3.titleLabel.font = [UIFont systemFontOfSize:15];
    btn3.layer.masksToBounds = YES;
    [self.view addSubview:btn3];
    self.registerBtn = btn3;
    [self.registerBtn setEnabled:YES];
     self.registerBtn.backgroundColor = [UIColor redColor];
    [btn3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label2.mas_bottom).offset(20);
        make.left.equalTo(self.view).offset(10);
        make.right.equalTo(self.view).offset(-10);
        make.height.mas_equalTo(45);
    }];
    UIButton *btnl = [[UIButton alloc]init];
     [btnl addTarget:self action:@selector(ReadPro) forControlEvents:UIControlEventTouchUpInside];
      [self.view addSubview:btnl];
    [btnl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view2.mas_bottom);
        make.left.equalTo(btn2.mas_right).offset(20);
        make.right.equalTo(self.view);
        make.height.mas_equalTo(30);
    }];
}
//协议
-(void)ReadPro{
    ProViewController *vc = [[ProViewController alloc]init];
    vc.url = @"http://a.950cq.com/HNRabPacket/page/xy/zcxy.jsp";
    vc.navTitle = @"协议";
//     [self.navigationController.navigationBar setHidden:NO];
    [self.navigationController pushViewController:vc animated:YES];
//     [self.navigationController.navigationBar setHidden:YES];
}
//确认抢红包协议
-(void)surePro:(UIButton *)btn{
    btn.selected = !btn.selected;
    if (btn.selected) {
        [self.registerBtn setEnabled:YES];
        [btn setImage:[UIImage imageNamed:@"d5c347c165f972e3c9a5ff264c9b61d5@2x"] forState:UIControlStateSelected];
        self.registerBtn.backgroundColor = [UIColor redColor];
        
    }else{
        [self.registerBtn setEnabled:NO];
         self.registerBtn.backgroundColor = [UIColor  colorWithRed:172/255.0 green:172/255.0 blue:172/255.0 alpha:1.0];
    }
}
#pragma mark - 注册
-(void)registerBtnClick{
    if ([MyTool JudgeIsEmpty:self.recommendTF.text]){
        [MBProgressHUD showError:@"推荐码不能为空"];
    }else if ([MyTool JudgeIsEmpty:self.phoneTF.text]) {
         [MBProgressHUD showError:@"手机号不能为空"];
    }else if ([MyTool JudgeIsEmpty:self.pdTF.text]){
        [MBProgressHUD showError:@"密码不能为空"];
    }
//    else if ([MyTool JudgeIsEmpty:self.nickNameTF.text]){
//        [MBProgressHUD showError:@"昵称不能为空"];
//    }
    else if ([MyTool JudgeIsEmpty:self.yzTF.text]){
        [MBProgressHUD showError:@"验证码不能为空"];
    }else if (![MyTool isValidateMobile:self.phoneTF.text]){
         [MBProgressHUD showError:@"请输入正确格式手机号"];
    }else if (self.pdTF.text.length<6 || self.pdTF.text.length>16){
        [MBProgressHUD showError:@"密码格式为6-16个字符"];
    }
//    else if ([MyTool IsBig:self.unTF.text]){
//        [MBProgressHUD showError:@"用户名必须是英文小写"];
//    }else if ([MyTool IsHanZhi:self.unTF.text]){
//        [MBProgressHUD showError:@"用户名必须是英文小写"];
//    }else if ([MyTool IsillegalString:self.unTF.text]){
//        [MBProgressHUD showError:@"用户名含有非法字符"];
//    }
//    else if ([MyTool isContainsTwoEmoji:self.unTF.text]){
//        [MBProgressHUD showError:@"昵称含有非法字符"];
//    }
    else
    {
//        [self showHudInView:self.view hint:@"正在注册"];
//        WS(weakSelf)
//        [MyAPI AppRegisterWithPhone:self.phoneTF.text WithPassword:self.pdTF.text WithVcode:self.yzTF.text WithRecommendPhone:self.recommendTF.text WithnickName:self.nickNameTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//            NSDictionary *dic = (NSDictionary *)json;
//            NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//            NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//            NSLog(@"---------%@",dic);
//            if ([result isEqualToString:@"0"]){
//                //                [MyTool SetInfoWith:@"phone" AndValue:self.phoneTF.text];
//                ////                [MBProgressHUD showSuccess:message toView:self.view];
//                [weakSelf showHint:message];
//                [weakSelf.navigationController popViewControllerAnimated:YES];
//                
////                [self login];
//            }else{
//                [self hideHud];
//                [MBProgressHUD showError:message toView:self.view];
//            }
//        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//            [self hideHud];
//            [MBProgressHUD showError:@"注册失败"];
//            NSLog(@"%@",error);
//        }];

    }
    
}

//登录
-(void)login{
    __weak typeof(self) weakself = self;
    
    
    [MyAPI AppLoginWithUsername:self.phoneTF.text WithPassword:self.pdTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [self hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        
        LoginModelData *model1 = [[LoginModelData alloc]initWithString:dic[@"data"] error:nil];
        if ([result boolValue] == YES){
            NSString *username = model1.username;
            NSString *password = model1.password;
            [MyTool SetInfoWith:@"username" AndValue:username];
            [MyTool SetInfoWith:@"lastcount" AndValue:weakself.phoneTF.text];
            [MyTool SetInfoWith:@"nickname" AndValue:model1.nickname];
            [MyTool SetInfoWith:@"password" AndValue:password];
            [MyTool SetInfoWith:[NSString stringWithFormat:@"%@head",username] AndValue:model1.head];
            if (username != nil){
                EMNavigationController *navigationController = nil;
                
                EMError *error = [[EMClient sharedClient] loginWithUsername:model1.username password:password];
                if (error) {
                    [MBProgressHUD showError:error.errorDescription  toView:self.view];
                }else{
                    //自动登陆默认是关闭的
                    //设置自动登陆
                    [[EMClient sharedClient].options setIsAutoLogin:YES];
                    [MBProgressHUD showSuccess:@"登录成功" toView:weakself.view];
                    [self.navigationController popViewControllerAnimated:YES];
                    //切换到主界面
                    [[ApplyViewController shareController] loadDataSourceFromLocalDB];
                    MainViewController *mainController = [[MainViewController alloc] init];
                    navigationController = [[EMNavigationController alloc] initWithRootViewController:mainController];
                    // 环信UIdemo中有用到Parse，您的项目中不需要添加，可忽略此处
                    [ChatDemoHelper shareHelper].mainVC = mainController;
                    [[ChatDemoHelper shareHelper] asyncGroupFromServer];
                    [[ChatDemoHelper shareHelper] asyncConversationFromDB];
                    [[ChatDemoHelper shareHelper] asyncPushOptions];
//                    [[EMClient sharedClient] setApnsNickname:@"罗平爱油菜花"];
                    navigationController.navigationBar.accessibilityIdentifier = @"navigationbar";
                    AppDelegate *appDele = [UIApplication sharedApplication].delegate;
                    appDele.window.rootViewController = navigationController;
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

//获取验证码
-(void)getyz{
    if (![self.phoneTF.text isEqualToString:@""]) {
        self.num = 60;
        self.getCodeBtn.backgroundColor = [UIColor  colorWithRed:172/255.0 green:172/255.0 blue:172/255.0 alpha:1.0];
        [self.getCodeBtn setEnabled:NO];
        [[UIApplication sharedApplication] beginBackgroundTaskWithExpirationHandler:nil];
        self.timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(timeOver) userInfo:nil repeats:YES];
        [[NSRunLoop currentRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
        [self showHudInView:self.view hint:@"正在发送"];
        __weak typeof(self) weakself = self;
//        [MyAPI AppGetPhoneCodeWithPhone:self.phoneTF.text WithMark:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//            [MBProgressHUD hideHUDForView:weakself.view];
//            NSDictionary *dic = (NSDictionary *)json;
//            NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//            NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//            NSLog(@"---------%@",dic);
//            if ([result isEqualToString:@"0"]){
//                [weakself hideHud];
//                [MBProgressHUD showSuccess:message];
//            }else{
//                [weakself hideHud];
//                [MBProgressHUD showError:message];
//            }
//        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//             [MBProgressHUD hideHUDForView:self.view];
//        }];

    }else{
        [MBProgressHUD showError:@"请输入手机号"];
    }
}
//倒计时
-(void)timeOver{

    [self.getCodeBtn setTitle: [NSString stringWithFormat:@"剩余%.2d秒",self.num] forState:UIControlStateNormal];
    self.num -= 1;
    if (self.num == 0) {
//         self.getCodeBtn.width = 100;
        [self.getCodeBtn setTitle: @"获取验证码" forState:UIControlStateNormal];
        [self.getCodeBtn setEnabled:YES];
        [self.getCodeBtn setBackgroundColor:[UIColor redColor]];
        [self.timer invalidate];
    }
}
-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
   
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
    if ([MyTool JudgeIsEmpty:string]) {
        return  YES;
    }
    char commitChar = [string characterAtIndex:0];
    if((commitChar>64)&&(commitChar<91)){
        NSString * uppercaseString = string.lowercaseString;
        NSString * str1 = [textField.text substringToIndex:range.location];
        NSString * str2 = [textField.text substringFromIndex:range.location];
        textField.text = [NSString stringWithFormat:@"%@%@%@",str1,uppercaseString,str2];
        return NO;
        
    }
    NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:ALPHANUM] invertedSet];
    NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
    if (![string isEqualToString:filtered]) {
        [MBProgressHUD showError:@"用户名含有非法字符,请输入字母或者数字"];
    }
    return [string isEqualToString:filtered];
}
-(BOOL)textFieldShouldBeginEditing:(UITextField *)textField{
    if (textField == self.recommendTF) {
//        if (self.isDis == NO) {
//            [self ctreateAlert];
//        }
        
    }
    return YES;
}
-(void)ctreateAlert{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"重要提示" message:@"推荐人手机号是一必须要有，请检查好，保证无误" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        self.isDis = YES;
        [self.presentingViewController.presentingViewController dismissViewControllerAnimated:YES completion:nil];
        [self.recommendTF becomeFirstResponder];
        
    }]];
    
    [self presentViewController:alert animated:YES completion:nil];
}

@end
