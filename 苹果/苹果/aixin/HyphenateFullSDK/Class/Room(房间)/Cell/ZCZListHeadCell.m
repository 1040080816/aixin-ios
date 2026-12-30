//
//  ZCZListHeadCell.m
//  hongbao
//
//  Created by admin on 2017/11/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZListHeadCell.h"

@implementation ZCZListHeadCell


- (IBAction)addFriendAction:(UIButton *)sender {
    if (_listHeadCellBlock_addFriendAction) {
        _listHeadCellBlock_addFriendAction(_indexPath);
    }
}


- (void)awakeFromNib {
    [super awakeFromNib];
    self.cellIV.layer.masksToBounds = YES;
    self.cellIV.layer.cornerRadius = self.cellIV.frame.size.height/2;
    
    CAShapeLayer *maskLayer1 = [CAShapeLayer layer];
    maskLayer1.path = [UIBezierPath bezierPathWithRoundedRect:_cellRankingLb.bounds  byRoundingCorners: UIRectCornerTopRight | UIRectCornerBottomRight cornerRadii: (CGSize){_cellRankingLb.frame.size.height/2, _cellRankingLb.frame.size.height/2}].CGPath
    ;
    _cellRankingLb.layer.mask = maskLayer1;
    
     CAShapeLayer *maskLayer2 = [CAShapeLayer layer];
    maskLayer2.path = [UIBezierPath bezierPathWithRoundedRect:_cellAddFriendBtn.bounds  byRoundingCorners: UIRectCornerTopLeft | UIRectCornerBottomLeft cornerRadii: (CGSize){_cellAddFriendBtn.frame.size.height/2, _cellAddFriendBtn.frame.size.height/2}].CGPath
    ;
    _cellAddFriendBtn.layer.mask = maskLayer2;
    
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
