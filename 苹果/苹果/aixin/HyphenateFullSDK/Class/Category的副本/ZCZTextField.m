//
//  ZCZTextField.m
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZTextField.h"

@implementation ZCZTextField

-(void)deleteBackward{
   // ！！！这里要调用super方法，要不然删不了东西
    [super deleteBackward];
    
    if ([self.ZCZ_delegate respondsToSelector:@selector(ZCZTextFieldDeleteBackward:)]) {
        [self.ZCZ_delegate ZCZTextFieldDeleteBackward:self];
    }
}

@end
