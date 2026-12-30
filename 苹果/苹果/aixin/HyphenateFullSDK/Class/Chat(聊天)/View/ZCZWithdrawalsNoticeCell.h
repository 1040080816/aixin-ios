//
//  ZCZWithdrawalsNoticeCell.h
//  hongbao
//
//  Created by admin on 2018/1/25.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ZCZWithdrawalsNoticeCell : UITableViewCell


@property (weak, nonatomic) IBOutlet UILabel *cellMoneyLb;

@property (weak, nonatomic) IBOutlet UILabel *cellTitleLb_one;
@property (weak, nonatomic) IBOutlet UILabel *cellContentLb_one;

@property (weak, nonatomic) IBOutlet UILabel *cellTitleLb_two;
@property (weak, nonatomic) IBOutlet UILabel *cellContentLb_two;

@property (weak, nonatomic) IBOutlet UILabel *cellTitleLb_three;
@property (weak, nonatomic) IBOutlet UILabel *cellContentLb_three;

@property (weak, nonatomic) IBOutlet UIView *cellRowView_four;
@property (weak, nonatomic) IBOutlet UILabel *cellTitleLb_four;
@property (weak, nonatomic) IBOutlet UILabel *cellContentLb_four;

@end
