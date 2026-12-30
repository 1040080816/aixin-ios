//
//  MyRoomCell.m
//  hongbao
//
//  Created by luoping on 2017/2/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "MyRoomCell.h"

@implementation MyRoomCell

- (void)awakeFromNib {
    [super awakeFromNib];
    self.bgImage.image =  [self.bgImage.image resizableImageWithCapInsets:UIEdgeInsetsMake(20, 0, 30, 200) resizingMode:UIImageResizingModeStretch];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (IBAction)btnClick:(id)sender {
    self.buyBlock();
}
@end
