//
//  RPHeadCell.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RPHeadCell.h"

@implementation RPHeadCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.iconImg.layer.cornerRadius = 5;
    self.iconImg.layer.masksToBounds = YES;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
