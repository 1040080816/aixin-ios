//
//  RoomCardModel.h
//  hongbao
//
//  Created by luoping on 2017/2/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>

@interface RoomCardModel : JSONModel
@property(nonatomic,copy)NSString<Optional> *cardTime;
@property(nonatomic,strong)NSString <Optional> *delFlag;
@property(nonatomic,copy)NSString<Optional> *cardId;
@property(nonatomic,copy)NSString<Optional> *price;
@property(nonatomic,copy)NSString<Optional> *sign;
@property(nonatomic,copy)NSString<Optional> *title;
@end
