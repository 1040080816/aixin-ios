//
//  ZCZListViewController.h
//  hongbao
//
//  Created by admin on 2017/11/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"

@interface ZCZListViewController : BaseViewController

@property (weak, nonatomic) IBOutlet UITableView *tableView;

@property (weak, nonatomic) IBOutlet UILabel *userRankingLb;

@property (weak, nonatomic) IBOutlet UIImageView *userIV;

@property (weak, nonatomic) IBOutlet UILabel *userNameLb;

@property (weak, nonatomic) IBOutlet UILabel *userEarningLb;



@end
