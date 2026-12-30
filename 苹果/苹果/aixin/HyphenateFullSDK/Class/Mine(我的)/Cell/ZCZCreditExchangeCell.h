//
//  ZCZCreditExchangeCell.h
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^ZCZCreditExchangeCellBlock_ExchangeCreditAction)(NSIndexPath *indexPath);

@interface ZCZCreditExchangeCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *cellMoneyLb;

@property (weak, nonatomic) IBOutlet UILabel *cellCreditLb;

@property (nonatomic,strong) NSIndexPath *indexPath;

@property (nonatomic,copy) ZCZCreditExchangeCellBlock_ExchangeCreditAction creditExchangeCellBlock_ExchangeCreditAction;

@end
