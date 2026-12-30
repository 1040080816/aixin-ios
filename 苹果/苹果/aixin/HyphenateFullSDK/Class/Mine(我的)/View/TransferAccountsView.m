//
//  TransferAccountsView.m
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "TransferAccountsView.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>
@implementation TransferAccountsView
-(void)createWithSEL:(SEL)sel WithVC:(UIViewController *)vc{
     self.backgroundColor = [UIColor clearColor];
    UIView *view1 = [[UIView alloc]init];
    view1.layer.cornerRadius = 10;
    view1.layer.masksToBounds = YES;
    view1.backgroundColor = [UIColor whiteColor];
    [self addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(75);
        make.left.right.equalTo(self);
        make.height.mas_equalTo(225);
    }];
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = @"请输入您要转账的ID";
    label1.textAlignment = NSTextAlignmentCenter;
    [view1 addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1).offset(30);
        make.left.right.equalTo(view1);
        make.height.mas_equalTo(20);
    }];
    UITextField *tf1 = [[UITextField alloc]init];
    tf1.backgroundColor = [UIColor colorWithRed:243/255.0 green:243/255.0 blue:243/255.0 alpha:1.0];
    tf1.layer.cornerRadius = 10;
    tf1.layer.masksToBounds = YES;
    [view1 addSubview:tf1];
    [tf1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(30);
        make.left.equalTo(view1).offset(30);
        make.right.equalTo(view1).offset(-30);
        make.height.mas_equalTo(45);
    }];
    UIButton *btn1 = [[UIButton alloc]init];
    btn1.backgroundColor = [UIColor colorWithRed:250/255.0 green:193/255.0 blue:46.0/255 alpha:1.0];
    [btn1 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [btn1 setTitle:@"转账" forState:UIControlStateNormal];
    [btn1 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [view1 addSubview:btn1];
    btn1.layer.cornerRadius = 10;
    btn1.layer.masksToBounds = YES;
    btn1.tag = 100;
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(view1);
        make.bottom.equalTo(view1).offset(-20);
        make.height.mas_equalTo(35);
        make.width.mas_equalTo(140);
    }];
    UIButton *btn2 = [[UIButton alloc]init];
    btn2.tag = 101;
    [btn2 setBackgroundImage:[UIImage imageNamed:@"icon-9@2x"] forState:UIControlStateNormal];
    [btn2 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.top.equalTo(self);
        make.height.width.mas_equalTo(37);
    }];
    UIImageView *img = [[UIImageView alloc]init];
    img.backgroundColor = [UIColor whiteColor];
    [self addSubview:img];
    [img mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(btn2.mas_bottom);
        make.centerX.equalTo(btn2.mas_centerX);
        make.width.mas_equalTo(1);
        make.bottom.equalTo(view1.mas_top);
    }];
}
@end
