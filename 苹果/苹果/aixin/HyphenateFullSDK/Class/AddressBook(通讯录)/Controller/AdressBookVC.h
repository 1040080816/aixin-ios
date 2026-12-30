//
//  AdressBookVC.h
//  hongbao
//
//  Created by luoping on 2017/1/23.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "EaseUsersListViewController.h"
#import "UIViewController+SearchController.h"
#import "GroupListViewController.h"
@interface AdressBookVC : EaseUsersListViewController
@property (strong, nonatomic) GroupListViewController *groupController;

//好友请求变化时，更新好友请求未处理的个数
- (void)reloadApplyView;

//群组变化时，更新群组页面
- (void)reloadGroupView;

//好友个数变化时，重新获取数据
- (void)reloadDataSource;

//添加好友的操作被触发
- (void)addFriendAction;
@end
