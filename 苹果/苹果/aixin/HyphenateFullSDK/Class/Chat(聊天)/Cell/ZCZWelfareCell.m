//
//  ZCZWelfareCell.m
//  hongbao
//
//  Created by admin on 2017/12/12.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZWelfareCell.h"

@implementation ZCZWelfareCell

- (IBAction)choiceWelfareAction:(UIButton *)sender {
    sender.selected = !sender.selected;
    if (sender.selected) {
        if (_welfareCellBlock_changeWelfareAction) {
            _welfareCellBlock_changeWelfareAction(_indexPath,YES);
        }
    }else{
        _welfareCellBlock_changeWelfareAction(_indexPath,NO);
    }
}

-(void)changeBtnStateWithWelfareType:(NSString *)welfareType{
    
    if (_indexPath.row == 0) {
        if ([welfareType containsString:@"shunzi"]) {
            _cellIV.selected = YES;
        }
    }else if (_indexPath.row == 1){
        if ([welfareType containsString:@"baozi"]) {
            _cellIV.selected = YES;
        }
    }else if (_indexPath.row == 2){
        if ([welfareType containsString:@"yifen"]) {
            _cellIV.selected = YES;
        }
    }
}


- (void)awakeFromNib {
    [super awakeFromNib];
      [_cellIV setImage:[UIImage imageNamed:@"img_cell_selected_no"] forState:UIControlStateNormal];
     [_cellIV setImage:[UIImage imageNamed:@"img_cell_selected"] forState:UIControlStateSelected];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
