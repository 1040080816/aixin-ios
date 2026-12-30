
//
//  BannerModel.m
//  hongbao
//
//  Created by luoping on 2017/3/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BannerModel.h"

@implementation BannerModel
+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"Id":@"id"}];
}

@end
