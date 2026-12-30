//
//  GoldEnough.m
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "GoldEnough.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>
@implementation GoldEnough
-(void)createWithSEL:(SEL)sel WithVC:(UIViewController *)vc{
    UIView *view1 = [[UIView alloc]init];
    self.backgroundColor = [UIColor clearColor];
    view1.backgroundColor = [UIColor whiteColor];
    [self addSubview:view1];
    view1.layer.cornerRadius = 5;
    view1.layer.masksToBounds = YES;
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(70);
        make.left.right.bottom.equalTo(self);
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
    UIImageView *img1 = [[UIImageView alloc]init];
    img1.image = [UIImage imageNamed:@"温馨提示@2x"];
    [view1 addSubview:img1];
    [img1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(view1.mas_centerX);
        make.top.equalTo(view1).offset(20);
        make.width.mas_equalTo(180);
        make.height.mas_equalTo(45);
    }];
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = @"你的余额不足";
    label1.font = [UIFont systemFontOfSize:14];
    label1.textAlignment = NSTextAlignmentCenter;
    [view1 addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(img1.mas_bottom).offset(30);
        make.left.right.equalTo(view1);
        make.height.mas_equalTo(20);
    }];
    UILabel *label2 = [[UILabel alloc]init];
    label2.text = @"请充值余额再来购买";
    label2.font = [UIFont systemFontOfSize:14];
    label2.textAlignment = NSTextAlignmentCenter;
    [view1 addSubview:label2];
    [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(5);
        make.left.right.equalTo(view1);
        make.height.mas_equalTo(20);
    }];
    UIButton *btn1 = [[UIButton alloc]init];
    btn1.backgroundColor = [UIColor colorWithRed:250/255.0 green:193/255.0 blue:46/255.0 alpha:1.0];
    [btn1 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    btn1.layer.cornerRadius = 10;
    btn1.tag = 100;
    [btn1 setTitle:@"我知道了" forState:UIControlStateNormal];
    [btn1 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn1.layer.masksToBounds = YES;
    [view1 addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(view1.mas_left).offset(70);
        make.bottom.equalTo(view1.mas_bottom).offset(-20);
        make.right.equalTo(view1.mas_right).offset(-70);
        make.height.mas_equalTo(35);
       
    }];
}
@end
