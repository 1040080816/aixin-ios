//
//  HBFilterModel.m
//  hongbao
//
//  Created by luoping on 2017/3/3.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "HBFilterModel.h"

@implementation HBFilterModel

@end
@implementation HBFilterModelDetail


+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"Id":@"id"}];
}

@end
