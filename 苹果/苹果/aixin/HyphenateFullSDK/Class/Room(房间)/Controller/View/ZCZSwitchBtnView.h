//
//  ZCZSwitchBtnView.h
//  hongbao
//
//  Created by admin on 2017/12/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ZCZSwitchBtnViewBlock_switchAction)(NSInteger selectIndex);

@interface ZCZSwitchBtnView : UIView

-(id)initWithCGRect:(CGRect)rect;

@property (nonatomic,copy) ZCZSwitchBtnViewBlock_switchAction switchBtnViewBlock_switchAction;

@end
