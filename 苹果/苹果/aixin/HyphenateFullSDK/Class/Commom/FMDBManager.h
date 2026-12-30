//
//  FMDBManager.h
//  dancingPartner
//
//  Created by Apple on 2018/9/17.
//  Copyright © 2018年 haoniu. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FMDB.h"

@interface FMDBManager : NSObject

@property (nonatomic,strong) FMDatabase * fmDataBase;
+(instancetype)sharedFMDBManager;
/**
 * 创建表、增、删、改
 */
+(BOOL)updateSQL:(NSString *)sqlString;
/**
 * 查询
 */
+(NSMutableArray *)querySQL:(NSString *)sqlString WithClass:(Class)cls;


#pragma mark - 用户
+(NSArray *)queryUsers;
+(NSDictionary *)queryUsersById:(NSString *)userId;
+(BOOL)updateUsersId:(NSString *)userId withNickName:(NSString *)nickName withAvatarUrl:(NSString *)avatarUrl withPhone:(NSString *)phone withProxy:(NSString *)proxy;
@end
