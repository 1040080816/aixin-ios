//
//  LPRedPackageModel.m
//  hongbao
//
//  Created by luoping on 2017/2/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "LPRedPackageModel.h"

@implementation LPRedPackageModel

@end
@implementation LPRedPackageModelDetail

+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"redid":@"id"}];
}

@end
