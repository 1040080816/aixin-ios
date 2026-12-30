//
//  ZCZAgencyListModel.m
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZAgencyListModel.h"

@implementation ZCZAgencyListModel

+(void)initialize
{
    //key-value对应关系
    [ZCZAgencyListModel mj_setupReplacedKeyFromPropertyName:^NSDictionary *{
        return @{
                 @"desc":@"description"
                 };
    }];
}

@end
