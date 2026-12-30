//
//  RPDetail1Cell.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RPDetail1Cell.h"

@interface RPDetail1Cell ()
@property (nonatomic, assign) BOOL cwLayoutReady;
@end

@implementation RPDetail1Cell

-(void)setStatusViewShowWithStatus:(NSInteger)status{
    if (status == 0) {
        [self.cellStatusIV setImage:[UIImage imageNamed:@"img_sqzj"]];
        self.cellStatusLb.text = @"手气最佳";
        self.cellStatusLb.textColor = RGB(255, 118, 57);
    }
//    }else{
//        [self.cellStatusIV setImage:[UIImage imageNamed:@"img_sqzc"]];
//        self.cellStatusLb.text = @"手气最差";
//        self.cellStatusLb.textColor = RGBJ(163);
//    }
}

+ (CGFloat)cw_scaleForWidth:(CGFloat)width
{
    if (width <= 0) {
        return 1.0f;
    }
    return MIN(MAX(width / 375.0f, 0.85f), 1.3f);
}

+ (CGFloat)cw_rowHeightForWidth:(CGFloat)width
{
    return ceilf(60.0f * [self cw_scaleForWidth:width]);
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
    for (UIView *subview in self.cellStatusView.subviews) {
        [subview removeConstraints:subview.constraints];
        subview.translatesAutoresizingMaskIntoConstraints = YES;
    }
}

- (void)awakeFromNib {
    [super awakeFromNib];
    [self cw_switchToManualLayout];
    self.iconImag.layer.cornerRadius = 5;
    self.iconImag.layer.masksToBounds = YES;
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    CGFloat width = CGRectGetWidth(self.contentView.bounds);
    if (width <= 0) {
        return;
    }
    CGFloat s = [RPDetail1Cell cw_scaleForWidth:width];
    self.iconImag.frame = CGRectMake(10.0f * s, 10.0f * s, 40.0f * s, 40.0f * s);
    self.iconImag.layer.cornerRadius = 5.0f * s;

    CGFloat moneyWidth = 110.0f * s;
    self.money.frame = CGRectMake(width - 15.0f * s - moneyWidth, 10.0f * s, moneyWidth, 21.0f * s);
    self.money.font = [UIFont systemFontOfSize:14.0f * s];
    self.money.textAlignment = NSTextAlignmentRight;
    self.money.adjustsFontSizeToFitWidth = YES;
    self.money.minimumScaleFactor = 0.7f;

    CGFloat nameWidth = MAX(width - 60.0f * s - 15.0f * s - moneyWidth - 8.0f * s, 40.0f);
    self.name.frame = CGRectMake(60.0f * s, 10.0f * s, nameWidth, 21.0f * s);
    self.name.font = [UIFont systemFontOfSize:15.0f * s];

    self.time.frame = CGRectMake(60.0f * s, 31.0f * s, MAX(width - 60.0f * s - 15.0f * s, 40.0f), 20.0f * s);
    self.time.font = [UIFont systemFontOfSize:12.0f * s];

    self.cellStatusView.frame = CGRectMake(width - 15.0f * s - 71.0f * s, 33.0f * s, 71.0f * s, 16.0f * s);
    self.cellStatusIV.frame = CGRectMake(0, 0, 16.0f * s, 16.0f * s);
    self.cellStatusLb.frame = CGRectMake(20.0f * s, 0, 51.0f * s, 16.0f * s);
    self.cellStatusLb.font = [UIFont systemFontOfSize:12.0f * s];

    self.cellStatusStrLb.frame = CGRectMake(width - 15.0f * s - 90.0f * s, 31.0f * s, 90.0f * s, 20.0f * s);
    self.cellStatusStrLb.font = [UIFont systemFontOfSize:12.0f * s];
    self.cellStatusStrLb.textAlignment = NSTextAlignmentRight;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    
}

@end
