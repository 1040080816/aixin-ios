//
//  NavView.h
//  danche
//
//  Created by luoping on 2017/1/3.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface NavView : UIView
//创建首页导航条视图
-(UIView *)createUIWtinTileName:(NSString *)titleName WithLeftImageName:(NSString *)LimgNames WithRightImageName:(NSString *)RimgNames leftSelector:(SEL)leftSor rigthtSelector:(SEL)rightSor WithViewCtr:(UIViewController *)vc;

//创建带有箭头返回的导航条
-(void)createNavWithBackWithlefTitle:(NSString *)leftTitle WithMianTitle:(NSString *)mainTitle WithRightTitle:(NSString *)rightTitle WithLeftSEL:(SEL)leftSor WithRightSEL:(SEL)rightSor WithViewCtr:(UIViewController *)vc WithColor:(UIColor *)color;
//创建不带颜色的返回
-(void)createNavNoColorWithlefTitle: (NSString *)leftTitle WithMianTitle:(NSString *)mainTitle WithRightImageName:(NSString *)rightName WithLeftSEL:(SEL)leftSor WithRightSEL:(SEL)rightSor WithViewCtr:(UIViewController *)vc;
-(void)createNavWithBackWithlefTitle:(NSString *)leftTitle WithLeftImage:(NSString *)leftname WithMianTitle:(NSString *)mainTitle WithRightTitle:(NSString *)rightTitle WithLeftSEL:(SEL)leftSor WithRightSEL:(SEL)rightSor WithViewCtr:(UIViewController *)vc WithColor:(UIColor *)color;
@end
