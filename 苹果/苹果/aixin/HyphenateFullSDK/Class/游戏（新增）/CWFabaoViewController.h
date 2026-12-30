//
//  CWFabaoViewController.h
//  hongbao
//
//  Created by 陈伟 on 2018/12/20.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "BaseViewController.h"

typedef void(^CWFabaoViewControllerBlock)(void);
NS_ASSUME_NONNULL_BEGIN

@interface CWFabaoViewController : BaseViewController

@property (nonatomic,strong) NSString *huanxinGroupId;

@property (nonatomic,strong) NSString *odd;

@property (nonatomic,strong) NSString *amount;

@property (nonatomic,strong) NSString *moneyMin;

@property (nonatomic,strong) NSString *moneyMax;

@property (nonatomic,copy) CWFabaoViewControllerBlock block;

@end

NS_ASSUME_NONNULL_END
