//
//  RebRedPackageTableViewCell.m
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RebRedPackageTableViewCell.h"

@implementation RebRedPackageTableViewCell
@synthesize bubbleView = _bubbleView;
- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}
-(void)fuzhi:(id<IMessageModel>)model{
    self.model = model;
    //NSLog(@"------%@",model.message.ext);
}
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    
}

@end
