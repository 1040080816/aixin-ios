//
//  ZCZHXExtModel.h
//  hongbao
//
//  Created by admin on 2017/12/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZHXExtModel : NSObject

//describe = "\U7ea2\U5305\U8d85\U65f6\U9000\U8fd8";
//money = "6.00";
//msgType = returngold;
//redpacketid = 445;
//type = redpacketuser;

@property (nonatomic,copy) NSString * describe;
@property (nonatomic,copy) NSString * money;
@property (nonatomic,copy) NSString * msgType;
@property (nonatomic,copy) NSString * redpacketid;
@property (nonatomic,copy) NSString * type;

@end
