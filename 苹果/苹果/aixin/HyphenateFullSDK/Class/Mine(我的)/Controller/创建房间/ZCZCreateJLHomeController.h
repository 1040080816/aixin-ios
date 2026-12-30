//
//  ZCZCreateJLHomeController.h
//  hongbao
//
//  Created by admin on 2017/12/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"

@interface ZCZCreateJLHomeController : BaseViewController

@property (weak, nonatomic) IBOutlet UITextField *homeNameTF;

@property (weak, nonatomic) IBOutlet UITextField *redNumTF;

@property (weak, nonatomic) IBOutlet UITextField *redMoneyTF;


@property (weak, nonatomic) IBOutlet UITextField *redMoney_minTF;

@property (weak, nonatomic) IBOutlet UITextField *redMoney_maxTF;

@property (weak, nonatomic) IBOutlet UIButton *rateMinBtn;

@property (weak, nonatomic) IBOutlet UIButton *rateMaxBtn;

@property (weak, nonatomic) IBOutlet UITextField *passwordTF;

@property (weak, nonatomic) IBOutlet UIView *passwordView;
@property (weak, nonatomic) IBOutlet UIImageView *passwordStatusIV;

@property (weak, nonatomic) IBOutlet UIButton *createHomeBtn;

@property (nonatomic,strong) ZCZHomeListModel *homeListModel;

@property (nonatomic,copy) NSString *type;

@end
