//
//  RPHeadCell.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RPHeadCell.h"

@interface RPHeadCell ()
@property (nonatomic, assign) BOOL cwLayoutReady;
+ (CGFloat)cw_scaleForWidth:(CGFloat)width;
+ (UIFont *)cw_fontOfSize:(CGFloat)size forWidth:(CGFloat)width;
@end

@implementation RPHeadCell

+ (CGFloat)cw_scaleForWidth:(CGFloat)width
{
    if (width <= 0) {
        return 1.0f;
    }
    return MIN(MAX(width / 375.0f, 0.85f), 1.3f);
}

+ (CGFloat)cw_heightForWidth:(CGFloat)width
{
    return ceilf(260.0f * [self cw_scaleForWidth:width]);
}

+ (UIFont *)cw_fontOfSize:(CGFloat)size forWidth:(CGFloat)width
{
    return [UIFont systemFontOfSize:size * [self cw_scaleForWidth:width]];
}

- (void)cw_switchToManualLayout
{
    if (self.cwLayoutReady) {
        return;
    }
    self.cwLayoutReady = YES;
    [self.contentView removeConstraints:self.contentView.constraints];
    for (UIView *subview in self.contentView.subviews) {
        [subview removeConstraints:subview.constraints];
        subview.translatesAutoresizingMaskIntoConstraints = YES;
    }
}

- (void)awakeFromNib {
    [super awakeFromNib];
    [self cw_switchToManualLayout];
    self.iconImg.layer.cornerRadius = 5;
    self.iconImg.layer.masksToBounds = YES;
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    CGFloat width = CGRectGetWidth(self.contentView.bounds);
    if (width <= 0) {
        return;
    }
    CGFloat s = [RPHeadCell cw_scaleForWidth:width];
    UIImageView *background = nil;
    for (UIView *subview in self.contentView.subviews) {
        if ([subview isKindOfClass:[UIImageView class]] && subview != self.iconImg) {
            background = (UIImageView *)subview;
            break;
        }
    }
    background.frame = CGRectMake(0, 0, width, 75.0f * s);
    self.iconImg.frame = CGRectMake((width - 60.0f * s) / 2.0f, 43.0f * s, 60.0f * s, 60.0f * s);
    self.iconImg.layer.cornerRadius = 5.0f * s;
    self.userName.frame = CGRectMake(10.0f * s, 123.0f * s, width - 20.0f * s, 21.0f * s);
    self.userName.font = [RPHeadCell cw_fontOfSize:17.0f forWidth:width];
    self.userName.adjustsFontSizeToFitWidth = YES;
    self.userName.minimumScaleFactor = 0.7f;
    self.money.frame = CGRectMake(10.0f * s, 164.0f * s, width - 20.0f * s, 54.0f * s);
    self.money.font = [RPHeadCell cw_fontOfSize:30.0f forWidth:width];
    self.money.adjustsFontSizeToFitWidth = YES;
    self.money.minimumScaleFactor = 0.6f;
    self.msg.frame = CGRectMake(16.0f * s, 207.0f * s, width - 32.0f * s, 42.0f * s);
    self.msg.font = [RPHeadCell cw_fontOfSize:14.0f forWidth:width];
    self.msg.adjustsFontSizeToFitWidth = YES;
    self.msg.minimumScaleFactor = 0.7f;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
