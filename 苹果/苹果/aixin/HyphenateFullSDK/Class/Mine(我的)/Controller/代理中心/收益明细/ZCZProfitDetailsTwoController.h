//
//  ZCZProfitDetailsTwoController.h
//  hongbao
//
//  Created by admin on 2018/1/9.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "BaseViewController.h"

@interface ZCZProfitDetailsTwoController : BaseViewController

@property (weak, nonatomic) IBOutlet UITableView *tableView;

@property (nonatomic,assign) NSInteger selectedRow;
@property (nonatomic,strong) NSString * dateType;

@end
