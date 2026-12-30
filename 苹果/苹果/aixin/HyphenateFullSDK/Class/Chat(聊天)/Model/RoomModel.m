//
//  RoomModel.m
//  hongbao
//
//  Created by luoping on 2017/3/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RoomModel.h"

@implementation RoomModel
+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"redid":@"id"}];
}
@end
