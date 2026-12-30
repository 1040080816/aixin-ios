//
//  DetailCell2.m
//  hongbao
//
//  Created by luoping on 2017/3/31.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "DetailCell2.h"

@implementation DetailCell2

- (void)awakeFromNib {
    [super awakeFromNib];
    _unAduitNumLb.layer.masksToBounds = YES;
    _unAduitNumLb.layer.cornerRadius = CGRectGetHeight(_unAduitNumLb.frame)/2;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
