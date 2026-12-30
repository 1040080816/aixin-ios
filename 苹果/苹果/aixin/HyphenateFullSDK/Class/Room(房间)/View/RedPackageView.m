//
//  RedPackageView.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RedPackageView.h"
#import <Masonry/Masonry.h>
@implementation RedPackageView
-(void)createRedPackageWithSEL:(SEL)sel WithVC:(UIViewController *)vc WithTitle:(NSString *)title;{
    UIImageView *img1 = [[UIImageView alloc]initWithFrame:CGRectMake(0, 15, self.width-15, self.height-15)];
    img1.image = [UIImage imageNamed:@"组-1@2x"];
    [self addSubview:img1];
    UIButton *btn1  =[[UIButton alloc]init];
    btn1.tag = 100;
    [btn1 setImage:[UIImage imageNamed:@"组-2"] forState:UIControlStateNormal];
    [btn1 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.right.equalTo(self);
        make.width.height.mas_equalTo(35);
    }];
    UILabel *label = [[UILabel alloc]init];
    label.text = title;
    label.textAlignment  = NSTextAlignmentCenter;
    label.textColor = [UIColor colorWithRed:244/255.0 green:196/255.0 blue:54/255.0 alpha:1.0];
    [img1 addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(img1).offset(60);
        make.right.left.equalTo(img1);
        make.height.mas_equalTo(20);
    }];
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 addTarget:vc action:sel forControlEvents:UIControlEventTouchUpInside];
    [img1 addSubview:btn2];
    btn2.tag = 101;
    img1.userInteractionEnabled = YES;
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label.mas_bottom);
        make.bottom.right.left.equalTo(img1);
        
    }];
    
}
@end
