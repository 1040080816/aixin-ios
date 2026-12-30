//
//  ZCZApplyListCell.m
//  hongbao
//
//  Created by admin on 2018/1/4.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZApplyListCell.h"

@implementation ZCZApplyListCell

-(void)setCellStatusLbShowWithStatus:(NSString *)status{
    if ([status isEqualToString:@"1"]) {
        _cellStatusLb.text = @"审核通过";
    }else if ([status isEqualToString:@"2"]) {
        _cellStatusLb.text = @"被拒绝";
    }else if ([status isEqualToString:@"3"]) {
        _cellStatusLb.text = @"申请中";
    }
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
