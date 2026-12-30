//
//  ConversationListController.h
//  hongbao
//
//  Created by luoping on 2017/2/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "EaseConversationListViewController.h"

@interface ConversationListController : EaseConversationListViewController
@property (strong, nonatomic) NSMutableArray *conversationsArray;

- (void)refresh;
- (void)refreshDataSource;

- (void)isConnect:(BOOL)isConnect;
- (void)networkChanged:(EMConnectionState)connectionState;
@end
