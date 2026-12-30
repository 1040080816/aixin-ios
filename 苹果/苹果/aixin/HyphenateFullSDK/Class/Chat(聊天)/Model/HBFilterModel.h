//
//  HBFilterModel.h
//  hongbao
//
//  Created by luoping on 2017/3/3.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>
@protocol HBFilterModelDetail;
@interface HBFilterModel : JSONModel
@property(nonatomic,copy)NSString<Optional> *allowMoney;
@property(nonatomic,copy)NSString <Optional> *bagAmount;
@property(nonatomic,copy)NSString<Optional> *mark;
@property(nonatomic,copy)NSString <Optional> *name;
@property(nonatomic,copy)NSString<Optional> *rabNum;
@property(nonatomic,copy)NSArray  <Optional,HBFilterModelDetail> *rabs;
@property(nonatomic,copy)NSString<Optional> *sendHead;
@property(nonatomic,copy)NSString<Optional> *rabMoney;
@property(nonatomic,copy)NSString <Optional> *surplusMoney;
@property(nonatomic,copy)NSString <Optional> *sendLoginName;
@property(nonatomic,copy)NSString <Optional> *sendName;
@property(nonatomic,copy)NSString <Optional> *money;
@end
@interface HBFilterModelDetail : JSONModel
@property(nonatomic,copy)NSString<Optional> *addTime;
@property(nonatomic,copy)NSString <Optional> *customerId;
@property(nonatomic,copy)NSString<Optional> *delFlag;
@property(nonatomic,copy)NSString <Optional> *head;
@property(nonatomic,copy)NSString <Optional> *Id;
@property(nonatomic,copy)NSString <Optional> *loginName;
@property(nonatomic,copy)NSString <Optional> *money;
@property(nonatomic,copy)NSString <Optional> *nickName;
@property(nonatomic,copy)NSString <Optional> *radBagId;
@property(nonatomic,copy)NSString <Optional> *sendHead;
@property(nonatomic,copy)NSString <Optional> *surplusMoney;
@property(nonatomic,copy)NSString <Optional> *isPunishment;
@end
