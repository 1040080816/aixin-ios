//
//  CreateRoomView.m
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "CreateRoomView.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>
@implementation CreateRoomView
-(void)notAction:(NSNotification *)not{
    self.tf6.text = not.userInfo[@"value"];
}
-(void)createWithSEL:(SEL)sel WithVC:(UIViewController *)vc{
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notAction:) name:@"cardNum" object:nil];
    CGFloat height1 = SHeight*0.51;
    self.backgroundColor = [UIColor clearColor];
    UIView *view1 = [[UIView alloc]init];
    view1.layer.cornerRadius = 5;
    view1.layer.masksToBounds = YES;
    view1.backgroundColor = [UIColor whiteColor];
    [self addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(10);
        make.right.equalTo(self).offset(-10);
        make.left.bottom.equalTo(self);
    }];
    UIButton *btn3 = [[UIButton alloc]init];
    [btn3 setBackgroundImage:[UIImage imageNamed:@"icon-28"] forState:UIControlStateNormal];
    [btn3 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btn3];
    btn3.tag = 100;
    [btn3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.right.equalTo(self);
        make.width.height.mas_equalTo(30);
    }];

    UITextField *tf1 = [[UITextField alloc]init];
    tf1.placeholder = @"请输入房间名称";
    tf1.delegate = vc;
    tf1.borderStyle = UITextBorderStyleRoundedRect;
    self.tf1 = tf1;
    [view1 addSubview:tf1];
    [tf1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1).offset(height1*0.08);
        make.left.equalTo(view1).offset(25);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.08);
    }];
    UITextField *tf2 = [[UITextField alloc]init];
    tf2.placeholder = @"设置红包个数";
    tf2.keyboardType = UIKeyboardTypeNumberPad;
    tf2.delegate = vc;
    tf2.borderStyle = UITextBorderStyleRoundedRect;
    self.tf2 = tf2;
    [view1 addSubview:tf2];
    [tf2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf1.mas_bottom).offset(height1*0.014);
        make.left.equalTo(view1).offset(25);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.08);
    }];
    UITextField *tf3 = [[UITextField alloc]init];
    tf3.placeholder = @"请输入红包金额";
     tf3.keyboardType = UIKeyboardTypeDecimalPad;
    tf3.borderStyle = UITextBorderStyleRoundedRect;
    self.tf3 = tf3;
    tf3.delegate = vc;
    [view1 addSubview:tf3];
    [tf3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf2.mas_bottom).offset(height1*0.014);
        make.left.equalTo(view1).offset(25);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.08);
    }];
    UITextField *tf4 = [[UITextField alloc]init];
    tf4.placeholder = @"设置第几名受到惩罚";
    tf4.borderStyle = UITextBorderStyleRoundedRect;
    tf4.keyboardType = UIKeyboardTypeNumberPad;
    self.tf4 = tf4;
    tf4.delegate = vc;
    [view1 addSubview:tf4];
    [tf4 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf3.mas_bottom).offset(height1*0.014);
        make.left.equalTo(view1).offset(25);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.08);
    }];
    UITextField *tf5 = [[UITextField alloc]init];
    tf5.placeholder = @"费率%";
    tf5.keyboardType = UIKeyboardTypeDecimalPad;
    self.tf5 = tf5;
    tf5.delegate = vc;
    tf5.borderStyle = UITextBorderStyleRoundedRect;
    [view1 addSubview:tf5];
    [tf5 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf4.mas_bottom).offset(height1*0.014);
        make.left.equalTo(view1).offset(25);
      make.right.equalTo(view1).offset(-55);
        make.height.mas_equalTo(height1*0.08);
    }];
    UILabel *label11 = [[UILabel alloc]init];
    label11.text = @"%";
    label11.textAlignment = NSTextAlignmentCenter;
    label11.textColor = [UIColor grayColor];
    [view1 addSubview:label11];
    [label11 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf4.mas_bottom).offset(height1*0.014);
        make.left.equalTo(tf5.mas_right);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.08);
    }];

    UITextField *tf6 = [[UITextField alloc]init];
    tf6.placeholder = @"房卡序列号";
    tf6.borderStyle = UITextBorderStyleRoundedRect;
    self.tf6  = tf6;
    tf6.delegate = vc;
    [view1 addSubview:tf6];
    [tf6 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf5.mas_bottom).offset(height1*0.014);
        make.left.equalTo(view1).offset(25);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.08);
    }];
    UITextField *tf7 = [[UITextField alloc]init];
    tf7.placeholder = @"房间密码";
    self.tf7 = tf7;
    tf7.delegate = vc;
    tf7.borderStyle = UITextBorderStyleRoundedRect;
    [view1 addSubview:tf7];
    [tf7 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf6.mas_bottom).offset(height1*0.014);
        make.left.equalTo(view1).offset(25);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.08);
    }];
    UIButton *btn1 = [[UIButton alloc]init];
    btn1.backgroundColor = [UIColor colorWithRed:244/255.0 green:61/255.0 blue:65/255.0 alpha:1.0];
    [btn1 setTitle:@"创建房间" forState:UIControlStateNormal];
    [btn1 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn1.tag =101;
    btn1.layer.cornerRadius = 5;
    btn1.layer.masksToBounds = YES;
    [btn1 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf7.mas_bottom).offset(20);
        make.left.equalTo(view1).offset(25);
        make.right.equalTo(view1).offset(-25);
        make.height.mas_equalTo(height1*0.11);
    }];
    
}
-(void)BtnClick{
    if ([self.type isEqualToString:@"1"]) {
        NSLog(@"主视图创建");
        [[NSNotificationCenter defaultCenter]postNotificationName:@"createRoom1" object:nil userInfo:@{@"tf1":self.tf1.text,@"tf2":self.tf2.text,@"tf3":self.tf3.text,@"tf4":self.tf4.text,@"tf5":self.tf5.text,@"tf6":self.tf6.text,@"tf7":self.tf7.text}];
    }

    if ([self.type isEqualToString:@"2"]) {
        NSLog(@"购买房卡图创建");
            [[NSNotificationCenter defaultCenter]postNotificationName:@"createRoom2" object:nil userInfo:@{@"tf1":self.tf1.text,@"tf2":self.tf2.text,@"tf3":self.tf3.text,@"tf4":self.tf4.text,@"tf5":self.tf5.text,@"tf6":self.tf6.text,@"tf7":self.tf7.text}];
    }
    if ([self.type isEqualToString:@"3"]) {
        NSLog(@"我的房卡");
        [[NSNotificationCenter defaultCenter]postNotificationName:@"createRoom3" object:nil userInfo:@{@"tf1":self.tf1.text,@"tf2":self.tf2.text,@"tf3":self.tf3.text,@"tf4":self.tf4.text,@"tf5":self.tf5.text,@"tf6":self.tf6.text,@"tf7":self.tf7.text}];
    }

    
    
    }
@end
