//
//  ZCZApplyAgentController.m
//  hongbao
//
//  Created by admin on 2018/1/2.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZApplyAgentController.h"
#import "ZCZStartApplyController.h"
#import "ZCZApplyRecordController.h"

@interface ZCZApplyAgentController ()

@end

@implementation ZCZApplyAgentController

- (IBAction)applyOneLevelAgencyAction:(UIButton *)sender {
    ZCZStartApplyController *vc = [ZCZStartApplyController new];
    vc.applyProxy = @"1";
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)applyTwoLevelAgencyAction:(UIButton *)sender {
    ZCZStartApplyController *vc = [ZCZStartApplyController new];
    vc.applyProxy = @"2";
    [self.navigationController pushViewController:vc animated:YES];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"申请代理";
    _oneLevelBtn.layer.masksToBounds = YES;
    _oneLevelBtn.layer.cornerRadius = 8;
    
    _twoLevelBtn.layer.masksToBounds = YES;
    _twoLevelBtn.layer.cornerRadius = 8;
    
    if ([self.userModel.proxy isEqualToString:@"2"]) {
        [_twoLevelBtn setHidden:YES];
    }
    
    BlockButton *rightButton= [[BlockButton alloc] initWithFrame:CGRectMake(0, 0, 80, 20)];
    [rightButton setTitle:@"申请记录"  forState:UIControlStateNormal];
    [rightButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [rightButton.titleLabel setFont:[UIFont systemFontOfSize:14]];
    WS(weakSelf)
    rightButton.block = ^(BlockButton *btn) {
        ZCZApplyRecordController *vc = [ZCZApplyRecordController new];
        vc.type = type_applyList;
        [weakSelf.navigationController pushViewController:vc animated:YES];
    };
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:rightButton];
}


@end
