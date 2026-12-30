//
//  ChatRoomModel.h
//  hongbao
//
//  Created by luoping on 2017/2/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>
@protocol ChatRoomDetailModel;
@class ChatRoomModelData;

@interface ChatRoomModel : JSONModel
@property(nonatomic,copy)ChatRoomModelData<Optional> *data;
@property(nonatomic,copy)NSString <Optional> *code;
@end

@interface ChatRoomModelData : JSONModel
@property(nonatomic,copy)NSArray <Optional,ChatRoomDetailModel> *rows;
@property(nonatomic,copy)NSString <Optional> *totalPage;
@end

@interface ChatRoomDetailModel : JSONModel
@property(nonatomic,copy)NSString<Optional> *addTime;
@property(nonatomic,copy)NSString <Optional> *bagAmount;
@property(nonatomic,copy)NSString<Optional> *customerId;
@property(nonatomic,copy)NSString<Optional> *delFlag;
@property(nonatomic,copy)NSString<Optional> *money;
@property(nonatomic,copy)NSString<Optional> *Id;
@property(nonatomic,copy)NSString<Optional> *head;
@property (nonatomic,copy)NSString <Optional> *name;
@property (nonatomic,copy)NSString <Optional> *notice;
@property (nonatomic,copy)NSString <Optional> *punishmentMoney;
@property (nonatomic,copy)NSString <Optional> *punishmentRank;
@property (nonatomic,copy)NSString <Optional> *roomPwd;
@property (nonatomic,copy)NSString <Optional> *selfMotion;
@property (nonatomic,copy)NSString <Optional> *surplusTime;
@property (nonatomic,copy)NSString <Optional> *loginName;
@property (nonatomic,copy)NSString <Optional> *roomNum;
@property (nonatomic,copy)NSString <Optional> *type;
@property (nonatomic,copy)NSString <Optional> *multiple;
@end
