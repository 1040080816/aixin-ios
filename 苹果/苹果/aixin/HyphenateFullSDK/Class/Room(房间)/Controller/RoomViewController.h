//
//  RoomViewController.h
//  redPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BaseViewController.h"
@interface RoomViewController : EaseRefreshTableViewController
@property (nonatomic)NSInteger index;
- (void)searchVCAction;
-(void)segMentedClick:(UISegmentedControl *)segmentedControl;
@end
