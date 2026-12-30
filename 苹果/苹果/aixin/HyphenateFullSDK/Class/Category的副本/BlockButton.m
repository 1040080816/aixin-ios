//
//  BlockButton.m
//  shezhan
//
//  Created by admin on 2017/3/13.
//  Copyright © 2017年 haoniu. All rights reserved.
//

#import "BlockButton.h"
#import <QuartzCore/QuartzCore.h>

@implementation BlockButton

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.layer.masksToBounds = YES;
//        self.layer.cornerRadius = 10;
//        self.layer.borderWidth = 2;
//        self.layer.shadowRadius = 2;
//        self.layer.shadowColor = [UIColor grayColor].CGColor;
//        self.layer.borderColor = [UIColor redColor].CGColor;
        [self addTarget:self action:@selector(touchAction:) forControlEvents:UIControlEventTouchUpInside];
        
    }
    return self;
}

- (void)touchAction:(id)sender{
    if (_block) {
        _block(self);
    }
}


@end
