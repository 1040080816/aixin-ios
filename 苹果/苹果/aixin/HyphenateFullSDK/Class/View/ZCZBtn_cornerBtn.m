//
//  ZCZBtn_cornerBtn.m
//  hongbao
//
//  Created by admin on 2017/12/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZBtn_cornerBtn.h"

@implementation ZCZBtn_cornerBtn

-(void)drawRect:(CGRect)rect{
    self.layer.masksToBounds = YES;
    self.layer.cornerRadius = CGRectGetHeight(self.frame)/2;
    self.backgroundColor = main_btnColor;
}

@end
