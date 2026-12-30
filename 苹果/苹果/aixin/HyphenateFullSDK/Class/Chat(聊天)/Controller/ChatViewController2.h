//
//  ChatViewController2.h
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "EaseMessageViewController.h"
#import "FaRedPackageCell.h"
#import "ShouRedPackageCell.h"
#import "RoomDetailVC.h"
#import "CWWithdrawalViewController.h"
#import "ZCZMianWebViewController.h"
#import "CWTransferViewController.h"
#import "CWFabaoViewController.h"
#import "CWKEFUViewController.h"

@interface ChatViewController2 : EaseMessageViewController<EaseMessageViewControllerDelegate, EaseMessageViewControllerDataSource,IconDelegate,RadRedPackageDelegate>
@property (nonatomic,copy)NSString *titleName;

@property (nonatomic,copy)NSString *roomType;
@property (nonatomic,copy)NSString *roomMasterName;
@property (nonatomic,copy)NSString *addTime;
@property (nonatomic,copy)NSString *notices;
//好友数组
@property (nonatomic,strong)NSArray *contactsSource;
//房间号
@property (nonatomic,copy)NSString *roomNum;

//房间头像
@property (nonatomic,copy)NSString *roomHeadUrl;
+(id)sharedManagerWithConversationChatter:(NSString *)conversationChatter
                         conversationType:(EMConversationType)conversationType;
//房间名字
@property (nonatomic,copy)NSString *roomName;
//红包个数
@property (nonatomic,copy)NSString *bagAcount;
//红包金额
@property (nonatomic,copy)NSString *bagMoney;
//第几名受到惩罚
@property (nonatomic,copy)NSString *num;
//费率
@property (nonatomic,copy)NSString *puishMoney;
//房间时间
@property (nonatomic,copy)NSString *time;
//房间密码
@property (nonatomic,copy)NSString *roomPd;
//时间
@property (nonatomic,copy)NSString *surplusTime;
//配率
@property (nonatomic,copy)NSString *multiple;


//房间详情返回时候的通知房间人数的
-(void)manNum;
//房间人员发送变化
-(void)reloadHomePeopleNumData;
@end
