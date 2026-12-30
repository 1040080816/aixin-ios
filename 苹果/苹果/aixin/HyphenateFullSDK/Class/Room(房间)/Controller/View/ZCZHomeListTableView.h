//
//  ZCZHomeListTableView.h
//  hongbao
//
//  Created by admin on 2017/12/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ZCZHomeListTableViewBlock_enterChatVC)(ZCZHomeListModel *homeListModel);

@interface ZCZHomeListTableView : UITableView

-(id)initWithCGRect:(CGRect)rect  withType:(NSString *)type;

@property (nonatomic,copy) ZCZHomeListTableViewBlock_enterChatVC homeListTableViewBlock_enterChatVC;

-(void)reloadStartData;

@end
