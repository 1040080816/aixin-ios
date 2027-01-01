//
//  ZCZHomeListModel.h
//  hongbao
//
//  Created by admin on 2017/11/22.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZHomeListModel : DHResultModel

//amount = 2;
//createTime = "2017-12-29 17:59:17";
//huanxinGroupId = 36850271059969;
//id = 101;
//isWelfare = 1;
//moneyMax = 15;
//moneyMin = 10;
//msgStatus = 1;
//name = "\U6d4b\U8bd522";
//notice = "";
//odds = 1;
//password = 123456;
//personal = 1;
//punishType = "";
//roomUrl = "/uploadFile/roomUrl/[2017-12-29-18-01-24]_0.8893065221529232.jpg";
//status = 0;
//type = 2;
//userId = 7;
//userName = "\U5e05\U5e05";
//welfareType = "WELFARE_SHUN_ZI,WELFARE_BAO_ZI";

@property (nonatomic,strong) NSString *amount;
@property (nonatomic,strong) NSString *createTime;
@property (nonatomic,strong) NSString *huanxinGroupId;
@property (nonatomic,strong) NSString *id;
@property (nonatomic,strong) NSString *isWelfare;
@property (nonatomic,strong) NSString *delFlag;
@property (nonatomic,strong) NSString *isPassword;
@property (nonatomic,strong) NSString *name;
@property (nonatomic,strong) NSString *notice;
@property (nonatomic,strong) NSString *odds;
@property (nonatomic,strong) NSString *password ;
@property (nonatomic,strong) NSString *personal;
@property (nonatomic,strong) NSArray *roomBossDTOList;
@property (nonatomic,strong) NSString *roomBossId;
@property (nonatomic,strong) NSString *allowAddFriend;
@property (nonatomic,strong) NSArray * roomLeiList;
@property (nonatomic,strong) NSString *roomImg;
@property (nonatomic,strong) NSString *roomUrl;
@property (nonatomic,strong) NSString *roomNumber;
@property (nonatomic,strong) NSString *roomUserNum;
@property (nonatomic,strong) NSString *type;
@property (nonatomic,strong) NSString *updateTime;
@property (nonatomic,strong) NSString *userId;
@property (nonatomic,strong) NSString *userName;
@property (nonatomic,strong) NSString *welfareType;
@property (nonatomic,strong) NSString *rechargeUrl;

@property (nonatomic,strong) NSString *moneyMax;
@property (nonatomic,strong) NSString *moneyMin;
/**0屏蔽 1接收*/
//@property (nonatomic,strong) NSString *msgStatus;
@property (nonatomic,strong) NSString *punishType;
//@property (nonatomic,strong) NSString *status;
//@property (nonatomic,strong) NSString *welfareType;
/**已经改变的参数*/
//@property (nonatomic,strong) NSString *money;
//@property (nonatomic,strong) NSString *inviteCode;
//消息列表内的信息
//avatarurl = "/uploadFile/avatar/[2017-11-28-19-35-35]_0.7862053918551453.jpg";
//id = 11;
//iswelfare = 1;
//msgType = rab;
//nickname = "\U4f1a\U54586772";
//sendid = 11;
//sendnickname = "\U4f1a\U54586772";
//welfare = 0;
//welfareType = "<null>";
//@property (nonatomic,strong) NSString *avatarurl;
//id = 11;
//@property (nonatomic,strong) NSString *msgType ;
//@property (nonatomic,strong) NSString *nickname;
//@property (nonatomic,strong) NSString *sendid;
//@property (nonatomic,strong) NSString *sendnickname;
//@property (nonatomic,strong) NSString *welfare;\

@end




@interface ZCZHomeLeiModel : DHResultModel

@property (nonatomic,assign) NSInteger amount;
@property (nonatomic,assign) NSInteger createTime;
@property (nonatomic,assign) NSInteger delFlag;
@property (nonatomic,assign) CGFloat eightLei;
@property (nonatomic,assign) CGFloat fiveLei;
@property (nonatomic,assign) CGFloat fourLei;
@property (nonatomic,strong) NSString * leiId;
@property (nonatomic,assign) CGFloat moneyMax;
@property (nonatomic,assign) CGFloat moneyMin;
@property (nonatomic,assign) CGFloat nineLei;
@property (nonatomic,assign) CGFloat oneLei;
@property (nonatomic,strong) NSString * roomId;
@property (nonatomic,assign) CGFloat sevenLei;
@property (nonatomic,assign) CGFloat sixLei;
@property (nonatomic,assign) CGFloat threeLei;
@property (nonatomic,assign) CGFloat twoLei;
@property (nonatomic,assign) NSInteger type;
@property (nonatomic,assign) NSInteger updateTime;
@end
