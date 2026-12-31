//
//  MoblieNumController.m
//  danche
//
//  Created by luoping on 2017/1/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "MoblieNumController.h"
#import "NavView.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>
#import "MyTool.h"
#import "MBProgressHUD+Add.h"
#import "MyAPI.h"
#import "InfoSetViewController.h"
@interface MoblieNumController ()
//定时器
@property (strong,nonatomic)NSTimer *timer;
// 时间
@property(assign ,nonatomic)int num;
@property (nonatomic,strong)UIButton *getCodeBtn;
@end

@implementation MoblieNumController
-(UITextField *)phoneNumTF{
    if (nil == _phoneNumTF) {
        _phoneNumTF = [[UITextField alloc]init];
        _phoneNumTF.keyboardType = UIKeyboardTypeNumberPad;
    }
    return  _phoneNumTF;
}
-(UITextField *)verificationTF{
    if (nil == _verificationTF) {
        _verificationTF = [[UITextField alloc]init];
        _verificationTF.keyboardType = UIKeyboardTypeNumberPad;
    }
    return _verificationTF;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"更换爱信号";
    
    [self configUI];
}

-(void)configUI{
    // 像界面添加手势，点击界面结束编辑
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(fingerTapped:)];
    [self.view addGestureRecognizer:singleTap];
    
    self.view.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];
    UIColor *color = DefaoutBtnColor;
    UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(20, 20, self.view.width-40, 20)];
    label1.text = @"更换后的信息不变，下次登录可以使用新的爱信号登录";
    label1.font = [UIFont systemFontOfSize:14];
    label1.numberOfLines = 0;
    label1.lineBreakMode = NSLineBreakByWordWrapping;
    label1.textColor = [UIColor grayColor];
    [self.view addSubview:label1];
    
    UIView *view1 = [[UIView alloc]init];
    view1.backgroundColor = [UIColor whiteColor];
    //设置圆角
    view1.layer.cornerRadius = 2.0;
    view1.clipsToBounds = YES;
    self.phoneNumTF.placeholder = @"爱信号";
    [view1 addSubview:self.phoneNumTF];
    [self.view addSubview:view1];
    //验证按钮
    UIButton *btn1 = [[UIButton alloc]init];
    btn1.backgroundColor= RGB(53, 124, 248);
    [btn1 setTitle:@"确定" forState:UIControlStateNormal];
    btn1.layer.cornerRadius = 10;
    [btn1 addTarget:self action:@selector(yzClick) forControlEvents:UIControlEventTouchUpInside];
    btn1.layer.masksToBounds = YES;
    [self.view addSubview:btn1];
    self.getCodeBtn = btn1;
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(20);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(btn1.mas_left).offset(-10);
        make.height.mas_equalTo(40);
    }];
    [self.phoneNumTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(view1);
        make.height.mas_equalTo(40);
    }];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(90);
    }];
    UIView *view2 = [[UIView alloc]init];
    view2.backgroundColor = [UIColor whiteColor];
    view2.layer.cornerRadius = 2.0;
    view1.clipsToBounds = YES;
    self.verificationTF.placeholder = @"验证码";
    [view2 addSubview:self.verificationTF];
    [self.view addSubview:view2];
    [view2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.top.equalTo(view1.mas_bottom).offset(20);
        make.height.mas_equalTo(40);
    }];
    [self.verificationTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(view2);
        make.height.mas_equalTo(40);
    }];
    //确定更换按钮
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 setTitle:@"确定更换" forState:UIControlStateNormal];
    btn2.backgroundColor = color;
    btn2.layer.cornerRadius = 10;
    btn2.layer.masksToBounds = YES;
    [btn2 addTarget:self action:@selector(sureExchange) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.view).offset(-20);
        make.left.equalTo(self.view).offset(20);
        make.top.equalTo(view2.mas_bottom).offset(20);
        make.height.mas_equalTo(45);
        
    }];
}
//验证按钮
-(void)yzClick{
    if (self.phoneNumTF.text.length > 2) {
        [MBProgressHUD showMessag:@"正在发送中" toView:self.view];
        __weak typeof(self) weakself = self;
//        [MyAPI AppGetPhoneCodeWithPhone:self.phoneNumTF.text WithMark:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//            [MBProgressHUD hideHUDForView:weakself.view];
//            
//            NSDictionary *dic = (NSDictionary *)json;
//            NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//            NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//            NSLog(@"---------%@",dic);
//            if ([result isEqualToString:@"0"]){
//                weakself.num = 60;
//                weakself.timer = [NSTimer scheduledTimerWithTimeInterval:1 target:weakself selector:@selector(timeOver) userInfo:nil repeats:YES];
//                [[NSRunLoop currentRunLoop] addTimer:weakself.timer forMode:NSRunLoopCommonModes];
//                weakself.getCodeBtn.backgroundColor = [UIColor  colorWithRed:172/255.0 green:172/255.0 blue:172/255.0 alpha:1.0];
//                [weakself.getCodeBtn setEnabled:NO];
//                [weakself.getCodeBtn setTitle: [NSString stringWithFormat:@"剩余60秒"] forState:UIControlStateNormal];
//            }else{
//                [weakself hideHud];
//                [MBProgressHUD showError:message];
//            }
//        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//            [MBProgressHUD hideHUDForView:weakself.view];
//            [MBProgressHUD showError:@"获取验证码失败，请稍后重试"];
//        }];

    }else{
        [MBProgressHUD showError:@"请输入手机号"];
    }
}
//确定更换
-(void)sureExchange{
   [MBProgressHUD showMessag:@"正在更换" toView:self.view];
    __weak typeof(self) weakself = self;
    [MyAPI AppChangePhone:self.phoneNumTF.text WithCode:self.verificationTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
         [MBProgressHUD hideHUDForView:self.view];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        if ([result isEqualToString:@"0"]){
            [MBProgressHUD hideHUDForView:weakself.view];
            [MyTool SetInfoWith:@"phone" AndValue:weakself.phoneNumTF.text];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"infoSet" object:nil userInfo:@{@"value":weakself.phoneNumTF.text}];
            [weakself showHint:message];
            for (UIViewController *controller in weakself.navigationController.viewControllers) {
                if ([controller isKindOfClass:[InfoSetViewController class]]) {
                    if (weakself.moblieNumControllerBlock_reloadUsermodel) {
                        weakself.moblieNumControllerBlock_reloadUsermodel();
                    }
                    
                    InfoSetViewController *revise =(InfoSetViewController *)controller;
                    [weakself.navigationController popToViewController:revise animated:NO];
                }
            }
        }else{
            [weakself hideHud];
            [MBProgressHUD showError:message];
        }

    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD hideHUDForView:weakself.view];
        [MBProgressHUD showError:@"修改失败，请稍后重试"];
    }];
    
}
//倒计时
-(void)timeOver{
     self.num -= 1;
    [self.getCodeBtn setTitle: [NSString stringWithFormat:@"剩余%.2d秒",self.num] forState:UIControlStateNormal];
   
    if (self.num == 0) {
        [self.getCodeBtn setTitle: @"验证" forState:UIControlStateNormal];
        [self.getCodeBtn setEnabled:YES];
        [self.getCodeBtn setBackgroundColor:[UIColor redColor]];
        [self.timer invalidate];
    }
}
-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
}
-(void)fingerTapped:(UITapGestureRecognizer *)gestureRecognizer{
    [self.view endEditing:YES];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
   
}


@end
