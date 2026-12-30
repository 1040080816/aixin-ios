//
//  UINavigationBar+ZCZCustomHeight.m
//  hongbao
//
//  Created by admin on 2018/1/8.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "UINavigationBar+ZCZCustomHeight.h"

#import "objc/runtime.h"

static char const *const heightKey = "Height";

@implementation UINavigationBar (ZCZCustomHeight)

- (void)setHeight:(CGFloat)height
{
    objc_setAssociatedObject(self, heightKey, @(height), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSNumber *)height
{
    return objc_getAssociatedObject(self, heightKey);
}

- (CGSize)sizeThatFits:(CGSize)size
{
    CGSize newSize;
    
    if (self.height) {
        newSize = CGSizeMake(self.superview.bounds.size.width, self.height);
    } else {
        newSize = [super sizeThatFits:size];
    }
    
    return newSize;
}


@end
