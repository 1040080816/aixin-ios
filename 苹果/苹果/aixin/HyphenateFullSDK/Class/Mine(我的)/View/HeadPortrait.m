//
//  HeadPortrait.m
//  danche
//
//  Created by luoping on 2017/1/9.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "HeadPortrait.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>
@implementation HeadPortrait
-(void)createHeadPortraitWithfirstSEL:(SEL)firstSEL WithVC:(UIViewController *)vc{
    UIButton *btn1 = [[UIButton alloc]init];
    self.backgroundColor = [UIColor whiteColor];
    [btn1 setTitle:@"从手机相册中选取" forState:UIControlStateNormal];
    [btn1 addTarget:vc action:firstSEL forControlEvents:UIControlEventTouchUpInside];
    btn1.backgroundColor = [UIColor colorWithRed:238/255.0 green:83/255.0 blue:86/255.0 alpha:1.0];
    btn1.tag = 100;
    btn1.clipsToBounds = YES;
    btn1.layer.cornerRadius = 5;
    [self addSubview:btn1];
    float wd = self.height-80;
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(20);
        make.left.equalTo(self).offset(20);
        make.right.equalTo(self).offset(-20);
        make.height.mas_equalTo(wd/3);
    }];
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 setTitle:@"拍照" forState:UIControlStateNormal];
    [btn2 addTarget:vc action:firstSEL forControlEvents:UIControlEventTouchUpInside];
    btn2.backgroundColor = [UIColor colorWithRed:238/255.0 green:83/255.0 blue:86/255.0 alpha:1.0];
    btn2.tag = 101;
    btn2.clipsToBounds = YES;
    btn2.layer.cornerRadius = 5;
    [self addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(btn1.mas_bottom).offset(20);
        make.left.equalTo(self).offset(20);
        make.right.equalTo(self).offset(-20);
        make.height.mas_equalTo(wd/3);
    }];
    UIButton *btn3 = [[UIButton alloc]init];
    [btn3 setTitle:@"取消" forState:UIControlStateNormal];
    [btn3 addTarget:vc action:firstSEL forControlEvents:UIControlEventTouchUpInside];
    [btn3 setTitleColor:[UIColor colorWithRed:246/255.0 green:64/255.0 blue:93/255.0 alpha:1.0] forState:UIControlStateNormal];
    btn3.layer.borderWidth = 1;
    btn3.layer.borderColor = [UIColor colorWithRed:238/255.0 green:83/255.0 blue:86/255.0 alpha:1.0].CGColor;
    btn3.tag = 102;
    btn3.clipsToBounds = YES;
    btn3.layer.cornerRadius = 5;
    [self addSubview:btn3];
    [btn3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(btn2.mas_bottom).offset(20);
        make.left.equalTo(self).offset(20);
        make.right.equalTo(self).offset(-20);
        make.height.mas_equalTo(wd/3);
    }];
}
@end
