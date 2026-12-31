//
//  MyTool.m
//  danche
//
//  Created by luoping on 2017/1/5.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "MyTool.h"
#import <objc/runtime.h>
#import "MyAPI.h"

#define userListDataPath [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject] stringByAppendingPathComponent:@"Archiver_userList.json"]

@implementation MyTool

#pragma -mark UIColor 转UIImage
+ (UIImage*) createImageWithColor: (UIColor*) color
{
    CGRect rect=CGRectMake(0,0, 1, 1);
    UIGraphicsBeginImageContext(rect.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(context, [color CGColor]);
    CGContextFillRect(context, rect);
    UIImage *theImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return theImage;
}

#pragma mark - 保存所有的房间
+(BOOL)createPlistFileToSaveArr:(NSArray *)arr{
    NSArray *path = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsPath = [path objectAtIndex:0];
    NSString *plistPath = [documentsPath stringByAppendingPathComponent:@"homeIdList.plist"];
    NSLog(@"-------plistPath = %@",plistPath);
    if (plistPath) {
        [[NSUserDefaults standardUserDefaults] setObject:plistPath forKey:@"homeIdList.plist"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    BOOL ifSave = [arr writeToFile:plistPath atomically:YES];
    if (ifSave) {   //保存成功
         return YES;
    }else{
        return NO;
    }
}

+(NSArray *)getArrFromPlistFile{
    NSString * filePatch= [[NSUserDefaults standardUserDefaults] objectForKey:@"homeIdList.plist"];
    NSMutableArray *arr = [[NSMutableArray alloc] initWithContentsOfFile:filePatch];
    return arr;
}

#pragma mark - HomeMsg
+(BOOL)saveHomeMsg:(ZCZHomeListModel *)model AndHomeId:(NSString *)homeId{
    [[NSUserDefaults standardUserDefaults] setObject:[model mj_keyValues] forKey:homeId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(ZCZHomeListModel *)getHomeMsgFromHomeId:(NSString *)homeId{
    if ([self isNULL:homeId]) {
        NSLog(@"--------homeId为空----------");
        return [ZCZHomeListModel new];
    }
    ZCZHomeListModel * model = [[NSUserDefaults standardUserDefaults] objectForKey:homeId];
    return model;
}

+(BOOL)removeHomeMsgFromHomeId:(NSString *)homeId{
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:homeId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

#pragma mark - ApplyMsg
+(BOOL)saveApplyMsg:(ZCZApplyListModel *)model AndApplyId:(NSString *)applyId{
    [[NSUserDefaults standardUserDefaults] setObject:[model mj_keyValues] forKey:applyId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(ZCZApplyListModel *)getApplyMsgFromApplyId:(NSString *)applyId{
    if ([self isNULL:applyId]) {
        NSLog(@"--------homeId为空----------");
        return [ZCZApplyListModel new];
    }
    ZCZApplyListModel * model = [[NSUserDefaults standardUserDefaults] objectForKey:applyId];
    return model;
}

+(BOOL)removeApplyMsgFromApplyId:(NSString *)applyId{
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:applyId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

#pragma mark - 平台通知未读数
+(BOOL)savePlatformNoticeUnReadNumWithNum:(NSString *)num{
    [[NSUserDefaults standardUserDefaults] setObject:num forKey:@"PlatformNotic_UnReadNum"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(NSString *)getPlatformNoticeUnReadNum{
    NSString * num = [[NSUserDefaults standardUserDefaults] objectForKey:@"PlatformNotic_UnReadNum"];
    return num;
}

#pragma mark - 收到的未审核数
+(BOOL)saveAchieveUnAduitNumWithNum:(NSString *)num{
    [[NSUserDefaults standardUserDefaults] setObject:num forKey:@"Achieve_UnAduitNum"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(NSString *)getAchieveUnAduitNum{
    NSString * num = [[NSUserDefaults standardUserDefaults] objectForKey:@"Achieve_UnAduitNum"];
    return num;
}

#pragma mark - ZCZPlatformNoticeModel

+(BOOL)savePlatformNoticeMsg:(ZCZPlatformNoticeModel *)model AndPlatformNoticeId:(NSString *)platformNoticeId{
    [[NSUserDefaults standardUserDefaults] setObject:[model mj_keyValues] forKey:platformNoticeId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(ZCZPlatformNoticeModel *)getPlatformNoticeMsgFromPlatformNoticeId:(NSString *)platformNoticeId{
    if ([self isNULL:platformNoticeId]) {
        NSLog(@"--------homeId为空----------");
        return [ZCZPlatformNoticeModel new];
    }
    ZCZPlatformNoticeModel * model = [[NSUserDefaults standardUserDefaults] objectForKey:platformNoticeId];
    return model;
}

+(BOOL)removePlatformNoticeMsgFromPlatformNoticeId:(NSString *)platformNotice{
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:platformNotice];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

#pragma mark - PeopleMsg
+(BOOL)savePeopleMsg:(ZCZPeopleHXModel *)model AndHomeId:(NSString *)peopleId{
    peopleId = [NSString stringWithFormat:@"peopleId:%@",peopleId];
    [[NSUserDefaults standardUserDefaults] setObject:[model mj_keyValues] forKey:peopleId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    if (model.userid) {
        [dAppManager.chatUserInfoList setObject:model forKey:[NSString stringWithFormat:@"%@",model.userid]];
        //重新归档
        [NSKeyedArchiver archiveRootObject:[ZCZPeopleHXModel mj_keyValuesArrayWithObjectArray:dAppManager.chatUserInfoList.allValues] toFile:userListDataPath];
    }
    
    return YES;
}

+(ZCZPeopleHXModel *)getPeopleMsgFromHomeId:(NSString *)peopleId{
     peopleId = [NSString stringWithFormat:@"peopleId:%@",peopleId];
    if ([self isNULL:peopleId]) {
        NSLog(@"--------homeId为空----------");
        return [ZCZPeopleHXModel new];
    }
    ZCZPeopleHXModel * model = [[NSUserDefaults standardUserDefaults] objectForKey:peopleId];
    return model;
}

+(BOOL)removePeopleMsgFromHomeId:(NSString *)peopleId{
    peopleId = [NSString stringWithFormat:@"peopleId:%@",peopleId];
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:peopleId];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    [dAppManager.chatUserInfoList removeObjectForKey:[NSString stringWithFormat:@"%@",peopleId]];
    //重新归档
    [NSKeyedArchiver archiveRootObject:[ZCZPeopleHXModel mj_keyValuesArrayWithObjectArray:dAppManager.chatUserInfoList.allValues] toFile:userListDataPath];
    
    return YES;
}
+(NSArray *)getPeopleMsgArray{
    return [NSKeyedUnarchiver unarchiveObjectWithFile:userListDataPath];
}


////Cookie
//+(BOOL)saveToken:(NSString *)Token{
//    [[NSUserDefaults standardUserDefaults] setObject:Token forKey:@"Token"];
//    [[NSUserDefaults standardUserDefaults] synchronize];
//    return YES;
//}
+(NSString *)getToken{
    return dAppManager.currentUser.token;
}

/**元素的保存*/
+(BOOL)saveObject:(NSString *)object WithObjectValue:(NSString *)objectValue{
    [[NSUserDefaults standardUserDefaults] setObject:objectValue forKey:object];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}
/**元素的获取*/
+(NSString *)getObjectValueWithObject:(NSString *)object{
    NSString * objectValue = [[NSUserDefaults standardUserDefaults] objectForKey:object];
    return objectValue;
}

//最后一次登录名
+(BOOL)saveLastLoginUserName:(NSString *)dic{
    [[NSUserDefaults standardUserDefaults] setObject:dic forKey:@"LastLoginUserName"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}
+(NSString *)getLastLoginUserName{
    NSString * dic = [[NSUserDefaults standardUserDefaults] objectForKey:@"LastLoginUserName"];
    return dic;
}


//系统限时词汇--时间
+(BOOL)saveAddHomeMessageIsEnableData:(NSMutableArray *)homeIdArr{
    [[NSUserDefaults standardUserDefaults] setObject:homeIdArr forKey:@"homeMessageIsEnable"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(NSMutableArray *)getAddHomeMessageIsEnable{
    NSMutableArray * homeIdArr = [[NSUserDefaults standardUserDefaults] objectForKey:@"homeMessageIsEnable"];
    if ([MyTool isObjectNULL:homeIdArr]) {
        return [NSMutableArray array];
    }
    
    return [homeIdArr copy];
}

//系统限时词汇--时间
+(BOOL)saveSystemWordWithTime:(NSString *)time{
    [[NSUserDefaults standardUserDefaults] setObject:time forKey:@"systemWordWithTime"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(NSString *)getSystemWordWithTime{
    NSString * dic = [[NSUserDefaults standardUserDefaults] objectForKey:@"systemWordWithTime"];
    return dic;
}

//系统限时词汇--长度
+(BOOL)saveSystemWordWithLength:(NSString *)length{
    [[NSUserDefaults standardUserDefaults] setObject:length forKey:@"systemWordWithLength"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(NSString *)getSystemWordWithLength{
    NSString * length = [[NSUserDefaults standardUserDefaults] objectForKey:@"systemWordWithLength"];
    return length;
}


//系统限时词汇--敏感词
+(BOOL)saveSystemWordWithWordArr:(NSArray *)wordArr{
    [[NSUserDefaults standardUserDefaults] setObject:wordArr forKey:@"systemWordWithWordArr"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(NSArray *)getSystemWordWithWordArr{
    NSArray * dic = [[NSUserDefaults standardUserDefaults] objectForKey:@"systemWordWithWordArr"];
    return dic;
}


//用户信息
+(BOOL)saveUserModel:(ZCZUserModel *)userModel{
    [[NSUserDefaults standardUserDefaults] setObject:[userModel mj_keyValues] forKey:@"UserModel"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}

+(ZCZUserModel *)getUserModel{
    NSDictionary * userDict = [[NSUserDefaults standardUserDefaults] objectForKey:@"UserModel"];
    ZCZUserModel * UserModel = [ZCZUserModel mj_objectWithKeyValues:userDict];
    return UserModel;
}

+(BOOL)removeUserModel{
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:@"UserModel"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    return YES;
}





#pragma -mark 判断字符串是否是空
+(BOOL)isNULL:(NSString *)inputStr{
    NSLog(@"%@",inputStr);
    
    if (inputStr.length == 0 || [inputStr isEqualToString:@"<null>"]  || [inputStr isEqualToString:@"null"]  || [inputStr isEqualToString:@"(null)"]) {
        
        return 1;
    }else{
        
        return 0;
    }
}
#pragma -mark 判断对象是否是空
+(BOOL)isObjectNULL:(id)object{
    if ([object isEqual:[NSNull null]] || [object isKindOfClass:[NSNull class]] || object == nil) {
        return YES;
    }
    return NO;
}

#pragma mark - 时间与当前时间比较 : < 当前时间 返回 YES, >= 当前时间 返回 NO

+(BOOL)compareCurrentTime:(NSString *)inputTime{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    
    inputTime = [NSString stringWithFormat:@"%@",[inputTime componentsSeparatedByString:@" "][0]];
    
    NSDate *date = [dateFormatter dateFromString:inputTime];
    
    NSString *dateTime=[dateFormatter stringFromDate:[NSDate date]];
    NSDate *currentDate = [dateFormatter dateFromString:dateTime];
    NSLog(@"---------- currentDate == %@",currentDate);
    NSComparisonResult result = [currentDate compare:date];
    
    if (result == NSOrderedDescending) {
        //NSLog(@"Date1  is in the future");
        return YES;
    }
    else if (result == NSOrderedAscending){
        //NSLog(@"Date1 is in the past");
        return NO;
    }
    //NSLog(@"Both dates are the same");
    return NO;
}
+(NSString *)timeIntervalSince1970Format:(NSInteger)interval{
    NSDate * timeDate = [NSDate dateWithTimeIntervalSince1970:interval];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateStyle:NSDateFormatterFullStyle];
    [dateFormatter setTimeStyle:NSDateFormatterFullStyle];
    [dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    return [dateFormatter stringFromDate:timeDate];
}

#pragma mark 判断字符串是否为空
+ (BOOL)JudgeIsEmpty:(id)str{
    
    
    if(!str||[str isKindOfClass:[NSNull class]]){
        return TRUE;
    }
    if([str isKindOfClass:[NSString class]]){
        if(!((NSString *)str).length){
            return TRUE;
        }
        if(![[(NSString *)str stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] length]){
            return TRUE;
        }
        return FALSE;
    }
    
    if([str isKindOfClass:[NSDictionary class]]){
        if(!((NSDictionary *)str).count){
            return TRUE;
        }
        return FALSE;
        
    }
    
    if([str isKindOfClass:[NSArray class]]){
        if(!((NSArray *)str).count){
            return TRUE;
        }
        return FALSE;
    }
    
    return FALSE;
}

//手机号码验证
+(BOOL) isValidateMobile:(NSString *)mobile
{
    //手机号以13， 15，18开头，八个 \d 数字字符
    NSString *phoneRegex = @"^((13[0-9])|(14[0-9])|(15[^4,\\D])|(18[0,0-9])|(17[0-9]))\\d{8}$";
    NSPredicate *phoneTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@",phoneRegex];
    return [phoneTest evaluateWithObject:mobile];
}

//验证是否只含有数字
+(BOOL)isAllNumber:(NSString *)numStr{
    
    NSString * numRegex = @"^[0-9]*$"; // 验证是否只是数字
    NSPredicate *numTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", numRegex];
    return [numTest evaluateWithObject:numStr];
}
//信息写入本地
+(void)SetInfoWith:(NSString *)key AndValue:(NSString*)value{
     NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setObject:value forKey:key];
    [userDefaults synchronize];
    
}
//判断是否只有大写字母
+(BOOL)IsBig:(NSString *)testString{
   
    NSInteger alength = [testString length];
    
    for (int i = 0; i<alength; i++) {
        char commitChar = [testString characterAtIndex:i];
        NSString *temp = [testString substringWithRange:NSMakeRange(i,1)];
        const char *u8Temp = [temp UTF8String];
        if (3==strlen(u8Temp)){
            
            NSLog(@"字符串中含有中文");
        }else if((commitChar>64)&&(commitChar<91)){
            
            NSLog(@"字符串中含有大写英文字母");
             return YES;
            break;
        }else if((commitChar>96)&&(commitChar<123)){
            
            NSLog(@"字符串中含有小写英文字母");
           
        }else if((commitChar>47)&&(commitChar<58)){
            
            NSLog(@"字符串中含有数字");
        }else{
            
            NSLog(@"字符串中含有非法字符");
        }
    }
    return NO;
}
+(BOOL)IsHanZhi:(NSString *)testString{
    NSInteger alength = [testString length];
    
    for (int i = 0; i<alength; i++) {
        char commitChar = [testString characterAtIndex:i];
        NSString *temp = [testString substringWithRange:NSMakeRange(i,1)];
        const char *u8Temp = [temp UTF8String];
        if (3==strlen(u8Temp)){
            return YES;
            NSLog(@"字符串中含有中文");
        }else if((commitChar>64)&&(commitChar<91)){
            
            NSLog(@"字符串中含有大写英文字母");
            
            break;
        }else if((commitChar>96)&&(commitChar<123)){
            
            NSLog(@"字符串中含有小写英文字母");
            
        }else if((commitChar>47)&&(commitChar<58)){
            
            NSLog(@"字符串中含有数字");
        }else{
            
            NSLog(@"字符串中含有非法字符");
        }
    }
    return NO;

}
+(BOOL)IsillegalString:(NSString *)testString{
    NSInteger alength = [testString length];
    
    for (int i = 0; i<alength; i++) {
        char commitChar = [testString characterAtIndex:i];
        NSString *temp = [testString substringWithRange:NSMakeRange(i,1)];
        const char *u8Temp = [temp UTF8String];
        if (3==strlen(u8Temp)){
           
            NSLog(@"字符串中含有中文");
        }else if((commitChar>64)&&(commitChar<91)){
            
            NSLog(@"字符串中含有大写英文字母");
            
            break;
        }else if((commitChar>96)&&(commitChar<123)){
            
            NSLog(@"字符串中含有小写英文字母");
            
        }else if((commitChar>47)&&(commitChar<58)){
            
            NSLog(@"字符串中含有数字");
        }else{
            
            NSLog(@"字符串中含有非法字符");
             return YES;
        }
    }
    return NO;
    
}
+ (BOOL)isContainsTwoEmoji:(NSString *)string
{
    __block BOOL isEomji = NO;
    [string enumerateSubstringsInRange:NSMakeRange(0, [string length]) options:NSStringEnumerationByComposedCharacterSequences usingBlock:
     ^(NSString *substring, NSRange substringRange, NSRange enclosingRange, BOOL *stop) {
         const unichar hs = [substring characterAtIndex:0];
         //         NSLog(@"hs++++++++%04x",hs);
         if (0xd800 <= hs && hs <= 0xdbff) {
             if (substring.length > 1) {
                 const unichar ls = [substring characterAtIndex:1];
                 const int uc = ((hs - 0xd800) * 0x400) + (ls - 0xdc00) + 0x10000;
                 if (0x1d000 <= uc && uc <= 0x1f77f)
                 {
                     isEomji = YES;
                 }
                 //                 NSLog(@"uc++++++++%04x",uc);
             }
         } else if (substring.length > 1) {
             const unichar ls = [substring characterAtIndex:1];
             if (ls == 0x20e3|| ls ==0xfe0f) {
                 isEomji = YES;
             }
             //             NSLog(@"ls++++++++%04x",ls);
         } else {
             if (0x2100 <= hs && hs <= 0x27ff && hs != 0x263b) {
                 isEomji = YES;
             } else if (0x2B05 <= hs && hs <= 0x2b07) {
                 isEomji = YES;
             } else if (0x2934 <= hs && hs <= 0x2935) {
                 isEomji = YES;
             } else if (0x3297 <= hs && hs <= 0x3299) {
                 isEomji = YES;
             } else if (hs == 0xa9 || hs == 0xae || hs == 0x303d || hs == 0x3030 || hs == 0x2b55 || hs == 0x2b1c || hs == 0x2b1b || hs == 0x2b50|| hs == 0x231a ) {
                 isEomji = YES;
             }
         }
         
     }];
    return isEomji;
}

// 读取信息
+(NSString *)GetInfoWith:(NSString *)key{
    NSUserDefaults *userDefaultes = [NSUserDefaults standardUserDefaults];
    NSString *str = (NSString *)[userDefaultes objectForKey:key];
    return str;
}
+(UIFont*)FONT:(int)size{
    CGFloat height = [UIScreen mainScreen].bounds.size.height;
    CGFloat width = [UIScreen mainScreen].bounds.size.width;
    CGFloat s = size;
    if (height <= 480.0) {
        s = size - 4;
    } else if (height <= 568.0) {
        s = size - 3;
    } else if (width <= 375.0) {
        s = size;
    } else if (width <= 414.0) {
        s = size + 1;
    } else {
        s = size * MIN(width / 390.0, 1.12);
    }
    UIFont *font = [UIFont systemFontOfSize:s];
    if (@available(iOS 11.0, *)) {
        return [[UIFontMetrics defaultMetrics] scaledFontForFont:font maximumPointSize:font.pointSize * 1.3];
    }
    return font;
}
+(UIFont*)BOLD_FONT:(int)size{
    CGFloat height = [UIScreen mainScreen].bounds.size.height;
    CGFloat width = [UIScreen mainScreen].bounds.size.width;
    CGFloat s = size;
    if (height <= 480.0) {
        s = size - 4;
    } else if (height <= 568.0) {
        s = size - 3;
    } else if (width <= 375.0) {
        s = size;
    } else if (width <= 414.0) {
        s = size + 1;
    } else {
        s = size * MIN(width / 390.0, 1.12);
    }
    UIFont *font = [UIFont boldSystemFontOfSize:s];
    if (@available(iOS 11.0, *)) {
        return [[UIFontMetrics defaultMetrics] scaledFontForFont:font maximumPointSize:font.pointSize * 1.3];
    }
    return font;
}
//将json字符串转化为数组
+(NSArray *)ArrayWithJsonString:(NSString *)jsonString {
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSArray *arr = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
    if(err) {
        NSLog(@"json解析失败：%@",err);
        return nil;
    }
    return arr;
}
+(NSDictionary *)DictionaryWithJsonString:(NSString *)jsonString {
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *arr = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
    if(err) {
        NSLog(@"json解析失败：%@",err);
        return nil;
    }
    return arr;
}
//Unicode转中文
+ (NSString *)replaceUnicode:(NSString *)unicodeStr {
    NSString *tempStr1 = [unicodeStr stringByReplacingOccurrencesOfString:@"\\u" withString:@"\\U"];
    NSString *tempStr2 = [tempStr1 stringByReplacingOccurrencesOfString:@"\"" withString:@"\\\""];
    NSString *tempStr3 = [[@"\"" stringByAppendingString:tempStr2] stringByAppendingString:@"\""];
    NSData *tempData = [unicodeStr dataUsingEncoding:NSUTF8StringEncoding];
    NSString* returnStr = [NSPropertyListSerialization propertyListFromData:tempData
                                                           mutabilityOption:NSPropertyListImmutable
                                                                     format:NULL
                                                           errorDescription:NULL];
    
    return [returnStr stringByReplacingOccurrencesOfString:@"\\r\\n" withString:@"\n"];
}
//将秒转化为分钟
+(NSString *)SecondToMinute:(NSInteger)second{
    NSInteger minute = second/60;
    NSInteger sec = second%60;
    return [NSString stringWithFormat:@"%ld分%ld秒",minute,sec];
}
//获取字符串的宽度
+(float) widthForString:(NSString *)value fontSize:(float)fontSize andHeight:(float)height
{
    CGSize sizeToFit = [value sizeWithFont:[UIFont systemFontOfSize:fontSize] constrainedToSize:CGSizeMake(CGFLOAT_MAX, height) lineBreakMode:NSLineBreakByWordWrapping];//此处的换行类型（lineBreakMode）可根据自己的实际情况进行设置
    return sizeToFit.width;
}
//将米转换为千米
+(NSString *)MeterToKilometer:(NSInteger)meter{
    if (meter > 1000) {
        NSInteger kilometer = meter/1000;
        return [NSString stringWithFormat:@"%ld千%ld米",kilometer,meter%1000];
    }else{
        return [NSString stringWithFormat:@"%ld米",meter];
    }
}
+(void)loginHuanxin{
    NSUserDefaults *userDefaultes = [NSUserDefaults standardUserDefaults];
    NSString *username = (NSString *)[userDefaultes objectForKey:@"username"];
    NSString *password = (NSString *)[userDefaultes objectForKey:@"password"];
    EMError *error = [[EMClient sharedClient] loginWithUsername:username password:password];
    if (error) {
        
    }else{
        //自动登陆默认是关闭的
        //设置自动登陆
        [[EMClient sharedClient].options setIsAutoLogin:YES];
    }
}
//根据Json字符串返回Dictionary
+(NSDictionary *)dictionaryWithJsonString:(NSString *)jsonString {
    
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
    if(err) {
        NSLog(@"json解析失败：%@",err);
        return nil;
    }
    return dic;
}
//根据Dictionary字符串返回Json
+(NSString*)dictionaryToJson:(NSDictionary *)dic{
    
    NSError *parseError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&parseError];
    if (parseError) {
        return nil;
    }
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}
//根据NSArray字符串返回Json
+(NSString*)arrayToJson:(NSArray *)arr{
    
    NSError *parseError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:arr options:NSJSONWritingPrettyPrinted error:&parseError];
    if (parseError) {
        return nil;
    }
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}
+(BOOL )isFirstLauch{
    //获取当前版本号
    NSDictionary *infoDic = [[NSBundle mainBundle] infoDictionary];
    NSString *currentAppVersion = infoDic[@"CFBundleShortVersionString"];
    //获取上次启动应用保存的appVersion
    NSString *version = [[NSUserDefaults standardUserDefaults] objectForKey:@"appVersion"];
    //版本升级或首次登录
    if (version == nil || ![version isEqualToString:currentAppVersion]) {
        [[NSUserDefaults standardUserDefaults] setObject:currentAppVersion forKey:@"appVersion"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        return YES;
    }else{
        return NO;
    }
}
//银行卡检验
+ (BOOL)luhmCheck:(NSString *)bankNum{
    
    NSString * lastNum = [[bankNum substringFromIndex:(bankNum.length-1)] copy];//取出最后一位
    
    NSString * forwardNum = [[bankNum substringToIndex:(bankNum.length -1)] copy];//前15或18位
    
    
    
    NSMutableArray * forwardArr = [[NSMutableArray alloc] initWithCapacity:0];
    
    for (int i=0; i<forwardNum.length; i++) {
        
        NSString * subStr = [forwardNum substringWithRange:NSMakeRange(i, 1)];
        
        [forwardArr addObject:subStr];
        
    }
    
    
    
    NSMutableArray * forwardDescArr = [[NSMutableArray alloc] initWithCapacity:0];
    
    for (int i =(forwardArr.count-1); i> -1; i--) {//前15位或者前18位倒序存进数组
        
        [forwardDescArr addObject:forwardArr[i]];
        
    }
    
    
    
    NSMutableArray * arrOddNum = [[NSMutableArray alloc] initWithCapacity:0];//奇数位*2的积 < 9
    
    NSMutableArray * arrOddNum2 = [[NSMutableArray alloc] initWithCapacity:0];//奇数位*2的积 > 9
    
    NSMutableArray * arrEvenNum = [[NSMutableArray alloc] initWithCapacity:0];//偶数位数组
    
    
    
    for (int i=0; i< forwardDescArr.count; i++) {
        
        NSInteger num = [forwardDescArr[i] intValue];
        
        if (i%2) {//偶数位
            
            [arrEvenNum addObject:[NSNumber numberWithInt:num]];
            
        }else{//奇数位
            
            if (num * 2 < 9) {
                
                [arrOddNum addObject:[NSNumber numberWithInt:num * 2]];
                
            }else{
                
                NSInteger decadeNum = (num * 2) / 10;
                
                NSInteger unitNum = (num * 2) % 10;
                
                [arrOddNum2 addObject:[NSNumber numberWithInt:unitNum]];
                
                [arrOddNum2 addObject:[NSNumber numberWithInt:decadeNum]];
                
            }
            
        }
        
    }
    
    
    
    __block  NSInteger sumOddNumTotal = 0;
    
    [arrOddNum enumerateObjectsUsingBlock:^(NSNumber * obj, NSUInteger idx, BOOL *stop) {
        
        sumOddNumTotal += [obj integerValue];
        
    }];
    
    
    
    __block NSInteger sumOddNum2Total = 0;
    
    [arrOddNum2 enumerateObjectsUsingBlock:^(NSNumber * obj, NSUInteger idx, BOOL *stop) {
        
        sumOddNum2Total += [obj integerValue];
        
    }];
    
    
    
    __block NSInteger sumEvenNumTotal =0 ;
    
    [arrEvenNum enumerateObjectsUsingBlock:^(NSNumber * obj, NSUInteger idx, BOOL *stop) {
        
        sumEvenNumTotal += [obj integerValue];
         
    }];
    
    
    
    NSInteger lastNumber = [lastNum integerValue];
    
    
    
    NSInteger luhmTotal = lastNumber + sumEvenNumTotal + sumOddNum2Total + sumOddNumTotal;
    
    
    
    return (luhmTotal%10 ==0)?YES:NO;
    
}
//获得字符串的高度
+(float) heightForString:(NSString *)value fontSize:(float)fontSize andWidth:(float)width
{
    CGSize sizeToFit = [value sizeWithFont:[UIFont systemFontOfSize:fontSize] constrainedToSize:CGSizeMake(width, CGFLOAT_MAX) lineBreakMode:NSLineBreakByCharWrapping];//此处的换行类型（lineBreakMode）可根据自己的实际情况进行设置
    return sizeToFit.height;
}


#pragma mark - 字符串转化
//根据Json字符串返回Dictionary
+(NSDictionary *)stringTransformationDictionaryByJsonString:(NSString *)jsonString {
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
    if(err) {
        NSLog(@"json解析失败：%@",err);
        return nil;
    }
    return dic;
}
//根据Json字符串返回NSArray
+(NSArray *)stringTransformationArrayByJsonString:(NSString *)jsonString {
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSArray *arr = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
    if(err) {
        NSLog(@"json解析失败：%@",err);
        return nil;
    }
    return arr;
}
//根据Dictionary字符串返回Json
+(NSString*)dictionaryTransformationJsonStringByDictionary:(NSDictionary *)dic{
    
    NSError *parseError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&parseError];
    if (parseError) {
        return nil;
    }
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}
//根据Dictionary字符串返回Json
+(NSString*)arrayTransformationJsonStringByArray:(NSArray *)arr{
    
    NSError *parseError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:arr options:NSJSONWritingPrettyPrinted error:&parseError];
    if (parseError) {
        return nil;
    }
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}
@end


@interface UILabel (DHAutoFit)
@end
@implementation UILabel (DHAutoFit)
+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Method original = class_getInstanceMethod(self, @selector(setFont:));
        Method swizzled = class_getInstanceMethod(self, @selector(dh_setFont:));
        if (original && swizzled) {
            method_exchangeImplementations(original, swizzled);
        }
    });
}
- (void)dh_setFont:(UIFont *)font {
    [self dh_setFont:font];
    self.adjustsFontSizeToFitWidth = YES;
    self.minimumScaleFactor = 0.7;
}
@end

@interface UITextField (DHAutoFit)
@end
@implementation UITextField (DHAutoFit)
+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Method original = class_getInstanceMethod(self, @selector(setFont:));
        Method swizzled = class_getInstanceMethod(self, @selector(dh_setFont:));
        if (original && swizzled) {
            method_exchangeImplementations(original, swizzled);
        }
    });
}
- (void)dh_setFont:(UIFont *)font {
    [self dh_setFont:font];
    self.adjustsFontSizeToFitWidth = YES;
    self.minimumFontSize = 10.0;
}
@end
