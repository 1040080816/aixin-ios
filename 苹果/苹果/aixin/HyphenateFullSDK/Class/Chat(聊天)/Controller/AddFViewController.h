//
//  AddFViewController.h
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "GroupListViewController.h"
@interface AddFViewController : EaseUsersListViewController
@property (strong, nonatomic) GroupListViewController *groupController;
@property (nonatomic,copy)NSString *chatroomId;
//好友请求变化时，更新好友请求未处理的个数
- (void)reloadApplyView;

//群组变化时，更新群组页面
- (void)reloadGroupView;

//好友个数变化时，重新获取数据
- (void)reloadDataSource;

//添加好友的操作被触发
- (void)addFriendAction;
@property (nonatomic,copy)NSString *roomMasterName;
//房间类型
@property (nonatomic,copy)NSString *roomType;
@end
