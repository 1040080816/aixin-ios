//
//  ZCZAlipayCertificationController.h
//  hongbao
//
//  Created by admin on 2018/1/24.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "BaseViewController.h"

typedef void(^AlipayCertificationBlock_backReloadAction)();

@interface ZCZAlipayCertificationController : BaseViewController

//支付宝
@property (weak, nonatomic) IBOutlet UIView *contentView;

@property (weak, nonatomic) IBOutlet UIView *alipayView;
@property (weak, nonatomic) IBOutlet UILabel *alipayTitleLb;
@property (weak, nonatomic) IBOutlet UITextField *alipayTF;

@property (weak, nonatomic) IBOutlet UIView *nameView;
@property (weak, nonatomic) IBOutlet UITextField *nameTF;

@property (weak, nonatomic) IBOutlet UIButton *submitBtn;


//银行卡
@property (weak, nonatomic) IBOutlet UIView *CardView;

@property (weak, nonatomic) IBOutlet UILabel *card_YHPromptLB;
@property (weak, nonatomic) IBOutlet UITextField *card_YHTF;

@property (weak, nonatomic) IBOutlet UILabel *card_KHPromptLB;
@property (weak, nonatomic) IBOutlet UITextField *card_KHTF;

@property (weak, nonatomic) IBOutlet UILabel *card_XMPromptLb;
@property (weak, nonatomic) IBOutlet UITextField *card_XMTF;

@property (weak, nonatomic) IBOutlet UIButton *card_submitBtn;


//提现
@property (weak, nonatomic) IBOutlet UIView *tixianView;
@property (weak, nonatomic) IBOutlet UILabel *tixian_FS;
@property (weak, nonatomic) IBOutlet UILabel *tixian_RelName;
@property (weak, nonatomic) IBOutlet UILabel *tixian_YE;
@property (weak, nonatomic) IBOutlet UITextField *moneyTF;

@property (nonatomic,strong) NSString* oldPayPsdStr;

@property (nonatomic,assign) NSInteger isAlipayCertification;//1.支付宝绑定 2.银行卡绑定 3.提现

@property (nonatomic,copy) AlipayCertificationBlock_backReloadAction alipayCertificationBlock_backReloadAction;

@end
