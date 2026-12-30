//
//  ZCZRedDetailPeopleModel.h
//  hongbao
//
//  Created by admin on 2017/12/2.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZRedDetailPeopleModel : NSObject

//avatarUrl = "";
//id = 3601;
//isPunish = 1;
//money = "8.34";
//proceMoneyExt = "0.6672";
//proceMoneyProxy = "0.1334";
//proceMoneySys = "0.3336";
//proceMoneyTwo = "0.2002";
//punishMoney = 0;
//rabTime = "2018-01-12 11:38:31";
//redPacketId = 1490;
//redPacketUserId = 0;
//redPacketUserName = "";
//status = 0;
//type = 0;
//userId = 126;
//userName = "\U8bb0\U5f97\U8bb0\U5f97\U91d1\U989d";
//welfare = 0;
//welfareType = "";


@property (nonatomic,copy) NSString * avatarUrl;
@property (nonatomic,copy) NSString * id;
/**1:不处罚 2：处罚*/
@property (nonatomic,copy) NSString * isPunish;
@property (nonatomic,copy) NSString * isPtUser;//是否平台用户
@property (nonatomic,copy) NSString * money;
@property (nonatomic,copy) NSString * proceMoneyProxy;
@property (nonatomic,copy) NSString * proceMoneySys;
@property (nonatomic,copy) NSString * punishMoney;
@property (nonatomic,copy) NSString * rabTime;
@property (nonatomic,copy) NSString * redPacketId;
@property (nonatomic,copy) NSString * redPacketUserId;
@property (nonatomic,copy) NSString * redPacketUserName;
@property (nonatomic,copy) NSString * status;
@property (nonatomic,copy) NSString * type;
@property (nonatomic,copy) NSString * userId;
@property (nonatomic,copy) NSString * userName;
@property (nonatomic,copy) NSString * welfare;
@property (nonatomic,copy) NSString * welfareType;
@property (nonatomic,copy) NSString * headImg;
@property (nonatomic,copy) NSString * nickName;

@end
