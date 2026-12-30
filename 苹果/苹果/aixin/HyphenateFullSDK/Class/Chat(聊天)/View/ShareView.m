//
//  ShareView.m
//  danche
//
//  Created by luoping on 2017/1/18.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ShareView.h"
#import "UIView+Util.h"
#import <Masonry/Masonry.h>

@implementation ShareView
-(void)createShareViewWithSEL:(SEL)sel WithVC:(UIViewController *)vc{
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = @"分享到";
    label1.textColor = [UIColor colorWithRed:251/255.0 green:148/255.0 blue:47/255.0 alpha:1.0];
    [self addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(10);
        make.left.equalTo(self).offset(10);
        make.width.mas_offset(100);
        make.height.mas_offset(20);
    }];
    NSArray *arr1 = @[@"微信朋友圈",@"QQ空间",@"微信好友",@"QQ好友"];
    NSArray *arr2 = @[@"icon-15",@"icon-16",@"icon-17",@"icon-18"];
    for (int i=0; i<4; i++) {
        UIButton *btn = [[UIButton alloc]init];
        btn.tag = 100+i;
        [btn addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
        UIImageView *img = [[UIImageView alloc]init];
        img.image = [UIImage imageNamed:arr2[i]];
        img.userInteractionEnabled = NO;
        [btn addSubview:img];
        UILabel *lb = [[UILabel alloc]init];
        lb.text = arr1[i];
        lb.textAlignment = NSTextAlignmentCenter;
        lb.textColor = [UIColor blackColor];
        lb.font = [UIFont systemFontOfSize:12];
        [btn addSubview:lb];
        [self addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self).offset((self.width/4)*i);
            make.height.mas_equalTo(self.height*0.4);
            make.width.mas_equalTo(self.width/5);
            make.top.equalTo(label1.mas_bottom).offset(10);
        }];
        [img mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(btn).offset(self.height*0.02);
            make.left.equalTo(btn).offset(self.height*0.06);
            make.right.equalTo(btn).offset(-self.height*0.06);
            make.height.equalTo(img.mas_width);
            make.bottom.equalTo(lb.mas_top).offset(-self.height*0.02);
            
        }];
        [lb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.equalTo(btn);
            make.height.mas_equalTo(20);
        }];
    }
    UIImageView *line1 = [[UIImageView alloc]init];
    line1.backgroundColor = [UIColor colorWithRed:240/255.0 green:240/255.0 blue:240/255.0 alpha:1.0];
    [self addSubview:line1];
    [line1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self);
        make.height.mas_equalTo(1);
        make.top.mas_equalTo(self.height*0.4+40);
    }];
    UIButton *btn1 = [[UIButton alloc]init];
    btn1.backgroundColor = DefaoutBtnColor;
    btn1.clipsToBounds = YES;
    btn1.layer.cornerRadius = 20;
    [btn1 setTitle:@"取消" forState:UIControlStateNormal];
    [btn1 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn1.tag = 105;
    [btn1 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(line1.mas_bottom).offset(20);
        make.right.equalTo(self.mas_right).offset(-35);
        make.left.equalTo(self.mas_left).offset(35);
        make.height.mas_equalTo(40);
    }];
    

}
@end
