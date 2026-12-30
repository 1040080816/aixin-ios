//
//  RPDetailCell.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RPDetailCell.h"

@implementation RPDetailCell

- (void)awakeFromNib {
    [super awakeFromNib];
    self.iconImag.layer.cornerRadius = 5;
    self.iconImag.layer.masksToBounds = YES;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
