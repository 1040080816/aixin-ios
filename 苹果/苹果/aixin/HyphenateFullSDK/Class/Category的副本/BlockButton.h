//
//  BlockButton.h
//  shezhan
//
//  Created by admin on 2017/3/13.
//  Copyright © 2017年 haoniu. All rights reserved.
//

#import <Foundation/Foundation.h>

@class BlockButton;

typedef void (^TouchButton)(BlockButton *btn);

@interface BlockButton : UIButton

@property(nonatomic,copy)TouchButton block;
@end
