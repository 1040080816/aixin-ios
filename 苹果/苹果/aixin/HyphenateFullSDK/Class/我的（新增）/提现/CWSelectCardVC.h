//
//  CWSelectCardVC.h
//  hongbao
//
//  Created by Apple on 2019/1/28.
//  Copyright © 2019年 luoping. All rights reserved.
//


#import "BaseViewController.h"

typedef void(^CWSelectCardVCBlock)(NSInteger type);
NS_ASSUME_NONNULL_BEGIN

@interface CWSelectCardVC : BaseViewController

@property (nonatomic,copy) CWSelectCardVCBlock block;
@end

NS_ASSUME_NONNULL_END
