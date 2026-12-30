//
//  OverdueTableViewCell.m
//  hongbao
//
//  Created by luoping on 2017/4/24.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "OverdueTableViewCell.h"

@implementation OverdueTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.bgView.layer.cornerRadius = 5;
    self.bgView.layer.masksToBounds = 5;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
