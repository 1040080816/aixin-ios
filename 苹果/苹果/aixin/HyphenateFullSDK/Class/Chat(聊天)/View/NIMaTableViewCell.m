//
//  NIMaTableViewCell.m
//  hongbao
//
//  Created by luoping on 2017/3/22.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "NIMaTableViewCell.h"

@implementation NIMaTableViewCell

@synthesize bubbleView = _bubbleView;
- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}
-(void)fuzhi:(id<IMessageModel>)model{
    self.model = model;
    NSLog(@"------%@",model.message.ext);
}
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    
}

@end
