//
//  DHResultModel.m
//  sanguagongshe
//
//  Created by admin on 2017/7/27.
//  Copyright © 2017年 silence. All rights reserved.
//

#import "DHResultModel.h"

@implementation DHResultModel

//+ (NSDictionary *)objectClassInArray
//{
//    //集合-对象对应关系（用于类型是对象的变量）
//    return @{
//             @"dataString":@"NSString",
//             @"TestMClass":@"TestM",
////             @"dataArray":@"retArray",
////             @"dataDictionary":@"retDictionary",
//             };
//}

//+(void)initialize
//{
//    //key-value对应关系（用于属性名称不同）
//    [DHResultModel mj_setupReplacedKeyFromPropertyName:^NSDictionary *{
//        return @{
//                 @"retStatus":@"status",
//                 @"retMessage":@"msg"
//                 };
//    }];
//}

/**
 * 将返回数据转化成 DHResultModel 对象
 * 注：1.没有model类
 *    2.有model类,model类继承了DHResultModel,[self class]是model的类名称
 */
+(DHResultModel *)dh_setModelByData:(id)responseObject{
    Class cls = [[[self class] new] isMemberOfClass:[DHResultModel class]] ? nil : [self class];
    return [DHResultModel dh_setModelByData:responseObject withClass:cls];
}
+(DHResultModel *)dh_setModelByData:(id)responseObject withClass:(Class)classType{
    if (!responseObject) {
        NSLog(@"responseObject对象为空");
    }
    DHResultModel * retModel = [[DHResultModel alloc]init];
    NSMutableDictionary * retDictionary = [NSMutableDictionary dictionaryWithDictionary:responseObject];
    NSLog(@"==retDictionary:%@",retDictionary);
    //将data数据转化为NSString/NSDictionary/NSArray
    id object = [retDictionary objectForKey:@"data"];
    if ([object isKindOfClass:[NSString class]]) {
        //字符串
        retModel.retData = object;
    }else if ([object isKindOfClass:[NSDictionary class]]){
        //字典
        if (classType) {
            retModel.retData = [classType mj_objectWithKeyValues:object];
        }else{
            retModel.retData = object;
        }
    }else if ([object isKindOfClass:[NSArray class]]){
        //数组
        if (classType) {
            retModel.retData = [classType mj_objectArrayWithKeyValuesArray:object];
        }else{
            retModel.retData = object;
        }
    }else if ([object isEqual:[NSNull null]] || [object isKindOfClass:[NSNull class]] || object == nil) {
        //空
        retModel.retData = nil;
    }else{
        //字符串
        retModel.retData = object;
    }
    retModel.retMsg = [retDictionary objectForKey:@"message"];
    retModel.retCode = [[retDictionary objectForKey:@"code"] integerValue];
    if (retModel.retCode == 200) {
        retModel.retSuccess = YES;
    }
    return retModel;
}

@end

@implementation DHUserInfoModel


+(void)initialize
{
    //key-value对应关系（用于属性名称不同）
    [DHUserInfoModel mj_setupReplacedKeyFromPropertyName:^NSDictionary *{
        return @{
                 @"userId":@"id",
                 @"userFollowId":@"userid"
                 };
    }];
}

//把用户信息保存
-(void)saveToUSERDEFAULT{
//    [[NSUserDefaults standardUserDefaults] setObject:[self mj_keyValues] forKey:DHUserdefaultKey_CURRENTUSERINFO];
//    [[NSUserDefaults standardUserDefaults] setObject:self.mobile forKey:DHUserdefaultKey_LASTLOGINNAME];
    [[NSUserDefaults standardUserDefaults] synchronize];
}
//移除用户信息
-(void)deleteToUSERDEFAULT{
//    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:DHUserdefaultKey_CURRENTUSERINFO];
    [[NSUserDefaults standardUserDefaults] synchronize];
}
/**
 * 当前用户信息
 */
//+(DHUserInfoModel *)getCurrentUserInfo{
//    NSDictionary * dic = [[NSUserDefaults standardUserDefaults] objectForKey:DHUserdefaultKey_CURRENTUSERINFO];
//    if (dic == nil) {
//        return nil;
//    }
//    return [DHUserInfoModel mj_objectWithKeyValues:dic];
//}
/**
 * 当前用户id
 */
-(NSString *)getMobileString{
    if (self.mobile) {
        return [NSString stringWithFormat:@"%@",self.mobile];
    }
    return nil;
}
/**
 * 当前用户邮箱
 */
-(NSString *)getTokenString{
    if (self.token) {
        return [NSString stringWithFormat:@"%@",self.token];
    }
    return nil;
}
/**
 * 当前认证状态
 */
-(NSString *)getNicknameString{
    if (self.nickname) {
        return [NSString stringWithFormat:@"%@",self.nickname];
    }
    return nil;
}
/**
 * 当前用户id
 */
-(NSString *)getUserIDString{
    if (self.userId) {
        return [NSString stringWithFormat:@"%@",self.userId];
    }
    return nil;
}


-(NSString *)getNickNameLB{
    NSString * usernickname = @"";
//    if (self.isOrg == DHAuthStateCode_Success) {
//        usernickname = [NSString stringWithFormat:@"%@",self.orgName];
//    }else if (self.isDancer == DHAuthStateCode_Success){
//        usernickname = [NSString stringWithFormat:@"%@",self.realName];
//    }else if (self.nickName && self.nickName.length > 0) {
//        usernickname = [NSString stringWithFormat:@"%@",self.nickName];
//    }else{
//        usernickname = [NSString stringWithFormat:@"游客%@",[[NSString stringWithFormat:@"%@",self.phone] substringFromIndex:7]];
//    }
    if (self.nickname && self.nickname.length > 0) {
        usernickname = [NSString stringWithFormat:@"%@",self.nickname];
    }else if (self.mobile && self.mobile.length > 0) {
        usernickname = [[NSString stringWithFormat:@"%@",self.mobile] stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
    }
    return usernickname;
}


@end


@implementation DHObjectListModel



@end

@implementation DHCommonModel



@end
