//
//  RoomHeadTableViewCell.m
//  hongbao
//
//  Created by luoping on 2017/4/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RoomHeadTableViewCell.h"

@implementation RoomHeadTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    self.icon.layer.cornerRadius = 5;
    self.icon.layer.masksToBounds = YES;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
