//
//  ZCZWelfareCell.h
//  hongbao
//
//  Created by admin on 2017/12/12.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ZCZWelfareCellBlock_changeWelfareAction)(NSIndexPath *indexPath,BOOL isSelected);

@interface ZCZWelfareCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIButton *cellIV;

@property (weak, nonatomic) IBOutlet UILabel *cellDetailLb;

@property (nonatomic,strong) NSIndexPath *indexPath;

-(void)changeBtnStateWithWelfareType:(NSString *)welfareType;

@property (nonatomic,copy) ZCZWelfareCellBlock_changeWelfareAction welfareCellBlock_changeWelfareAction;

@end
