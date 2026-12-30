//
//  FMDBManager.m
//  dancingPartner
//
//  Created by Apple on 2018/9/17.
//  Copyright © 2018年 haoniu. All rights reserved.
//

#import "FMDBManager.h"

static FMDBManager * fmdbManager;
@implementation FMDBManager

+(instancetype)sharedFMDBManager{
    if (!fmdbManager) {
        fmdbManager = [[FMDBManager alloc]init];
        NSString *docuPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
        NSString *dbPath = [docuPath stringByAppendingPathComponent:@"feiyu.db"];
        //2.创建对应路径下数据库
        fmdbManager.fmDataBase = [FMDatabase databaseWithPath:dbPath];
        NSLog(@"FMDBManager 初始化创建数据库 %@",dbPath);
        [fmdbManager initTable];
    }
    return fmdbManager;
}

-(void)initTable{
    if ([fmdbManager openDB]) {
        if (![self.fmDataBase tableExists:@"users"]) {
            BOOL result = [fmdbManager.fmDataBase executeUpdate:@"create table if not exists users(userid text primary key, nickname text, avatarUrl text, phone text, proxy text)"];
            NSLog(@"FMDBManager 已初始化Users :%d",result);
        }
//        if (![self.fmDataBase tableExists:@"users"]) {
//            BOOL result = [fmdbManager.fmDataBase executeUpdate:@"create table if not exists videos(videoId text primary key, url text, avatarUrl text)"];
//            NSLog(@"FMDBManager 已初始化Users :%d",result);
//        }
//        if (![self.fmDataBase tableExists:@"users"]) {
//            BOOL result = [fmdbManager.fmDataBase executeUpdate:@"create table if not exists users(userId text primary key, nickName text, avatarUrl text)"];
//            NSLog(@"FMDBManager 已初始化Users :%d",result);
//        }
        [fmdbManager closeDB];
    }
}

-(BOOL)openDB{
    //3.在数据库中进行增删改查操作时，需要判断数据库是否open，如果open失败，可能是权限或者资源不足，数据库操作完成通常使用close关闭数据库
    [self.fmDataBase open];
    if (![self.fmDataBase open]) {
        NSLog(@"db open fail");
        return NO;
    }
    return YES;
}

-(void)closeDB{
    [self.fmDataBase close];
}
/**
 * 创建表、增、删、改
 */
+(BOOL)updateSQL:(NSString *)sqlString{
    if ([fmdbManager openDB]) {
        BOOL result = [fmdbManager.fmDataBase executeUpdate:sqlString];
        [fmdbManager closeDB];
        if (result) {
            return YES;
        }
    }
    [fmdbManager closeDB];
    return NO;
}
/**
 * 查询
 */
+(NSMutableArray *)querySQL:(NSString *)sqlString WithClass:(Class)cls{
    NSArray * cols;
    if ([fmdbManager openDB]) {
        FMResultSet *result = [fmdbManager.fmDataBase executeQuery:sqlString];
        NSMutableArray *arr = [NSMutableArray array];
        while ([result next]) {
            NSMutableDictionary * m = [[NSMutableDictionary alloc]init];
            for (NSString * col in cols) {
                NSString * p = [result stringForColumn:col];
                [m setObject:p forKey:col];
            }
            id c = [cls mj_objectWithKeyValues:m];
            [arr addObject:c];
        }
        [fmdbManager closeDB];
        return arr;
    }
    return nil;
}

+(NSArray *)queryUsers{
    if ([fmdbManager openDB]) {
        FMResultSet *result = [fmdbManager.fmDataBase executeQuery:@"select * from users"];
        NSMutableArray *arr = [NSMutableArray array];
        while ([result next]) {
            NSMutableDictionary * m = [[NSMutableDictionary alloc]init];
            NSString * userid = [result stringForColumn:@"userid"];
            [m setObject:userid forKey:@"userid"];
            NSString * nickname = [result stringForColumn:@"nickname"];
            [m setObject:nickname forKey:@"nickname"];
            NSString * avatarUrl = [result stringForColumn:@"avatarUrl"];
            [m setObject:avatarUrl forKey:@"avatarUrl"];
            NSString * phone = [result stringForColumn:@"phone"];
            [m setObject:phone forKey:@"phone"];
            NSString * proxy = [result stringForColumn:@"proxy"];
            [m setObject:proxy forKey:@"proxy"];
            [arr addObject:m];
            NSLog(@"=====queryUsers:%@",m);
        }
        [fmdbManager closeDB];
        return arr;
    }
    return nil;
}
+(NSDictionary *)queryUsersById:(NSString *)userId{
    if ([fmdbManager openDB]) {
        FMResultSet *result = [fmdbManager.fmDataBase executeQuery:[NSString stringWithFormat:@"select * from users where userId = '%@'",userId]];
        NSMutableDictionary * m = [[NSMutableDictionary alloc]init];
        while ([result next]) {
            NSString * userid = [result stringForColumn:@"userid"];
            [m setObject:userid forKey:@"userid"];
            NSString * nickname = [result stringForColumn:@"nickname"];
            [m setObject:nickname forKey:@"nickname"];
            NSString * avatarUrl = [result stringForColumn:@"avatarUrl"];
            [m setObject:avatarUrl forKey:@"avatarUrl"];
            NSString * phone = [result stringForColumn:@"phone"];
            [m setObject:phone forKey:@"phone"];
            NSString * proxy = [result stringForColumn:@"proxy"];
            [m setObject:proxy forKey:@"proxy"];
            break;
        }
        [fmdbManager closeDB];
        return m;
    }
    return nil;
}
+(BOOL)updateUsersId:(NSString *)userId withNickName:(NSString *)nickName withAvatarUrl:(NSString *)avatarUrl withPhone:(NSString *)phone withProxy:(NSString *)proxy{
    if ([MyTool isObjectNULL:userId]) {
        return NO;
    }
    NSMutableDictionary * muDict = [NSMutableDictionary dictionaryWithObjectsAndKeys:[NSString stringWithFormat:@"%@",userId],@"userid", nil];
    if (nickName) {
        [muDict setObject:nickName forKey:@"nickname"];
    }
    if (avatarUrl) {
        [muDict setObject:avatarUrl forKey:@"avatarUrl"];
    }
    if (phone) {
        [muDict setObject:phone forKey:@"phone"];
    }
    if (proxy) {
        [muDict setObject:proxy forKey:@"proxy"];
    }
    [dAppManager.chatUserInfoList setObject:muDict forKey:[NSString stringWithFormat:@"%@",userId]];
    if ([fmdbManager openDB]) {
        BOOL result = [fmdbManager.fmDataBase executeUpdate:[NSString stringWithFormat:@"INSERT or replace INTO users (userid,nickname,avatarUrl,phone,proxy) VALUES ('%@','%@','%@','%@','%@')",userId,nickName,avatarUrl,phone,proxy]];
        [fmdbManager closeDB];
        if (result) {
            return YES;
        }
    }
    return NO;
}

@end
