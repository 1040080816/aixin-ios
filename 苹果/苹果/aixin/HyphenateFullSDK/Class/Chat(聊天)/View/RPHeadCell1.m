//
//  RPHeadCell1.m
//  hongbao
//
//  Created by luoping on 2017/3/20.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RPHeadCell1.h"

@implementation RPHeadCell1

- (void)awakeFromNib {
    [super awakeFromNib];
    self.iconImg.layer.cornerRadius = 5;
    self.iconImg.layer.masksToBounds = YES;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
