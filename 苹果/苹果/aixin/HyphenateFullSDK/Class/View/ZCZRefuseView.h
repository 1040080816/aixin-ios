//
//  ZCZRefuseView.h
//  HaoniuWebProject
//
//  Created by admin on 2018/1/9.
//  Copyright © 2018年 朱传正. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ZCZRefuseViewBlock_sureRefuseAction)(NSString *refuseReasonStr);

typedef void(^ZCZRefuseViewBlock_cancelAction)();

@interface ZCZRefuseView : UIView

@property (nonatomic,copy) ZCZRefuseViewBlock_sureRefuseAction refuseViewBlock_sureRefuseAction;

@property (nonatomic,copy) ZCZRefuseViewBlock_cancelAction refuseViewBlock_cancelAction;

-(id)initWithCGRect:(CGRect)rect;

@end
