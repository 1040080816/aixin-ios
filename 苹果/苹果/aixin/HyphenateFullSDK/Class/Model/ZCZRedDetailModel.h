//
//  ZCZRedDetailModel.h
//  hongbao
//
//  Created by admin on 2017/12/2.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ZCZRedDetailPeopleModel.h"

@interface ZCZRedDetailModel : DHResultModel

//amount = 2;
//createTime = "2017-12-21 16:55:58";
//id = 1381;
//isWelfare = 1;
//money = 10;
//odds = 1;
//punishType = 0;
//redPacketNumberMap = "<null>";

@property (nonatomic,copy) NSString *amount;
@property (nonatomic,copy) NSString *createTime;
@property (nonatomic,copy) NSString *id;
@property (nonatomic,copy) NSString *isWelfare;
@property (nonatomic,copy) NSString *money;
@property (nonatomic,copy) NSString *odds;
@property (nonatomic,copy) NSString *punishType;
@property (nonatomic,copy) NSString *redPacketNumberMap;

@property (nonatomic,strong) NSArray *redPacketNumberList;//<ZCZRedDetailPeopleModel *>
@property (nonatomic,strong) NSArray *redPacketNumberNewList;//<ZCZRedDetailPeopleModel *>

//redPacketNumberNewMap = "<null>";
//remark = "";
//roomId = 92;
//roomUserId = 43;
//status = 1;
//thunderPoint = 0;
//type = 1;
//userId = 44;
//userName = "";
//welfareType = "";
@property (nonatomic,copy) NSString *redPacketNumberNewMap;
@property (nonatomic,copy) NSString *remark;
@property (nonatomic,copy) NSString *roomId ;
@property (nonatomic,copy) NSString *roomUserId;
@property (nonatomic,copy) NSString *status;
@property (nonatomic,copy) NSString *thunderPoint ;
@property (nonatomic,copy) NSString *type ;
@property (nonatomic,copy) NSString *userId;
@property (nonatomic,copy) NSString *userName;
@property (nonatomic,copy) NSString *welfareType;

@end
