//
//  ZCZCreditExchangeModel.h
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZCreditExchangeModel : NSObject

//createTime = "2017-12-07 10:32:33";
//credit = 25000;
//id = 4;
//money = 30;
//name = "25000\U79ef\U520630\U8da3\U5e01";
//status = 0;
//validTime = "<null>";


@property (nonatomic,copy) NSString * createTime;
@property (nonatomic,copy) NSString * credit;
@property (nonatomic,copy) NSString * id;
@property (nonatomic,copy) NSString * money;
@property (nonatomic,copy) NSString * name;
@property (nonatomic,copy) NSString * status;
@property (nonatomic,copy) NSString * validTime;

@end
