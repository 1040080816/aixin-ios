//
//  ZCZUserModel.m
//  hongbao
//
//  Created by admin on 2017/11/18.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZUserModel.h"

@implementation ZCZUserModel



+(void)initialize
{
    //key-value对应关系（用于属性名称不同）
    [ZCZUserModel mj_setupReplacedKeyFromPropertyName:^NSDictionary *{
        return @{
                 @"userid":@"userId",
                 @"avatarUrl":@"userImg",
                 @"realname":@"realName",
                 @"isPayPwd":@"isPayPsd"
                 };
    }];
}


@end
