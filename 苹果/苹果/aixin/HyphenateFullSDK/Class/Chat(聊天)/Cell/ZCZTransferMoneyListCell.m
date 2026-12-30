//
//  ZCZTransferMoneyListCell.m
//  hongbao
//
//  Created by admin on 2017/12/22.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZTransferMoneyListCell.h"

@implementation ZCZTransferMoneyListCell

- (void)awakeFromNib {
    [super awakeFromNib];
    _cellIV.layer.masksToBounds = YES;
    _cellIV.layer.cornerRadius = 4;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
