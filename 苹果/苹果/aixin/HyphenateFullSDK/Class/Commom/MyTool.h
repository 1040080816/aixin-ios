//
//  MyTool.h
//  danche
//
//  Created by luoping on 2017/1/5.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ZCZUserModel.h"
#import "ZCZHomeListModel.h"
#import "ZCZPeopleHXModel.h"
#import "ZCZApplyListModel.h"
#import "ZCZPlatformNoticeModel.h"
#import "ZCZSystemWordModel.h"

@interface MyTool : NSObject

#pragma -mark 字符串转化
//将JOSN格式字符串转换为Dictionary
+(NSString*)dictionaryToJson:(NSDictionary *)dic;
//根据Json字符串返回NSArray
+(NSArray *)ArrayWithJsonString:(NSString *)jsonString;
//将Dictionary格式字符串转换为JOSN
+(NSDictionary *)dictionaryWithJsonString:(NSString *)jsonString;

#pragma -mark UIColor 转UIImage
+ (UIImage*) createImageWithColor: (UIColor*) color;

#pragma -mark 沙盒操作

//用plist文件来保存数据
+(BOOL)createPlistFileToSaveArr:(NSArray *)arr;
+(NSArray *)getArrFromPlistFile;

//HomeMsg
+(BOOL)saveHomeMsg:(ZCZHomeListModel *)model AndHomeId:(NSString *)homeId;
+(ZCZHomeListModel *)getHomeMsgFromHomeId:(NSString *)homeId;
+(BOOL)removeHomeMsgFromHomeId:(NSString *)homeId;

#pragma mark - ApplyMsg
+(BOOL)saveApplyMsg:(ZCZApplyListModel *)model AndApplyId:(NSString *)applyId;
+(ZCZApplyListModel *)getApplyMsgFromApplyId:(NSString *)applyId;
+(BOOL)removeApplyMsgFromApplyId:(NSString *)applyId;

#pragma mark - 平台通知未读数
+(BOOL)savePlatformNoticeUnReadNumWithNum:(NSString *)num;
+(NSString *)getPlatformNoticeUnReadNum;

#pragma mark - 收到的未审核数
+(BOOL)saveAchieveUnAduitNumWithNum:(NSString *)num;
+(NSString *)getAchieveUnAduitNum;

#pragma mark - ZCZPlatformNoticeModel
+(BOOL)savePlatformNoticeMsg:(ZCZPlatformNoticeModel *)model AndPlatformNoticeId:(NSString *)platformNoticeId;

+(ZCZPlatformNoticeModel *)getPlatformNoticeMsgFromPlatformNoticeId:(NSString *)platformNoticeId;

+(BOOL)removePlatformNoticeMsgFromPlatformNoticeId:(NSString *)platformNotice;

//PeopleMsg
+(BOOL)savePeopleMsg:(ZCZPeopleHXModel *)model AndHomeId:(NSString *)peopleId;
+(ZCZPeopleHXModel *)getPeopleMsgFromHomeId:(NSString *)peopleId;
+(BOOL)removePeopleMsgFromHomeId:(NSString *)peopleId;
+(NSArray *)getPeopleMsgArray;

//Cookie
//+(BOOL)saveToken:(NSString *)Token;
+(NSString *)getToken;

#define mainObject_homePersonal_left @"Object_homePersonal_left"
#define mainObject_homePersonal_right @"Object_homePersonal_right"

#define mainObject_homeType @"Object_homeType"

/**元素的保存*/
+(BOOL)saveObject:(NSString *)object WithObjectValue:(NSString *)objectValue;
/**元素的获取*/
+(NSString *)getObjectValueWithObject:(NSString *)object;

//最后一次登录用户名
+(BOOL)saveLastLoginUserName:(NSString *)dic;
+(NSString *)getLastLoginUserName;

//系统限时词汇--时间
+(BOOL)saveAddHomeMessageIsEnableData:(NSMutableArray *)homeIdArr;
+(NSMutableArray *)getAddHomeMessageIsEnable;


//系统限时词汇--时间
+(BOOL)saveSystemWordWithTime:(NSString *)time;
+(NSString *)getSystemWordWithTime;

//系统限时词汇--长度
+(BOOL)saveSystemWordWithLength:(NSString *)length;
+(NSString *)getSystemWordWithLength;


//系统限时词汇--敏感词
+(BOOL)saveSystemWordWithWordArr:(NSArray *)wordArr;

+(NSArray *)getSystemWordWithWordArr;

//登录秘钥
+(BOOL)saveUserModel:(ZCZUserModel *)userModel;

+(ZCZUserModel *)getUserModel;

+(BOOL)removeUserModel;

//判断是非为空
+(BOOL)isNULL:(NSString *)inputStr;

+(BOOL)isObjectNULL:(id)object;

#pragma mark - 时间与当前时间比较 : < 当前时间 返回 YES, >= 当前时间 返回 NO

+(BOOL)compareCurrentTime:(NSString *)inputTime;

+(NSString *)timeIntervalSince1970Format:(NSInteger)interval;

//判断字符串是否为空
+ (BOOL)JudgeIsEmpty:(id)str;
//手机号码验证
+(BOOL) isValidateMobile:(NSString *)mobile;
/************验证是否只含有数字***********/
+(BOOL)isAllNumber:(NSString *)numStr;
//信息写入本地
+(void)SetInfoWith:(NSString *)key AndValue:(id)value;
// 读取信息
+(id)GetInfoWith:(NSString *)key;
//判断是否是大写字母
+(BOOL)IsBig:(NSString *)testString;
//判断是否有汉字
+(BOOL)IsHanZhi:(NSString *)testString;
//判断是否有非法字符
+(BOOL)IsillegalString:(NSString *)testString;
//判断是否有表情
+ (BOOL)isContainsTwoEmoji:(NSString *)string;
+(UIFont*)FONT:(int)size;
+(UIFont*)BOLD_FONT:(int)size;
+(NSDictionary *)DictionaryWithJsonString:(NSString *)jsonString;
//转换编码
+ (NSString *)replaceUnicode:(NSString *)unicodeStr;
+(NSString *)SecondToMinute:(NSInteger)second;
+(NSString *)MeterToKilometer:(NSInteger)meter;
+(void)loginHuanxin;
//获取字符串的宽度
+(float) widthForString:(NSString *)value fontSize:(float)fontSize andHeight:(float)height;
+(NSString*)arrayToJson:(NSArray *)arr;

+(NSArray *)ArrayWithJsonString:(NSString *)jsonString;

+(BOOL )isFirstLauch;
//银行卡检验
+ (BOOL)luhmCheck:(NSString *)bankNum;
//获取字符串的高度
+(float) heightForString:(NSString *)value fontSize:(float)fontSize andWidth:(float)width;


#pragma mark - 字符串转化
/**
 *  将JOSN格式字符串 转换为 Dictionary
 */
+(NSDictionary *)stringTransformationDictionaryByJsonString:(NSString *)jsonString;
/**
 *  根据Json字符串 转换为 NSArray
 */
+(NSArray *)stringTransformationArrayByJsonString:(NSString *)jsonString;
/**
 *  将Dictionary格式字符串转换为JOSN
 */
+(NSString*)dictionaryTransformationJsonStringByDictionary:(NSDictionary *)dic;
/**
 *  根据Dictionary字符串返回Json
 */
+(NSString*)arrayTransformationJsonStringByArray:(NSArray *)arr;
@end
