//
//  ZCZTransferMoneyModel.h
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZTransferMoneyModel : NSObject

//avatarUrl = "/uploadFile/avatar/[2017-12-20-09-51-56]_0.9244483443914274.png";
//createTime = "2017-12-25 17:25:19";
//friendAvatarUrl = "/uploadFile/avatar/[2017-12-05-09-57-32]_0.8802187206865741.png";
//friendName = "\U4f1a\U54586067";
//friendUserId = 44;
//gatherMoney = 10;
//id = 54;
//money = 10;
//proxyOne = 7;
//userId = 43;
//userName = "\U4f1a\U54586068";
//withdrawCash = 0;
//withdrawCashOne = 0;
//withdrawCashSys = 0;

@property (nonatomic,copy) NSString * avatarUrl ;
@property (nonatomic,copy) NSString * createTime;
@property (nonatomic,copy) NSString * friendAvatarUrl;
@property (nonatomic,copy) NSString * friendName ;
@property (nonatomic,copy) NSString * friendUserId ;
@property (nonatomic,copy) NSString * gatherMoney ;
@property (nonatomic,copy) NSString * id;
@property (nonatomic,copy) NSString * money ;
@property (nonatomic,copy) NSString * proxyOne;
@property (nonatomic,copy) NSString * userId ;
@property (nonatomic,copy) NSString * userName ;
@property (nonatomic,copy) NSString * withdrawCash ;
@property (nonatomic,copy) NSString * withdrawCashOne;
@property (nonatomic,copy) NSString * withdrawCashSys;

@end
