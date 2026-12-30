//
//  PhoneNumController.h
//  danche
//
//  Created by luoping on 2017/1/9.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BaseViewController.h"

typedef void(^PhoneNumControllerBlock_reloadUserModel)();

@interface PhoneNumController : BaseViewController
@property (weak, nonatomic) IBOutlet UILabel *phoneNunLab;
@property (assign ,nonatomic)NSString *phoneNum;
- (IBAction)changeIphone:(UIButton *)sender;
- (IBAction)backBtn:(UIButton *)sender;
@property (weak, nonatomic) IBOutlet UIButton *btn1;

@property (nonatomic,copy)PhoneNumControllerBlock_reloadUserModel phoneNumControllerBlock_reloadUserModel;

@end
