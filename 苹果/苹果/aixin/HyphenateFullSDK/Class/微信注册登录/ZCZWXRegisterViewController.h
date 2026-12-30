//
//  ZCZWXRegisterViewController.h
//  hongbao
//
//  Created by admin on 2017/12/28.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"

@interface ZCZWXRegisterViewController : BaseViewController

@property (weak, nonatomic) IBOutlet UIView *contentView;

@property (weak, nonatomic) IBOutlet UITextField *phoneTF;

@property (weak, nonatomic) IBOutlet UITextField *codeTF;

@property (weak, nonatomic) IBOutlet UITextField *inviteCodeTF;

@property (weak, nonatomic) IBOutlet UIButton *enterBtn;

@property (nonatomic,strong) NSString *code;

@end
