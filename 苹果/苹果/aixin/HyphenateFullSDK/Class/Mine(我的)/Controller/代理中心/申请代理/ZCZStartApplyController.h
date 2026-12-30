//
//  ZCZStartApplyController.h
//  hongbao
//
//  Created by admin on 2018/1/2.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "BaseViewController.h"
#import "ZCZApplyListModel.h"

@interface ZCZStartApplyController : BaseViewController


@property (weak, nonatomic) IBOutlet UITextField *nameTF;

@property (weak, nonatomic) IBOutlet UITextField *phoneTF;

@property (weak, nonatomic) IBOutlet UITextField *weiXinNumTF;

@property (weak, nonatomic) IBOutlet UITextView *contentTV;

@property (weak, nonatomic) IBOutlet UILabel *promptLB;

@property (weak, nonatomic) IBOutlet UIButton *submitBtn;

@property (weak, nonatomic) IBOutlet UIButton *agreeBtn;

@property (weak, nonatomic) IBOutlet UIButton *refuseBtn;

@property (nonatomic,strong) NSString *applyProxy;

@property (weak, nonatomic) IBOutlet UIView *aduitStatusView;

@property (weak, nonatomic) IBOutlet UITextField *aduitStatusTF;

@property (nonatomic,assign) BOOL isAudit;
@property (nonatomic,strong) ZCZApplyListModel *applyListModel;


@end
