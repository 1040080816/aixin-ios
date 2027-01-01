//
//  CWWithdrawalViewController.h
//  hongbao
//
//  Created by 陈伟 on 2018/12/18.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface CWWithdrawalViewController : BaseViewController



@property (weak, nonatomic) IBOutlet UILabel *tixiankaLB;

@property (weak, nonatomic) IBOutlet UILabel *sxfLB;//手续费
@property (weak, nonatomic) IBOutlet UITextField *moneyTF;//提现金额
@property (weak, nonatomic) IBOutlet UILabel *yueLB;//余额
@property (weak, nonatomic) IBOutlet UILabel *tixianxuzhiLB;//提现须知
@property (weak, nonatomic) IBOutlet UILabel *tixianTime;
@property (weak, nonatomic) IBOutlet UILabel *amountTitleLB;
@property (weak, nonatomic) IBOutlet UILabel *symbolLB;
@property (weak, nonatomic) IBOutlet UILabel *xuzhiTitleLB;
@property (weak, nonatomic) IBOutlet UIButton *tixianBtn;

@end

NS_ASSUME_NONNULL_END
