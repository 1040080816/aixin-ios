//
//  RoomCardModelDetail.h
//  hongbao
//
//  Created by luoping on 2017/2/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>

@interface RoomCardModelDetail : JSONModel
@property(nonatomic,copy)NSString<Optional> *addTime;
@property(nonatomic,copy)NSString <Optional> *cardId;
@property(nonatomic,copy)NSString<Optional> *cardNum;
@property(nonatomic,copy)NSString<Optional> *customerId;
@property(nonatomic,copy)NSString<Optional> *delFlag;
@property(nonatomic,copy)NSString<Optional> *Id;
@property (nonatomic,copy)NSString <Optional> *isUse;
@property (nonatomic,copy)NSString <Optional> *price;
@property (nonatomic,copy)NSString <Optional> *title;
@property (nonatomic,copy)NSString <Optional> *sign;
@property (nonatomic,copy)NSString <Optional> *cardTime;
@end
