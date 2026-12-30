//
//  SerTableViewCell.m
//  hongbao
//
//  Created by luoping on 2017/2/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "SerTableViewCell.h"

@implementation SerTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    _unReadNumLb.layer.masksToBounds = YES;
    _unReadNumLb.layer.cornerRadius = _unReadNumLb.frame.size.height/2;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
