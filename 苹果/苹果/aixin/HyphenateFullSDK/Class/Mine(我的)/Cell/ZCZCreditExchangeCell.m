//
//  ZCZCreditExchangeCell.m
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZCreditExchangeCell.h"

@implementation ZCZCreditExchangeCell

- (IBAction)exchangeCreditAvcvtion:(UIButton *)sender {
    if (_creditExchangeCellBlock_ExchangeCreditAction) {
        _creditExchangeCellBlock_ExchangeCreditAction(_indexPath);
    }
}


- (void)awakeFromNib {
    [super awakeFromNib];
    self.cellCreditLb.layer.masksToBounds = YES;
    self.cellCreditLb.layer.cornerRadius = 2;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
