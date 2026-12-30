
 //
//  ChatViewController.h
//  hongbao
//
//  Created by luoping on 2017/2/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "EaseMessageViewController.h"
#import "TranforMoneyCell.h"
#import "TranforMoneyCell2.h"
#import "FaRedPackageCell.h"
#import "ShouRedPackageCell.h"
#import "CWZZJLViewController.h"

@interface ChatViewController : EaseMessageViewController<EaseMessageViewControllerDelegate, EaseMessageViewControllerDataSource,IconDelegate,RadRedPackageDelegate,TranforDeleagte,TranforDeleagte>
@property (nonatomic,copy)NSString *titleName;
@property (nonatomic,copy)NSString *nickName;


+(id)sharedManager;
@end
