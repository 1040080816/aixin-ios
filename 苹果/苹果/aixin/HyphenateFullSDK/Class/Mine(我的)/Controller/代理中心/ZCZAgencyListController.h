//
//  ZCZAgencyListController.h
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"

@interface ZCZAgencyListController : BaseViewController

@property (weak, nonatomic) IBOutlet UITableView *tableView;

@property (nonatomic,copy) NSString *objectTypeStr;

@property (nonatomic,assign) BOOL *isMember;

@property (nonatomic,copy) NSString *day;

@property (weak, nonatomic) IBOutlet UILabel *priceLabel;

@end
