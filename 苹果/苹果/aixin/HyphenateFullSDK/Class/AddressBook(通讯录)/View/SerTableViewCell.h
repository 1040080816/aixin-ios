//
//  SerTableViewCell.h
//  hongbao
//
//  Created by luoping on 2017/2/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface SerTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *iconImage;
@property (weak, nonatomic) IBOutlet UILabel *titleStr;

@property (weak, nonatomic) IBOutlet UILabel *unReadNumLb;


@end
