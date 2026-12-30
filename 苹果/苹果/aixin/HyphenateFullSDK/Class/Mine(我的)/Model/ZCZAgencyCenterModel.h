//
//  ZCZAgencyCenterModel.h
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZAgencyCenterModel : NSObject

//day = "0.0000";
//dayType = "1,15,16,22,23,2,21,3,5,6,8,111,14,42";
//group = "0.0000";
//groupType = "1,15,16,22,23,2,21,3,5,6,8,111";
//month = "0.0000";
//monthType = "1,15,16,22,23,2,21,3,5,6,8,111,14,42";
//proxyFeeIncome = "0.0000";
//proxyFeeIncomeType = 42;
//referee = "0.0000";
//refereeType = 14;


@property (nonatomic,copy) NSString * day;
@property (nonatomic,copy) NSString * dayType;
@property (nonatomic,copy) NSString * group;
@property (nonatomic,copy) NSString * groupType;
@property (nonatomic,copy) NSString * month;
@property (nonatomic,copy) NSString * monthType;
@property (nonatomic,copy) NSString * proxyFeeIncome;
@property (nonatomic,copy) NSString * proxyFeeIncomeType;
@property (nonatomic,copy) NSString * referee;
@property (nonatomic,copy) NSString * refereeType;



@end
