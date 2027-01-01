//
//  RoomNoticeVC.h
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface RoomNoticeVC : BaseViewController
@property (weak, nonatomic) IBOutlet UILabel *label;
@property (weak, nonatomic) IBOutlet UIImageView *icon1;
@property (weak, nonatomic) IBOutlet UILabel *name;
@property (weak, nonatomic) IBOutlet UILabel *time;
@property (weak, nonatomic) IBOutlet UILabel *editTipLabel;
@property (weak, nonatomic) IBOutlet UITextView *notice;
@property (nonatomic,copy)NSString *addTime;
@property (nonatomic,copy)NSString *roomMasterName;
@property (nonatomic,copy)NSString *roomName;
@property (nonatomic,copy)NSString *roomHead;
@property (nonatomic,copy)NSString *chatroomId;
@property (nonatomic,copy)NSString *titleName;
@property (nonatomic,copy)NSString *LabelString;
@property (nonatomic,copy)NSString *roomType;

@property (nonatomic,strong) ZCZHomeListModel *homeListModel;


@end
