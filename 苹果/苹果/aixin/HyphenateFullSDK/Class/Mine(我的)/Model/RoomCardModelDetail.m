
//
//  RoomCardModelDetail.m
//  hongbao
//
//  Created by luoping on 2017/2/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RoomCardModelDetail.h"

@implementation RoomCardModelDetail
+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"Id":@"id"}];
}

@end
