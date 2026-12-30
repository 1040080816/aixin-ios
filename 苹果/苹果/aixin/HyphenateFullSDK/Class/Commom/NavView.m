//
//  NavView.m
//  danche
//
//  Created by luoping on 2017/1/3.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "NavView.h"
#import "UIView+Util.h"
@implementation NavView
//创建首页的导航条
-(UIView *)createUIWtinTileName:(NSString *)titleName WithLeftImageName:(NSString *)LimgNames WithRightImageName:(NSString *)RimgNames leftSelector:(SEL)leftSor rigthtSelector:(SEL)rightSor WithViewCtr:(UIViewController *)vc{
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0,self.bounds.size.width, 64)];
    bgView.backgroundColor = [UIColor colorWithRed:37/255.0 green:37/255.0 blue:37/255.0 alpha:1.0];
    UIButton *btn1 = [[UIButton alloc]initWithFrame:CGRectMake(10, 30, 25, 30)];
    [btn1 setBackgroundImage:[UIImage imageNamed:LimgNames] forState:UIControlStateNormal];
    UIButton *b1 = [[UIButton alloc]initWithFrame:CGRectMake(0, 20, 70, 40)];
    btn1.userInteractionEnabled = NO;
    [b1 addTarget:vc action:leftSor forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:b1];
    [bgView addSubview:btn1];
    UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0, 25, 150, 30)];
   
    label1.text = titleName;
    label1.center = bgView.center;
    label1.y = 27;
    label1.textAlignment = NSTextAlignmentCenter;
    label1.font = [UIFont systemFontOfSize:20];
    label1.textColor = [UIColor colorWithRed:244/255.0 green:42/255.0 blue:89/255.0 alpha:1.0];
    [bgView addSubview:label1];
    UIButton *btn2 = [[UIButton alloc]initWithFrame:CGRectMake(self.bounds.size.width-30, 30, 25, 30)];
    [btn2 setBackgroundImage:[UIImage imageNamed:RimgNames] forState:UIControlStateNormal];
    btn2.userInteractionEnabled = NO;
    UIButton *b2 = [[UIButton alloc]initWithFrame:CGRectMake(self.bounds.size.width-70, 20, 70, 40)];
    [b2 addTarget:vc action:rightSor forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:b2];
    [bgView addSubview:btn2];
    [self addSubview:bgView];
    return bgView;
}
//创建带有箭头返回的导航条，有返回的字，右边是字
-(void)createNavWithBackWithlefTitle:(NSString *)leftTitle WithMianTitle:(NSString *)mainTitle WithRightTitle:(NSString *)rightTitle WithLeftSEL:(SEL)leftSor WithRightSEL:(SEL)rightSor WithViewCtr:(UIViewController *)vc WithColor:(UIColor *)color{
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0,self.bounds.size.width, 64)];
    bgView.backgroundColor = color;
    if (leftTitle != nil) {
        UIImageView *leftImg = [[UIImageView alloc]initWithFrame:CGRectMake(10, 27, 21, 25)];
        leftImg.image = [UIImage imageNamed:@"icon"];
        leftImg.userInteractionEnabled = NO;
        [bgView addSubview:leftImg];
        UIButton *leftBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 20, 70, 40)];
        [leftBtn addTarget:vc action:leftSor forControlEvents:UIControlEventTouchUpInside];
        [bgView addSubview:leftBtn];
    }
    if (leftTitle != nil){
        UILabel *leftlabel = [[UILabel alloc]initWithFrame:CGRectMake(32, 29,40, 20)];
        leftlabel.text = @"返回";
        leftlabel.textColor = [UIColor whiteColor];
        [bgView addSubview:leftlabel];
    }
    if (rightTitle != nil){
    UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(self.width-110, 35, 100, 20)];
    label.text = rightTitle;
        label.textAlignment = NSTextAlignmentRight;
    label.font = [UIFont systemFontOfSize:16];
    label.textColor = [UIColor whiteColor];
    [bgView addSubview:label];
    
    UIButton *rightBtn = [[UIButton alloc]initWithFrame:CGRectMake(self.width-100, 35, 85, 30)];
    [rightBtn addTarget:vc action:rightSor forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:rightBtn];
    }
    UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0, 25, 200, 30)];
    label1.text = mainTitle;
    label1.center = bgView.center;
    label1.y = 25;
    label1.textAlignment = NSTextAlignmentCenter;
    label1.font = [UIFont systemFontOfSize:18];
    label1.textColor = [UIColor whiteColor];
    [bgView addSubview:label1];
    [self addSubview:bgView];
    
}
// 创建不带背景颜色,且右边是图标
-(void)createNavNoColorWithlefTitle: (NSString *)leftTitle WithMianTitle:(NSString *)mainTitle WithRightImageName:(NSString *)rightName WithLeftSEL:(SEL)leftSor WithRightSEL:(SEL)rightSor WithViewCtr:(UIViewController *)vc{
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0,self.bounds.size.width, 64)];
    bgView.backgroundColor = [UIColor clearColor];
    UIImageView *leftImg = [[UIImageView alloc]initWithFrame:CGRectMake(10, 30, 21, 27)];
    leftImg.image = [UIImage imageNamed:@"1题-1"];
    [bgView addSubview:leftImg];
    if (leftTitle != nil){
        UILabel *leftlabel = [[UILabel alloc]initWithFrame:CGRectMake(28, 30,40, 20)];
        leftlabel.text = @"返回";
        leftlabel.textColor = [UIColor whiteColor];
        [bgView addSubview:leftlabel];
    }
    
    UIButton *leftBtn = [[UIButton alloc]initWithFrame:CGRectMake(10, 20, 70, 40)];
    [leftBtn addTarget:vc action:leftSor forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:leftBtn];
    
    UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0, 25, 200, 30)];
    label1.text = mainTitle;
    label1.center = bgView.center;
    label1.y = 25;
    label1.textAlignment = NSTextAlignmentCenter;
    label1.font = [UIFont systemFontOfSize:18];
    label1.textColor = [UIColor whiteColor];
    [bgView addSubview:label1];
    [self addSubview:bgView];
    
    UIButton *rightBtn = [[UIButton alloc]initWithFrame:CGRectMake(self.width-70, 20, 70, 40)];;
    UIImageView *rightView = [[UIImageView alloc]initWithFrame:CGRectMake(self.width-30, 30, 24, 26)];
    rightView.image = [UIImage imageNamed:rightName];
    [bgView addSubview:rightView];
    [rightBtn addTarget:vc action:rightSor forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:rightBtn];
}
//箭头，主题
-(void)createNavWithBackWithlefTitle:(NSString *)leftTitle WithLeftImage:(NSString *)leftname WithMianTitle:(NSString *)mainTitle WithRightTitle:(NSString *)rightTitle WithLeftSEL:(SEL)leftSor WithRightSEL:(SEL)rightSor WithViewCtr:(UIViewController *)vc WithColor:(UIColor *)color{
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0,self.bounds.size.width, 64)];
    bgView.backgroundColor = color;
    if (leftname != nil) {
        UIImageView *leftImg = [[UIImageView alloc]initWithFrame:CGRectMake(10, 32, 10, 15)];
        leftImg.image = [UIImage imageNamed:@"iconq"];
        leftImg.userInteractionEnabled = NO;
        [bgView addSubview:leftImg];
        UIButton *leftBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 20, 70, 40)];
        [leftBtn addTarget:vc action:leftSor forControlEvents:UIControlEventTouchUpInside];
        [bgView addSubview:leftBtn];
    }
    if (leftTitle != nil){
        UILabel *leftlabel = [[UILabel alloc]initWithFrame:CGRectMake(32, 29,40, 20)];
        leftlabel.text = @"返回";
        leftlabel.textColor = [UIColor whiteColor];
        [bgView addSubview:leftlabel];
    }
    if (rightTitle != nil){
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(self.width-110, 35, 100, 20)];
        label.text = rightTitle;
        label.textAlignment = NSTextAlignmentRight;
        label.font = [UIFont systemFontOfSize:16];
        label.textColor = [UIColor whiteColor];
        [bgView addSubview:label];
        
        UIButton *rightBtn = [[UIButton alloc]initWithFrame:CGRectMake(self.width-100, 35, 85, 30)];
        [rightBtn addTarget:vc action:rightSor forControlEvents:UIControlEventTouchUpInside];
        [bgView addSubview:rightBtn];
    }
    UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0, 25, 200, 30)];
    label1.text = mainTitle;
    label1.center = bgView.center;
    label1.y = 25;
    label1.textAlignment = NSTextAlignmentCenter;
    label1.font = [UIFont systemFontOfSize:18];
    label1.textColor = [UIColor whiteColor];
    [bgView addSubview:label1];
    [self addSubview:bgView];
    
}

@end
