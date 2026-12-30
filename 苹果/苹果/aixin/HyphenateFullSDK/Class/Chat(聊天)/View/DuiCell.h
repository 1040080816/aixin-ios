//
//  DuiCell.h
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface DuiCell : UITableViewCell
@property (strong, nonatomic) NSIndexPath *indexPath;
@property (weak, nonatomic) IBOutlet UIImageView *icon1;
@property (weak, nonatomic) IBOutlet UIImageView *icon2;
@property (weak, nonatomic) IBOutlet UILabel *name;
@property (nonatomic,assign)BOOL isSelected;
@property (weak, nonatomic) IBOutlet UILabel *master;
@property (nonatomic,copy)NSString *realname;
@end
