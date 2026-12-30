//
//  ZCZRedDetailModel.m
//  hongbao
//
//  Created by admin on 2017/12/2.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZRedDetailModel.h"

@implementation ZCZRedDetailModel

+ (NSDictionary *)objectClassInArray
{
    //集合-对象对应关系（用于类型是对象的变量）
    return @{
             @"redPacketNumberList":@"ZCZRedDetailPeopleModel",
             @"redPacketNumberNewList":@"ZCZRedDetailPeopleModel"
             };
}

@end
