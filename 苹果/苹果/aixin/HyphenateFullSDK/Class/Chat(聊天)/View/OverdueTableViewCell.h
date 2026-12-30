//
//  OverdueTableViewCell.h
//  hongbao
//
//  Created by luoping on 2017/4/24.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface OverdueTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *money;

@property (weak, nonatomic) IBOutlet UILabel *cellDetailMsgLb;

@property (weak, nonatomic) IBOutlet UIView *bgView;

@end
