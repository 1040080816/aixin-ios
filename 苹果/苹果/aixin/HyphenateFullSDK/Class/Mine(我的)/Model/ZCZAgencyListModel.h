//
//  ZCZAgencyListModel.h
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZAgencyListModel : NSObject

//avatarUrl = "";
//createTime = "2017-12-22 15:25:28";
//description = "\Uff08\U7fa4\U4e3b\U514d\U6b7b\Uff09\U6263\U9664\U624b\U7eed\U8d39";
//id = 7205;
//money = "-0.7";
//nickname = "";
//objectId = 1545;
//objectType = 111;
//phone = "";
//proxyTwoUserId = 0;
//recomUserName = "";
//recomUserPhone = "";
//type = 1;
//userId = 43;

@property (nonatomic,copy) NSString * avatarUrl;
@property (nonatomic,copy) NSString * createTime;
@property (nonatomic,copy) NSString * desc;
@property (nonatomic,copy) NSString * id;
@property (nonatomic,copy) NSString * money;
@property (nonatomic,copy) NSString * nickname;
@property (nonatomic,copy) NSString * objectId;
@property (nonatomic,copy) NSString * objectType;
@property (nonatomic,copy) NSString * phone;
@property (nonatomic,copy) NSString * proxyTwoUserId;
@property (nonatomic,copy) NSString * recomUserName;
@property (nonatomic,copy) NSString * recomUserPhone ;
@property (nonatomic,copy) NSString * type;
@property (nonatomic,copy) NSString * headImg;
@property (nonatomic,copy) NSString * userId;


@end
