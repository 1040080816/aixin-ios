//
//  ZCZMyWalletModel.h
//  hongbao
//
//  Created by admin on 2018/1/24.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZMyWalletModel : NSObject

//alipay = "";
//createTime = "2018-01-24 17:17:40";
//description = "";
//id = 18;
//money = "9.91";
//realname = "";
//status = 1;
//type = 0;
//userId = 119;

@property (nonatomic,copy) NSString * alipay;
@property (nonatomic,copy) NSString * createTime;
@property (nonatomic,copy) NSString * desc;
@property (nonatomic,copy) NSString * id;
@property (nonatomic,copy) NSString * money ;
@property (nonatomic,copy) NSString * realname;
@property (nonatomic,copy) NSString * status;
@property (nonatomic,copy) NSString * type ;
@property (nonatomic,copy) NSString * userId ;

@end
