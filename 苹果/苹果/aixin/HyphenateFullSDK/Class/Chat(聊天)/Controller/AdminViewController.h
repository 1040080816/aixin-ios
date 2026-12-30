//
//  AdminViewController.h
//  hongbao
//
//  Created by luoping on 2017/4/12.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "EaseMessageViewController.h"

@interface AdminViewController : EaseMessageViewController<EaseMessageViewControllerDelegate, EaseMessageViewControllerDataSource>
@property (nonatomic,copy)NSString *titleName;
@property (nonatomic,copy)NSString *nickName;
@end
