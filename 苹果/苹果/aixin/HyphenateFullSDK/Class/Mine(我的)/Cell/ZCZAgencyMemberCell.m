//
//  ZCZAgencyMemberCell.m
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZAgencyMemberCell.h"

@implementation ZCZAgencyMemberCell

- (void)awakeFromNib {
    [super awakeFromNib];
    _cellIV.layer.masksToBounds = YES;
    _cellIV.layer.cornerRadius = _cellIV.frame.size.width/2.0;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
