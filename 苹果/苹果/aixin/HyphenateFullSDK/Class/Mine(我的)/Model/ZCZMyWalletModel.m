//
//  ZCZMyWalletModel.m
//  hongbao
//
//  Created by admin on 2018/1/24.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZMyWalletModel.h"

@implementation ZCZMyWalletModel

+(void)initialize
{
    //key-value对应关系
    [ZCZMyWalletModel mj_setupReplacedKeyFromPropertyName:^NSDictionary *{
        return @{
                 @"desc":@"description"
                 };
    }];
}

@end
