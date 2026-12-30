//
//  AllCell.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "AllCell.h"

@interface AllCell ()
@property (nonatomic, assign) BOOL cwLayoutReady;
@end

@implementation AllCell

+ (CGFloat)cw_rowHeightForWidth:(CGFloat)width
{
    if (width <= 0) {
        return 35.0f;
    }
    CGFloat s = MIN(MAX(width / 375.0f, 0.85f), 1.3f);
    return MAX(ceilf(35.0f * s), 30.0f);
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
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    CGFloat width = CGRectGetWidth(self.contentView.bounds);
    if (width <= 0) {
        return;
    }
    CGFloat s = MIN(MAX(width / 375.0f, 0.85f), 1.3f);
    self.label1.frame = CGRectMake(10.0f * s, 0, width - 20.0f * s, CGRectGetHeight(self.contentView.bounds));
    self.label1.font = [UIFont systemFontOfSize:14.0f * s];
    self.label1.adjustsFontSizeToFitWidth = YES;
    self.label1.minimumScaleFactor = 0.7f;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
