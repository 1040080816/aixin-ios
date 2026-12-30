
//
//  ChatRoomModel.m
//  hongbao
//
//  Created by luoping on 2017/2/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ChatRoomModel.h"

@implementation ChatRoomModel

@end
@implementation ChatRoomModelData

@end
@implementation ChatRoomDetailModel

+ (JSONKeyMapper *)keyMapper {
    return [[JSONKeyMapper alloc] initWithModelToJSONDictionary:@{@"Id":@"id"}];
}

@end
