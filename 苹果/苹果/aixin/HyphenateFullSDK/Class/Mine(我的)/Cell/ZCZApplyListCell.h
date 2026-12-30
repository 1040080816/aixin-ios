//
//  ZCZApplyListCell.h
//  hongbao
//
//  Created by admin on 2018/1/4.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ZCZApplyListCell : UITableViewCell

//一般88 两行
//一般122 三行

@property (weak, nonatomic) IBOutlet UILabel *cellTimeLb;

@property (weak, nonatomic) IBOutlet UILabel *cellLevelLb;

@property (weak, nonatomic) IBOutlet UILabel *cellStatusLb;

@property (weak, nonatomic) IBOutlet UILabel *cellRefusalPromptLb;

@property (weak, nonatomic) IBOutlet UILabel *cellRefusalReasonLb;

-(void)setCellStatusLbShowWithStatus:(NSString *)status;


@end
