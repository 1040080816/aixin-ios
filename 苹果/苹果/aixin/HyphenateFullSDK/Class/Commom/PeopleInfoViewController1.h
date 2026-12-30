//
//  PeopleInfoViewController1.h
//  hongbao
//
//  Created by luoping on 2017/3/31.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ComplaintsViewController.h"
#import "BaseViewController.h"

@interface PeopleInfoViewController1 : BaseViewController
@property (weak, nonatomic) IBOutlet UIImageView *iconImage;
@property (weak, nonatomic) IBOutlet UILabel *usernameLabel;
@property (weak, nonatomic) IBOutlet UILabel *nicknameLabel;
@property (weak, nonatomic) IBOutlet UILabel *phone;
@property (weak, nonatomic) IBOutlet UIButton *btn1;
- (IBAction)btnClick:(UIButton *)sender;
@property (copy,nonatomic) NSString *username;
@property (assign,nonatomic)BOOL isSelf;
@property (weak, nonatomic) IBOutlet UIButton *tousuBtn;
- (IBAction)tousuClick:(UIButton *)sender;
@property (copy,nonatomic) NSString *chatType;
@end
