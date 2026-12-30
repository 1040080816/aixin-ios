//
//  BackCell.h
//  RedPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^BackCellBlock_logoutAction)();

@interface BackCell : UITableViewCell
- (IBAction)backClick:(UIButton *)sender;
@property (weak, nonatomic) IBOutlet UIButton *btn1;

@property (nonatomic,copy) BackCellBlock_logoutAction backCellBlock_logoutAction;

@end
