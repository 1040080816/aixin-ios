//
//  ZCZHXRedMsgModel.h
//  hongbao
//
//  Created by admin on 2017/11/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface ZCZHXRedMsgModel : NSObject

//amount = 2;
//avatarurl = "/uploadFile/avatar/[2017-12-05-09-57-32]_0.8802187206865741.png";
//id = 44;
//money = "10.00";
//msgType = redpacket;
//nickname = "\U4f1a\U54586067";
//odds = "1.0";
//redPacketType = 1;
//redpacketid = 1381;
//remark = "\U606d\U559c\U53d1\U8d22";
//thunderPoint = 0;

@property (nonatomic,copy) NSString *sendid ;
@property (nonatomic,copy) NSString *sendnickname;
@property (nonatomic,copy) NSString *headImg;
@property (nonatomic,copy) NSString *amount;
@property (nonatomic,copy) NSString *avatarurl;
@property (nonatomic,copy) NSString *id;
@property (nonatomic,copy) NSString *money;
@property (nonatomic,copy) NSString *msgType;
@property (nonatomic,copy) NSString *nickname;
@property (nonatomic,copy) NSString *odds;
@property (nonatomic,copy) NSString *redPacketType;
@property (nonatomic,copy) NSString *redpacketid;
@property (nonatomic,copy) NSString *remark;
@property (nonatomic,copy) NSString *thunderPoint;
@property (nonatomic,copy) NSString *isclick;


@end
