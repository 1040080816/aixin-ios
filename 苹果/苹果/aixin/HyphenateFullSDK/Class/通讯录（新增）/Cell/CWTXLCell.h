//
//  CWTXLCell.h
//  hongbao
//
//  Created by Apple on 2019/1/19.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^CWTXLCellBlock)(NSIndexPath * idx);
NS_ASSUME_NONNULL_BEGIN

@interface CWTXLCell : UITableViewCell
+(CWTXLCell *)cellShareInstnce:(UITableView *)tableView with:(NSIndexPath *)indexPath;
@property (weak, nonatomic) IBOutlet UIImageView *icon;
@property (weak, nonatomic) IBOutlet UILabel *titleLB;

@property (weak, nonatomic) IBOutlet UIButton *addBtn;

@property (nonatomic, strong) NSIndexPath * idx;
@property (nonatomic, copy) CWTXLCellBlock block;
@end

NS_ASSUME_NONNULL_END
