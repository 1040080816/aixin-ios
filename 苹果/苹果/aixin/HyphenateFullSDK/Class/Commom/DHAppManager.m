//
//  DHAppManager.m
//  dancingPartner
//
//  Created by Apple on 2018/11/7.
//  Copyright © 2018年 haoniu. All rights reserved.
//

#import "DHAppManager.h"

@implementation DHAppManager

+(instancetype)sharedInstance{
    static DHAppManager * appManager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        appManager=[[DHAppManager alloc]init];
        if ([MyTool getUserModel]) {
            appManager.currentUser = [MyTool getUserModel];
            appManager.chatUserInfoList = [NSMutableDictionary dictionary];
        }else{
            appManager.currentUser = nil;
        }
    });
    return appManager;
}

//user
//把用户信息保存
-(void)saveToUSERDEFAULT{
//    [[NSUserDefaults standardUserDefaults] setObject:[self.currentUser mj_keyValues] forKey:DHUserdefaultKey_CURRENTUSERINFO];
//    [[NSUserDefaults standardUserDefaults] setObject:self.currentUser.phone forKey:DHUserdefaultKey_LASTLOGINNAME];
//    [[NSUserDefaults standardUserDefaults] synchronize];
    [MyTool saveUserModel:dAppManager.currentUser];
    [MyTool saveLastLoginUserName:dAppManager.currentUser.phone];
    
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
    peopleModel.avatarUrl = dAppManager.currentUser.avatarUrl;
    peopleModel.userid = [NSString stringWithFormat:@"%@-aixin",dAppManager.currentUser.userid];
    peopleModel.nickname = dAppManager.currentUser.nickName;
    peopleModel.phone = [MyTool isNULL:dAppManager.currentUser.phone]?@"客服":dAppManager.currentUser.phone;
    peopleModel.proxy = dAppManager.currentUser.proxy;
    [MyTool savePeopleMsg:peopleModel AndHomeId:dAppManager.currentUser.userid];
}
//移除用户信息
-(void)deleteToUSERDEFAULT{
    self.currentUser = nil;
    [MyTool removeUserModel];
}
//更新登录时间
-(void)updateLoginTime{
    if (self.currentUser) {
//        [DHAPI GET:url_user_updateLogin Param:nil Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
//
//        } FailureBlock:^(NSError * _Nonnull error) {
//
//        }];
    }
}

//获取聊天用户数据
-(void)InitChatUserInfo{
    //FMDB存储
    NSArray * users = [MyTool getPeopleMsgArray];
    NSMutableArray * ids = [NSMutableArray array];
    for (NSDictionary * user in users) {
        if (![MyTool isObjectNULL:user[@"userid"]]) {
            [self.chatUserInfoList setObject:[ZCZPeopleHXModel mj_objectWithKeyValues:user] forKey:[NSString stringWithFormat:@"%@",user[@"userid"]]];
            //[ids addObject:[NSString stringWithFormat:@"%@",user[@"userid"]]];
        }
    }
//    __weak typeof(self) weakSelf = self;
//    [DHAPI GET:url_user_getUserInfoList Param:@{@"ids":[ids componentsJoinedByString:@","]} Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
//        DHResultModel * retmodel = [DHUserInfoModel dh_setModelByData:responseObject];
//        if (retmodel.retSuccess) {
//            for (DHUserInfoModel * u in retmodel.retData) {
//                NSDictionary * uDict = @{@"userId":[NSString stringWithFormat:@"%@",u.userId],@"nickName":[NSString stringWithFormat:@"%@",u.nickName],@"avatarUrl":[NSString stringWithFormat:@"%@",u.avatarUrl]};
//                [weakSelf.chatUserInfoList setObject:uDict forKey:[NSString stringWithFormat:@"%@",u.userId]];
//            }
//
//        }
//    } FailureBlock:^(NSError * _Nonnull error) {
//
//    }];
}


@end
