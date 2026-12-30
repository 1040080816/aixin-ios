//
//  ZCZListNormalCell.m
//  hongbao
//
//  Created by admin on 2017/11/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZListNormalCell.h"

@implementation ZCZListNormalCell

- (IBAction)addFriendAction:(UIButton *)sender {
    if (_listNormalCellBlock_addFriendAction) {
        _listNormalCellBlock_addFriendAction(_indexPath);
    }
}


- (void)awakeFromNib {
    [super awakeFromNib];
    self.cellIV.layer.masksToBounds = YES;
    self.cellIV.layer.cornerRadius = self.cellIV.frame.size.height/2;
    
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    
    maskLayer.path = [UIBezierPath bezierPathWithRoundedRect:_cellAddfriendsBtn.bounds  byRoundingCorners: UIRectCornerTopLeft | UIRectCornerBottomLeft cornerRadii: (CGSize){_cellAddfriendsBtn.frame.size.height/2, _cellAddfriendsBtn.frame.size.height/2}].CGPath
    ;
    _cellAddfriendsBtn.layer.mask = maskLayer;
    
    
//    self.cellRankingLb.layer.masksToBounds = YES;
//    self.cellRankingLb.layer.cornerRadius = self.cellRankingLb.frame.size.height/2;
    
    CAShapeLayer *maskLayer2 = [CAShapeLayer layer];
    
    maskLayer2.path = [UIBezierPath bezierPathWithRoundedRect:_cellRankingLb.bounds  byRoundingCorners: UIRectCornerTopRight | UIRectCornerBottomRight cornerRadii: (CGSize){_cellRankingLb.frame.size.height/2, _cellRankingLb.frame.size.height/2}].CGPath
    ;
    _cellRankingLb.layer.mask = maskLayer2;
    
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
