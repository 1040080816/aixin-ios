//
//  ZCZListHeadCell.h
//  hongbao
//
//  Created by admin on 2017/11/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ListHeadCellBlock_addFriendAction)(NSIndexPath *indexPath);

@interface ZCZListHeadCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *cellRankingLb;

@property (weak, nonatomic) IBOutlet UIImageView *cellIV;

@property (weak, nonatomic) IBOutlet UILabel *cellNameLb;


@property (weak, nonatomic) IBOutlet UILabel *cellEarningsLb;

@property (weak, nonatomic) IBOutlet UIButton *cellAddFriendBtn;

@property (nonatomic,strong) NSIndexPath *indexPath;

@property (nonatomic,copy) ListHeadCellBlock_addFriendAction listHeadCellBlock_addFriendAction;

@end
