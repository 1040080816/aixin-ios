//
//  ZCZPeopleHXModel.h
//  hongbao
//
//  Created by admin on 2017/12/5.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZPeopleHXModel : NSObject

//avatarUrl = "/uploadFile/avatar/[2017-12-05-10-08-49]_0.19726923548782527.jpg";
//id = 43;
//nickname = "\U4f1a\U54586068";
//phone = 18056096068;
//proxy 11:客服

@property (nonatomic,copy) NSString * avatarUrl;
@property (nonatomic,copy) NSString * headImg;
@property (nonatomic,copy) NSString * userid;
@property (nonatomic,copy) NSString * nickname;
@property (nonatomic,copy) NSString * phone;
@property (nonatomic,copy) NSString * proxy;
@property (nonatomic,strong) NSNumber * sex;
@property (nonatomic,copy) NSString * area;
@property (nonatomic,copy) NSString * signature;
@property (nonatomic,copy) NSString * userType;

@end
