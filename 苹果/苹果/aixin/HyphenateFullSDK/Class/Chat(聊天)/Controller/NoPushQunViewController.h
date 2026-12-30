//
//  NoPushQunViewController.h
//  hongbao
//
//  Created by luoping on 2017/3/18.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"

typedef void(^NoPushQunViewControllerBlock_reloadData)();

@interface NoPushQunViewController : BaseViewController
@property (nonatomic,copy)NSString *name1;
@property (nonatomic,copy)NSString *roomId;
@property (nonatomic,copy)NSString *roomType;

@property (nonatomic,copy) NoPushQunViewControllerBlock_reloadData noPushQunViewControllerBlock_reloadData;

@end
