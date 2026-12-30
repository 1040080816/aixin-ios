//
//  ZCZRedRecordModel.h
//  hongbao
//
//  Created by admin on 2017/12/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZRedRecordModel : NSObject

//    money = "7.94\U8da3\U5e01";
//    name = "\U7ea2\U5305\U5bf9\U6218";
//    time = "2017-12-28 11:55:50";

@property (nonatomic,copy) NSString * money;
@property (nonatomic,copy) NSString * name;
@property (nonatomic,copy) NSString * time ;
@property (nonatomic,copy) NSString * serviceMoney;

@end
