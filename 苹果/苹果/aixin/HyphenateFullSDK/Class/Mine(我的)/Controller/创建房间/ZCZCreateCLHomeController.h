//
//  ZCZCreateCLHomeController.h
//  hongbao
//
//  Created by admin on 2017/12/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"

@interface ZCZCreateCLHomeController : BaseViewController

@property (weak, nonatomic) IBOutlet UITextField *homeNameTF;

@property (weak, nonatomic) IBOutlet UITextField *redNumTF;

@property (weak, nonatomic) IBOutlet UITextField *redMoney_minTF;

@property (weak, nonatomic) IBOutlet UITextField *redMoney_maxTF;

@property (weak, nonatomic) IBOutlet UITextField *rateTF;

@property (weak, nonatomic) IBOutlet UITextField *passwordTF;

@property (weak, nonatomic) IBOutlet UIView *passwordView;
@property (weak, nonatomic) IBOutlet UIImageView *passwordStatusIV;

@property (weak, nonatomic) IBOutlet UIButton *createHomeBtn;

@property (nonatomic,copy) NSString *type;

@property (nonatomic,strong) ZCZHomeListModel *homeListModel;

@end
