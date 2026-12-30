//
//  headCell.m
//  RedPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "headCell.h"
#import "UIView+Util.h"

@implementation headCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
   
    self.useIcon.layer.masksToBounds = YES;
    self.useIcon.layer.cornerRadius = 5;
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (IBAction)infoSet:(UIButton *)sender {
//    self.setInfo();
//     [self.navigationController pushViewController:[InfoSetViewController new] animated:YES];
}
@end
