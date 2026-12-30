//
//  LPRedPackageModel.h
//  hongbao
//
//  Created by luoping on 2017/2/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>
@class LPRedPackageModelDetail;
@interface LPRedPackageModel : JSONModel
@property(nonatomic,copy)NSString<Optional> *msgType;
@property(nonatomic,copy)NSString <Optional> *name;
@property(nonatomic,copy)LPRedPackageModelDetail<Optional> *redBagInfo;
@end
@interface LPRedPackageModelDetail : JSONModel
@property(nonatomic,copy)NSString<Optional> *addTime;
@property(nonatomic,copy)NSString <Optional> *allowMoney;
@property(nonatomic,copy)NSString<Optional> *bagAmount;
@property(nonatomic,copy)NSString <Optional> *customerId;
@property(nonatomic,copy)NSString<Optional> *delFlag;
@property(nonatomic,copy)NSString <Optional> *redid;
@property(nonatomic,copy)NSString<Optional> *money;
@property(nonatomic,copy)NSString <Optional> *punishmentMoney;
@property(nonatomic,copy)NSString<Optional> *punishmentRank;
@property(nonatomic,copy)NSString <Optional> *rabNum;
@property(nonatomic,copy)NSString <Optional> *roomId;
@property(nonatomic,copy)NSString<Optional> *surplusMoney;
@property(nonatomic,copy)NSString <Optional> *getCustomerId;
@property(nonatomic,copy)NSString<Optional> *sendCustomerId;
@property(nonatomic,copy)NSString<Optional> *sendWord;
@property(nonatomic,copy)NSString<Optional> *status;
@end
