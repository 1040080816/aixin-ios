//
//  ZCZListFriendModel.h
//  hongbao
//
//  Created by admin on 2017/11/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZListFriendModel : NSObject

//avatarUrl = "/uploadFile/avatar/[2017-11-28-15-43-52]_0.39670239293453213.jpg";
//credit = 0;
//freezeMoney = 0;
//funMoney = "1002.8";
//id = 2;
//nickname = "\U5e05\U5e05";
//payPassword = "";
//phone = 15695650908;
//proxy = 1;
//roomCard = 0;
//rownum = 4;
//userId = 7;

@property (nonatomic,strong) NSString *avatarUrl;
@property (nonatomic,strong) NSString *credit;
@property (nonatomic,strong) NSString *freezeMoney;
@property (nonatomic,strong) NSString *funMoney;
@property (nonatomic,strong) NSString *id ;
@property (nonatomic,strong) NSString *nickname ;
@property (nonatomic,strong) NSString *payPassword;
@property (nonatomic,strong) NSString *phone ;
@property (nonatomic,strong) NSString *proxy ;
@property (nonatomic,strong) NSString *roomCard ;
@property (nonatomic,strong) NSString *rownum;
@property (nonatomic,strong) NSString *userId;

@end
