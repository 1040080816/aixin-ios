//
//  goldNOEnough.m
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "goldNOEnough.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>
@implementation goldNOEnough
-(void)notAction:(NSNotification *)not{
    NSString *cardNum = not.userInfo[@"value"];
    self.label2.text = [NSString stringWithFormat:@"房卡序列号：%@",cardNum];
}
-(void)createWithSEL:(SEL)sel WithVC:(UIViewController *)vc{
    CGFloat height1 = SHeight*0.43;
    CGFloat width1 = SHeight*0.43*0.85;
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notAction:) name:@"roomCard" object:nil];
    self.backgroundColor = [UIColor clearColor];
    UIView *view1 = [[UIView alloc]init];
    view1.layer.cornerRadius = 5;
    view1.layer.masksToBounds = YES;
    view1.backgroundColor = [UIColor whiteColor];
    [self addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(15);
        make.left.bottom.equalTo(self);
        make.right.equalTo(self).offset(-15);
    }];
    UIImageView *img = [[UIImageView alloc]init];
    img.image = [UIImage imageNamed:@"彩带@2x"];
    [self addSubview:img];
    [img mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1).offset(height1*0.12);
        make.left.equalTo(view1).offset(15);
        make.right.equalTo(view1).offset(-15);
        make.height.mas_equalTo(height1*0.448);
        
    }];
    UILabel *label1 = [[UILabel alloc]init];
    label1.text= @"购买成功";
    
    label1.textColor = [UIColor whiteColor];
    label1.textAlignment = NSTextAlignmentCenter;
    if ([UIScreen mainScreen].bounds.size.height>= 667.000000) {
         label1.font = [UIFont boldSystemFontOfSize:32];
    }else{
         label1.font = [UIFont boldSystemFontOfSize:30];
    }
   
    [img addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(img.mas_top).offset(height1*0.155);
        make.centerX.equalTo(img.mas_centerX);
        make.height.mas_equalTo(height1*0.137);
        make.width.mas_equalTo(width1*0.588);
    }];
    label1.transform = CGAffineTransformMakeRotation(-M_PI*0.02);
    UILabel *label2 = [[UILabel alloc]init];
    label2.text= @"房卡序列号：025875";
    self.label2 = label2;
    label2.textColor = [UIColor whiteColor];
    label2.textAlignment = NSTextAlignmentCenter;
    label2.font = [UIFont systemFontOfSize:12];
    [img addSubview:label2];
    [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(10);
        make.centerX.equalTo(img.mas_centerX);
        make.height.mas_equalTo(20);
        make.width.mas_equalTo(200);
    }];
    label2.transform = CGAffineTransformMakeRotation(-M_PI*0.02);
    UIButton *btn1 = [[UIButton alloc]init];
    [btn1 setTitle:@"复制" forState:UIControlStateNormal];
    btn1.titleLabel.font = [MyTool FONT:17];
    [btn1 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [btn1 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    btn1.backgroundColor = [UIColor colorWithRed:235/255.0 green:116/255.0 blue:118/255.0 alpha:1.0];
    btn1.tag = 100;
    btn1.layer.cornerRadius = 5;
    btn1.layer.masksToBounds = YES;
    [self addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(view1).offset(-30);
        make.left.equalTo(view1).offset(width1*0.08);
        make.height.mas_equalTo(35);
        make.width.mas_equalTo(width1*0.33);
        
    }];
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 setTitle:@"创建房间" forState:UIControlStateNormal];
    btn2.titleLabel.font = [MyTool FONT:17];
    [btn2 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [btn2 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    btn2.backgroundColor = [UIColor colorWithRed:235/255.0 green:116/255.0 blue:118/255.0 alpha:1.0];
    btn2.tag = 101;
    btn2.layer.cornerRadius = 5;
    btn2.layer.masksToBounds = YES;
    [self addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(view1).offset(-30);
        make.right.equalTo(view1).offset(-width1*0.08);
        make.height.mas_equalTo(35);
       make.width.mas_equalTo(width1*0.33);
        
    }];
    UIButton *btn3 = [[UIButton alloc]init];
    [btn3 setBackgroundImage:[UIImage imageNamed:@"icon-28"] forState:UIControlStateNormal];
    btn3.tag = 102;
    [btn3 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btn3];
    [btn3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.right.equalTo(self);
        make.width.height.mas_equalTo(30);
    }];
}

@end
