//
//  RoomModel.h
//  hongbao
//
//  Created by luoping on 2017/3/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>

@interface RoomModel : JSONModel
@property(nonatomic,copy)NSString<Optional> *addTime;
@property(nonatomic,copy)NSString <Optional> *bagAmount;
@property(nonatomic,copy)NSString<Optional> *closeTime;
@property(nonatomic,copy)NSString <Optional> *customerId;
@property(nonatomic,copy)NSString<Optional> *delFlag;
@property(nonatomic,copy)NSString <Optional> *redid;
@property(nonatomic,copy)NSString <Optional> *isSysRoom;
@property(nonatomic,copy)NSString<Optional> *loginName;
@property(nonatomic,copy)NSString<Optional> *money;
@property(nonatomic,copy)NSString<Optional> *name;
@property(nonatomic,copy)NSString<Optional> *punishmentMoney;
@property(nonatomic,copy)NSString <Optional> *punishmentRank;
@property(nonatomic,copy)NSString<Optional> *roomPwd;
@property(nonatomic,copy)NSString <Optional> *selfMotion;
@property(nonatomic,copy)NSString <Optional> *surplusTime;
@property(nonatomic,copy)NSString<Optional> *uuId;
@property (nonatomic,copy)NSString <Optional> *type;
@property (nonatomic,copy)NSString <Optional> *multiple;
@end
