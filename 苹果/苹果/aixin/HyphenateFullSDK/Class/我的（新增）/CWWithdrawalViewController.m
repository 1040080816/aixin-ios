//
//  CWWithdrawalViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/18.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWWithdrawalViewController.h"
#import "ZCZSixPsdView.h"
#import "ForgetPdViewController.h"
#import "ZCZChangePayPSDController.h"
#import "CWSelectCardVC.h"

@interface CWWithdrawalViewController ()
{

    
    
}
@property (nonatomic,strong) ZCZSixPsdView * pwdView;

@property (nonatomic,assign) NSInteger way;//提现方式 1.支付宝 2.银行卡
@end

@implementation CWWithdrawalViewController

-(ZCZSixPsdView *)pwdView{
    if (!_pwdView) {
        _pwdView = [[ZCZSixPsdView alloc]initCreateViewWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
        __weak typeof(self) weakSelf = self;
        _pwdView.sixPsdView_sureAction = ^(NSString *payPsdStr) {
            [weakSelf sureMethod:payPsdStr];
        };
        _pwdView.sixPsdView_forgetPwdAction = ^{
            ForgetPdViewController *vc = [[ForgetPdViewController alloc]init];
            vc.isPayPsd = YES;
            [weakSelf.navigationController pushViewController:vc animated:YES];
        };
    }
    return _pwdView;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"提现";
    
    if (dAppManager.commonModel) {
        self.sxfLB.text = [NSString stringWithFormat:@"(当前手续费率为%0.2f%%)",dAppManager.commonModel.withdrawHandRate*100];
        self.yueLB.text = [NSString stringWithFormat:@"我的余额：%0.2f元，最低%0.2f元起提",[dAppManager.currentUser.money floatValue],dAppManager.commonModel.minWithdrawMoney];
        self.tixianTime.text = [NSString stringWithFormat:@"提现时间%@",dAppManager.commonModel.withdrawTime];
    }
    
    if (dAppManager.currentUser.alipay && dAppManager.currentUser.alipay.length > 0){
        self.tixiankaLB.text = [NSString stringWithFormat:@"支付宝(%@)",dAppManager.currentUser.alipay];
        self.way = 1;
    }else if (dAppManager.currentUser.bankName && dAppManager.currentUser.bankName.length > 0) {
        self.tixiankaLB.text = [NSString stringWithFormat:@"%@(%@)",dAppManager.currentUser.bankName,dAppManager.currentUser.bankNumber];
        self.way = 2;
    }else {
        self.tixiankaLB.text = @"请选择提现方式";
        self.way = 0;
    }

    self.amountTitleLB.font = [MyTool FONT:16];
    self.symbolLB.font = [MyTool BOLD_FONT:16];
    self.sxfLB.font = [MyTool FONT:14];
    self.moneyTF.font = [MyTool BOLD_FONT:24];
    self.yueLB.font = [MyTool FONT:13];
    self.tixianTime.font = [MyTool FONT:13];
    self.tixiankaLB.font = [MyTool FONT:15];
    self.xuzhiTitleLB.font = [MyTool FONT:14];
    self.tixianxuzhiLB.font = [MyTool FONT:14];
    self.tixianBtn.titleLabel.font = [MyTool BOLD_FONT:16];
    self.tixianBtn.layer.cornerRadius = 8.0;
    self.tixianBtn.layer.masksToBounds = YES;
    self.tixianBtn.backgroundColor = [UIColor colorWithRed:0.95 green:0.33 blue:0.27 alpha:1.0];
    [self.tixianBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.yueLB.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    self.sxfLB.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    self.tixianTime.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    self.tixiankaLB.textColor = [UIColor colorWithWhite:0.25 alpha:1.0];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self getCommonData];
    [self refreshUserData];
}

- (void)refreshUserData {
    __weak typeof(self) weakSelf = self;
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:ret.retData];
            [dAppManager saveToUSERDEFAULT];
            [weakSelf updateBalanceLabels];
        }
    } WithFailure:^(NSError *error) {
    }];
}

