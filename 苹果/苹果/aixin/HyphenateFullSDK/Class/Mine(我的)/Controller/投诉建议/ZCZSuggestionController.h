//
//  ZCZSuggestionController.h
//  hongbao
//
//  Created by admin on 2017/12/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"

@interface ZCZSuggestionController : BaseViewController

@property (weak, nonatomic) IBOutlet UITextField *nameTF;

@property (weak, nonatomic) IBOutlet UITextField *phoneTF;

@property (weak, nonatomic) IBOutlet UITextView *contentTV;

@property (weak, nonatomic) IBOutlet UILabel *promptLB;

@property (weak, nonatomic) IBOutlet UIButton *submitBtn;

@end
