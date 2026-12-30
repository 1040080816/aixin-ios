//
//  ChatRoomModel1.m
//  hongbao
//
//  Created by luoping on 2017/4/17.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ChatRoomModel1.h"

@implementation ChatRoomModel1
+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"Id":@"id"}];
}
@end
