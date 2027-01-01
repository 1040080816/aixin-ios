//
//  DeleteViewController.h
//  hongbao
//
//  Created by luoping on 2017/3/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface DeleteViewController : UIViewController
@property (nonatomic,copy)NSString *chatroomId;
@property (nonatomic,copy)NSString *roomMasterName;
//房间类型
@property (nonatomic,copy)NSString *roomType;
@property (nonatomic,strong)NSMutableArray *dataSource;
@property (strong,nonatomic)NSDictionary *dic;

@property (nonatomic,strong) ZCZHomeListModel *homeListModel;
@property (nonatomic,strong) NSDictionary *roomUserRanks;
@end
