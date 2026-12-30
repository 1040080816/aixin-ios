//
//  ChatDetailViewController.h
//  hongbao
//
//  Created by admin on 2019/3/16.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "BaseViewController.h"
#import "SetRoomNameVC.h"
#import "RoomNoticeVC.h"

NS_ASSUME_NONNULL_BEGIN

@interface ChatDetailViewController : BaseViewController

@property (nonatomic ,copy) NSString* text;

@property (nonatomic ,copy) NSString* roomId;

@property (nonatomic ,copy) NSString* groupId;

@end

NS_ASSUME_NONNULL_END
