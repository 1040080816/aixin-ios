//
//  DHAppManager.h
//  dancingPartner
//
//  Created by Apple on 2018/11/7.
//  Copyright © 2018年 haoniu. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#define dAppManager [DHAppManager sharedInstance]

@interface DHAppManager : NSObject

+(instancetype)sharedInstance;

@property (nonatomic,strong) ZCZUserModel * currentUser;
//把用户信息保存
-(void)saveToUSERDEFAULT;
//移除用户信息
-(void)deleteToUSERDEFAULT;
//更新登录时间
-(void)updateLoginTime;

//配置
@property (nonatomic,strong) DHCommonModel * commonModel;


//定位数据
@property (nonatomic,assign) CGFloat lat;//经度
@property (nonatomic,assign) CGFloat lng;//纬度


//聊天数据
-(void)InitChatUserInfo;
@property (nonatomic,strong) NSMutableDictionary * chatUserInfoList;


@end

NS_ASSUME_NONNULL_END