- (void)updateBalanceLabels {
    float money = [dAppManager.currentUser.money floatValue];
    if (dAppManager.commonModel) {
        self.yueLB.text = [NSString stringWithFormat:@"我的余额：%0.2f元，最低%0.2f元起提", money, dAppManager.commonModel.minWithdrawMoney];
        self.sxfLB.text = [NSString stringWithFormat:@"(当前手续费率为%0.2f%%)", dAppManager.commonModel.withdrawHandRate * 100];
        self.tixianTime.text = [NSString stringWithFormat:@"提现时间%@", dAppManager.commonModel.withdrawTime];
    } else {
        self.yueLB.text = [NSString stringWithFormat:@"我的余额：%0.2f元", money];
    }
}

- (IBAction)kaMethod:(id)sender {
    if (self.way == 0) {
        [SVProgressHUD showInfoWithStatus:@"请先绑定银行卡/支付宝"];
        return;
    }
    CWSelectCardVC * cardvc = [[CWSelectCardVC alloc]init];
    __weak typeof(self) weakSelf = self;
    cardvc.block = ^(NSInteger type) {
        if (type == 1) {
            weakSelf.tixiankaLB.text = [NSString stringWithFormat:@"支付宝(%@)",dAppManager.currentUser.alipay];
            weakSelf.way = 1;
        }else if (type == 2){
            weakSelf.tixiankaLB.text = [NSString stringWithFormat:@"%@(%@)",dAppManager.currentUser.bankName,dAppManager.currentUser.bankNumber];
            weakSelf.way = 2;
        }
    };
    [self.navigationController pushViewController:cardvc animated:YES];
}


-   (void)getmoney
{
    [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/dictionary/getByParentAndItem",mainUrl_Base] params:@{@"parentCode":@"COMMON_CONFIG",@"itemCode":@"QUOTA_MIN"} success:^(NSURLSessionDataTask * _Nonnull task, id  _Nonnull responseObject) {
        NSDictionary *dic = (NSDictionary *)responseObject;
        if ([dic[@"result"] integerValue]==0&&![dic[@"obj"] isEqualToString:@""]){
            //_ktLabel.text=[NSString stringWithFormat:@"可用余额%@元，最低%@元起提",self.userModel.funMoney,dic[@"obj"]];
        }
    } failure:^(NSURLSessionDataTask * _Nonnull task, NSError * _Nonnull error) {
        [MBProgressHUD showError:[error description]];
    }];
}


- (IBAction)tixianMethod:(id)sender {
    if (dAppManager.currentUser.isPayPwd != 1) {
        ZCZChangePayPSDController * payPSDVC = [[ZCZChangePayPSDController alloc]init];
        payPSDVC.isAddPsd = 0;
        [self.navigationController pushViewController:payPSDVC animated:YES];
        return;
    }
    if (self.way == 0) {
        [SVProgressHUD showInfoWithStatus:@"请先绑定银行卡/支付宝"];
        return;
    }
    if (self.moneyTF.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入提现金额"];
        return;
    }
    if ([self.moneyTF.text floatValue] < dAppManager.commonModel.withdrawHandRate) {
        [SVProgressHUD showInfoWithStatus:[NSString stringWithFormat:@"提现金额必须大于%0.2f元",dAppManager.commonModel.withdrawHandRate]];
        return;
    }
    [self.view endEditing:YES];
    [self.pwdView show];
}

-(void)sureMethod:(NSString *)paypwd{
    WS(weakSelf)
    [SVProgressHUD showWithStatus:@"正在提现"];
    [MyAPI AppWithdrawalsWithNum:[NSString stringWithFormat:@"%d",self.way] WithName:paypwd WithMoney:self.moneyTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [SVProgressHUD showSuccessWithStatus:@"提现成功"];
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后重试"];
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

-(void)getCommonData{
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/common/getConfig",mainUrl_Base] Param:nil Result:^(id obj,id  _Nullable responseObject) {
        DHResultModel * retmodel = [DHCommonModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            dAppManager.commonModel = retmodel.retData;
            [self updateBalanceLabels];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
