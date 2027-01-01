//
//  PeopleInfoViewController.h
//  hongbao
//
//  Created by luoping on 2017/3/23.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ComplaintsViewController.h"
@interface PeopleInfoViewController : UIViewController
@property (weak, nonatomic) IBOutlet UIImageView *iconImage;
@property (weak, nonatomic) IBOutlet UILabel *usernameLabel;
@property (weak, nonatomic) IBOutlet UILabel *nicknameLabel;
@property (weak, nonatomic) IBOutlet UILabel *phone;
@property (weak, nonatomic) IBOutlet UILabel *areaLabel;
@property (weak, nonatomic) IBOutlet UILabel *signatureLabel;
@property (weak, nonatomic) IBOutlet UIView *remarkView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *remarkHeightConstraint;
@property (weak, nonatomic) IBOutlet UIButton *btn1;
@property (weak, nonatomic) IBOutlet UIButton *btn2;
- (IBAction)btnClick:(UIButton *)sender;
@property (copy,nonatomic) NSString *username;
@property (assign,nonatomic)BOOL isSelf;
@property (weak, nonatomic) IBOutlet UIButton *tousuBtn;
- (IBAction)tousuClick:(UIButton *)sender;
@property (copy,nonatomic) NSString *chatType;
@property (copy,nonatomic) NSString *roomBossId;
@property (copy,nonatomic) NSString *roomFinanceId;
@property (assign,nonatomic) BOOL allowAddFriend;
@end
