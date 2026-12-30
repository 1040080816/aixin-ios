//
//  ZCZListNormalCell.h
//  hongbao
//
//  Created by admin on 2017/11/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ListNormalCellBlock_addFriendAction)(NSIndexPath *indexPath);

@interface ZCZListNormalCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *cellRankingLb;

@property (weak, nonatomic) IBOutlet UIImageView *cellIV;

@property (weak, nonatomic) IBOutlet UILabel *cellNameLb;

@property (weak, nonatomic) IBOutlet UILabel *cellEarningsLb;

@property (weak, nonatomic) IBOutlet UIButton *cellAddfriendsBtn;

@property (nonatomic,strong) NSIndexPath *indexPath;

@property (nonatomic,copy) ListNormalCellBlock_addFriendAction listNormalCellBlock_addFriendAction;

@end
