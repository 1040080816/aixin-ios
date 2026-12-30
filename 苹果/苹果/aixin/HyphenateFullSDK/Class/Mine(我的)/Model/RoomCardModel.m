//
//  RoomCardModel.m
//  hongbao
//
//  Created by luoping on 2017/2/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RoomCardModel.h"

@implementation RoomCardModel
+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"cardId":@"id"}];
}
@end
