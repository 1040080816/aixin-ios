//
//  WXModel.h
//  hongbao
//
//  Created by luoping on 2017/5/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>

@interface WXModel : JSONModel
@property(nonatomic,copy)NSString<Optional> *appid;
@property(nonatomic,copy)NSString<Optional> *noncestr;
@property(nonatomic,copy)NSString<Optional> *package;
@property(nonatomic,copy)NSString<Optional> *partnerid;
@property(nonatomic,copy)NSString<Optional> *prepayid;
@property(nonatomic,copy)NSString<Optional> *sign;
@property(nonatomic,copy)NSString<Optional> *timestamp;

@end
