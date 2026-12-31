//
//  RoomDetailVC.h
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SetRoomNameVC.h"
#import "RoomNoticeVC.h"
#import "BaseViewController.h"

@interface RoomDetailVC : BaseViewController
@property (nonatomic,copy)NSString *titleName;
@property (nonatomic,copy)NSString *roomMasterName;
@property (nonatomic,copy)NSString *chatroomId;
@property (nonatomic,copy)NSString *addTime;
@property (nonatomic,copy)NSString *notices;
//房间头像
@property (nonatomic,copy)NSString *roomHeadUrl;
//房间ID
@property (nonatomic,copy)NSString *roomId;
@property (nonatomic,copy)NSString *roomPd;
@property (nonatomic,strong)NSArray *contactsSource;
//房间类型
@property (nonatomic,copy)NSString *roomType;
- (instancetype)initWithGroup:(EMGroup *)chatGroup;

- (instancetype)initWithGroupId:(NSString *)chatGroupId;
//规则
@property (nonatomic,copy)NSString *multiple;
//红包个数
@property (nonatomic,copy)NSString *bagAcount;
//红包金额
@property (nonatomic,copy)NSString *bagMoney;
@property (nonatomic,assign)BOOL isChatroom;
//@property (strong, nonatomic) EMGroup *chatroom;
@end
