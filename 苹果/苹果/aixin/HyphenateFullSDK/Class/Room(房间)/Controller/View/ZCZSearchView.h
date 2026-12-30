//
//  ZCZSearchView.h
//  hongbao
//
//  Created by admin on 2017/12/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ZCZSearchViewBlock_scarchAction)();

@interface ZCZSearchView : UIView

-(id)initWithCGRect:(CGRect)rect;

@property (nonatomic,copy) ZCZSearchViewBlock_scarchAction searchViewBlock_scarchAction;

@end
