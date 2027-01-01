//
//  ZCZMyWalletController.m
//  hongbao
//
//  Created by admin on 2018/1/2.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZMyWalletController.h"
#import "ZCZMyWalletCell.h"
#import "ZCZMyWalletModel.h"
#import "ZCZMianWebViewController.h"
#import "ZCZAlipayCertificationController.h"
#import "DHZJJLVC.h"

@interface ZCZMyWalletController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZMyWalletModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;


@property (nonatomic,strong) NSDate *currentDate;

@end

@implementation ZCZMyWalletController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
//    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
//    self.moneyLb.text = [NSString stringWithFormat:@"¥ %.2f",[self.userModel.funMoney floatValue]];
    [self getUserInfoData];
}

- (IBAction)rechargeAction:(UIButton *)sender {
    ZCZMianWebViewController *vc = [[ ZCZMianWebViewController alloc]init];
    vc.title = @"充值";
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)btnClick:(UIButton *)sender {
    if (sender.tag==500) {
        
    }
    else if (sender.tag==501)
    {
        //银行卡
        ZCZAlipayCertificationController *vc = [ZCZAlipayCertificationController new];
        vc.isAlipayCertification = 2;
        [self.navigationController pushViewController:vc animated:YES];
    }
    else
    {
        ZCZAlipayCertificationController *vc = [ZCZAlipayCertificationController new];
        vc.isAlipayCertification = 1;
        [self.navigationController pushViewController:vc animated:YES];
    }
}


- (IBAction)withdrawalsAction:(UIButton *)sender {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"兑换" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [sheet addAction:[UIAlertAction actionWithTitle:@"银行卡" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        ZCZAlipayCertificationController *vc = [ZCZAlipayCertificationController new];
        vc.isAlipayCertification = 2;
        [self.navigationController pushViewController:vc animated:YES];
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"支付宝" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        ZCZAlipayCertificationController *vc = [ZCZAlipayCertificationController new];
        vc.isAlipayCertification = 1;
        [self.navigationController pushViewController:vc animated:YES];
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"我的钱包";
    
    UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
    rightBtn.title=@"账单";
    rightBtn.target = self;
    rightBtn.action = @selector(zhangdan);
    self.navigationItem.rightBarButtonItem = rightBtn;
    
    self.moneyLb.text = [NSString stringWithFormat:@"¥ %.2f",[self.userModel.money floatValue]];
    
    NSDateFormatter *formatter=[[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"dd-MM-yyyy"];
    NSString *dateTime=[formatter stringFromDate:[NSDate date]];
    _currentDate = [formatter dateFromString:dateTime];
}

-   (void)zhangdan
{
    [self.navigationController pushViewController:[DHZJJLVC new] animated:YES];
}

#pragma mark - 获取用户数据
-(void)getUserInfoData{
    WS(weakSelf);
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
            weakSelf.moneyLb.text = [NSString stringWithFormat:@"¥ %.2f",[dAppManager.currentUser.money floatValue]];
            weakSelf.userModel = dAppManager.currentUser;
            
            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
            peopleModel.avatarUrl = dAppManager.currentUser.avatarUrl;
            peopleModel.userid = dAppManager.currentUser.userid;
            peopleModel.nickname = dAppManager.currentUser.nickName;
            peopleModel.phone = [MyTool isNULL:dAppManager.currentUser.phone]?@"客服":dAppManager.currentUser.phone;
            peopleModel.proxy = dAppManager.currentUser.proxy;
            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
            
            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel object:nil userInfo:nil];
            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel_wallet object:nil userInfo:nil];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
        
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
}

@end
