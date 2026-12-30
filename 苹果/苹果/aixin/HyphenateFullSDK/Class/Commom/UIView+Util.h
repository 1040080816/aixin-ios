//
//  UIView+Util.h
//  baisibudejie
//
//  Created by HJY on 2016/11/21.
//  Copyright © 2016年 HJY. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface UIView (Util)

#pragma mark - XIB 设置圆角
@property(nonatomic,assign) IBInspectable CGFloat cornerRadius;

#pragma mark - XIB 设置边框颜色和宽度
@property(nonatomic,assign) IBInspectable UIColor * borderColor;
@property(nonatomic,assign) IBInspectable CGFloat borderWidth;

@property (nonatomic, assign)CGFloat x;
@property (nonatomic, assign)CGFloat y;
@property (nonatomic, assign)CGFloat width;
@property (nonatomic, assign)CGFloat height;
@property (nonatomic, assign)CGPoint origin;
@property (nonatomic, assign)CGSize size;
-(void)setRadio;
@end
