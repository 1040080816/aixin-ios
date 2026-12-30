//
//  BackCell.m
//  RedPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BackCell.h"
#import "AppDelegate.h"
#import "ZCZLoginViewController.h"
@implementation BackCell

- (void)awakeFromNib {
    [super awakeFromNib];
    self.btn1.layer.cornerRadius = 5;
    self.btn1.layer.masksToBounds = YES;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (IBAction)backClick:(UIButton *)sender {
    
    
    if (_backCellBlock_logoutAction) {
        _backCellBlock_logoutAction();
    }
    
    

}


@end
