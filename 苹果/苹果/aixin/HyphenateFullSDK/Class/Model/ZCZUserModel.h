//
//  ZCZUserModel.h
//  hongbao
//
//  Created by admin on 2017/11/18.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DHResultModel.h"

@interface ZCZUserModel : DHResultModel

// alipay = 18037778888;
//avatarUrl = "";
//birthday = "<null>";
//createTime = "2018-01-02 11:37:43";
//credit = 0;
//freezeMoney = 0;
//funMoney = 0;
//gender = 0;
//id = 76;
//inviteCode = 000076;
//isPayPsd = 1;
//nickname = "\U56de\U5bb6\U89c1\U89c1\U8fc7";
//phone = 18056096067;
//proxy = 1;
//proxyOne = 7;
//proxyTwo = 0;
//qrCode = "";
//recommendUserId = 0;
//robot = 0;
//signature = "";
//token = 80ee1ef5d52749c6a4ae768b2649498e;


/**银行卡账号*/
@property (nonatomic,copy) NSString *bkRealName;//银行真实姓名

/**真实姓名*/

@property (nonatomic,copy) NSString *birthday;
@property (nonatomic,copy) NSString *createTime;
@property (nonatomic,copy) NSString *gender;
@property (nonatomic,strong) NSNumber *sex;
@property (nonatomic,copy) NSString *area;
@property (nonatomic,copy) NSString * smsVerification;

@property (nonatomic,copy) NSString *proxy;
@property (nonatomic,copy) NSString *proxyOne;
@property (nonatomic,copy) NSString *proxyTwo;
@property (nonatomic,copy) NSString *qrCode;
@property (nonatomic,copy) NSString *recommendUserId;
@property (nonatomic,copy) NSString *signature;
@property (nonatomic,copy) NSString *robot;
@property (nonatomic,copy) NSString *level;
/**元*/
@property (nonatomic,copy) NSString *funMoney;
/**积分*/
@property (nonatomic,copy) NSString *credit;
/**推荐码*/
@property (nonatomic,copy) NSString *inviteCode;



//新的字段
/**用户ID*/
@property (nonatomic,copy) NSString * userid;
/**用户Token*/
@property (nonatomic,copy) NSString * token;
/**用户头像 、userImg*/
@property (nonatomic,copy) NSString * avatarUrl;
/**电话*/
@property (nonatomic,copy) NSString * phone;
/**昵称*/
@property (nonatomic,copy) NSString * nickName;
/**余额*/
@property (nonatomic,copy) NSString * money;
/**冻结金额*/
@property (nonatomic,assign) CGFloat freezeMoney;
/**是否有支付密码 0没有 1有*/
@property (nonatomic,assign) NSInteger isPayPwd;
/**真实姓名*/
@property (nonatomic,copy) NSString *realname;


/**下级人数*/
@property (nonatomic,assign) NSInteger oneLevelNum;

@property (nonatomic,copy) NSString *bankNumber;//银行卡号
@property (nonatomic,copy) NSString *bankName;//银行名称
/**支付宝账号*/
@property (nonatomic,copy) NSString *alipay;

@end
