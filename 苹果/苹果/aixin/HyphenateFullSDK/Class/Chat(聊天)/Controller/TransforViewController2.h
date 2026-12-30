//
//  TransforViewController2.h
//  hongbao
//
//  Created by luoping on 2017/3/17.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"
@protocol TransforDelegateOneToOne<NSObject>
-(void)TransforDelegateWithParams:(NSDictionary *)dic;
@end

@interface TransforViewController2 : BaseViewController
@property (nonatomic,weak) id<TransforDelegateOneToOne>delegate;
@property (nonatomic,copy)NSString *name;
@end
