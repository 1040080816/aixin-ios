//
//  CWFaBaoDuoVC.h
//  hongbao
//
//  Created by Apple on 2019/1/26.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "BaseViewController.h"

typedef void(^CWFaBaoDuoVCBlock)(void);
NS_ASSUME_NONNULL_BEGIN

@interface CWFaBaoDuoVC : BaseViewController

@property (nonatomic,strong) NSString *huanxinGroupId;

@property (nonatomic,strong) NSString *moneyMin;

@property (nonatomic,strong) NSString *moneyMax;

@property (nonatomic,strong) NSDictionary * dict;

@property (nonatomic,copy) CWFaBaoDuoVCBlock block;
@end

NS_ASSUME_NONNULL_END
