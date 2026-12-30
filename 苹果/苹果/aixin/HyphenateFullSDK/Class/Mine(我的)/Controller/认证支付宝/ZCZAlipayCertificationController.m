//
//  ZCZAlipayCertificationController.m
//  hongbao
//
//  Created by admin on 2018/1/24.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZAlipayCertificationController.h"
#import "ZCZChangePayPSDController.h"
#import "DHRealNameVC.h"

@interface ZCZAlipayCertificationController ()<UITextFieldDelegate>

@property (nonatomic,strong) UIAlertController *actionSheetController;
@property (nonatomic,assign) NSInteger withdtype;//1.支付宝提现 2.银行卡提现

@end

@implementation ZCZAlipayCertificationController


- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.userModel = dAppManager.currentUser;
    if (_isAlipayCertification == 1) {
        self.title = @"绑定支付宝";
        self.CardView.hidden = YES;
        self.tixianView.hidden = YES;
        self.alipayTF.text = self.userModel.alipay;
        self.nameTF.text = self.userModel.realname;
        self.nameTF.delegate=self;
        
//        UITapGestureRecognizer* tap1=[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAct:)];
//        [self.nameTF addGestureRecognizer:tap1];
        
        if (self.userModel.alipay && self.userModel.alipay.length > 0) {
            [self.submitBtn setTitle:@"提交" forState:0];
        }
    }else if (_isAlipayCertification == 2) {
        self.title = @"绑定银行卡";
        self.contentView.hidden = YES;
        self.tixianView.hidden = YES;
        self.card_XMTF.delegate=self;
        self.card_YHTF.text = self.userModel.bankName;
        self.card_KHTF.text = self.userModel.bankNumber;
        self.card_XMTF.text = self.userModel.realname;
        
//        UITapGestureRecognizer* tap2=[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAct:)];
//        [self.card_XMTF addGestureRecognizer:tap2];
        
        if (self.userModel.bankName || self.userModel.bankName.length > 0) {
            [self.card_submitBtn setTitle:@"提交" forState:0];
        }
    }else if (_isAlipayCertification == 3) {
        self.title = @"提现";
        self.contentView.hidden = YES;
        self.CardView.hidden = YES;
        if (self.userModel.alipay && self.userModel.alipay.length > 0) {
            self.tixian_FS.text = @"支付宝";
            self.tixian_RelName.text = self.userModel.realname;
            self.tixian_YE.text = [NSString stringWithFormat:@"%.2f",[self.userModel.funMoney floatValue]];
            self.withdtype = 1;
        }else if (self.userModel.bankNumber && self.userModel.bankNumber.length > 0){
            self.tixian_FS.text = @"银行卡";
            self.tixian_RelName.text = self.userModel.realname;
            self.tixian_YE.text = [NSString stringWithFormat:@"%.2f",[self.userModel.funMoney floatValue]];
            self.withdtype = 2;
        }
        
        self.actionSheetController = [UIAlertController alertControllerWithTitle:@"提现方式" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        [self.actionSheetController addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }]];
        if (self.userModel.alipay && self.userModel.alipay.length > 0) {
            [self.actionSheetController addAction:[UIAlertAction actionWithTitle:@"支付宝" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                self.tixian_FS.text = @"支付宝";
                self.tixian_RelName.text = self.userModel.realname;
                self.tixian_YE.text = [NSString stringWithFormat:@"%.2f",[self.userModel.funMoney floatValue]];
                self.withdtype = 1;
            }]];
        }
        if (self.userModel.bankNumber && self.userModel.bankNumber.length > 0) {
            [self.actionSheetController addAction:[UIAlertAction actionWithTitle:@"银行卡" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                self.tixian_FS.text = @"银行卡";
                self.tixian_RelName.text = self.userModel.bkRealName;
                self.tixian_YE.text = [NSString stringWithFormat:@"%.2f",[self.userModel.funMoney floatValue]];
                self.withdtype = 2;
            }]];
        }
    }
    
    if (!dAppManager.currentUser.realname || dAppManager.currentUser.realname.length == 0) {
        [self.navigationController pushViewController:[DHRealNameVC new] animated:YES];
    }
}

-   (void)tapAct:(UITapGestureRecognizer*)tap
{
    
    [self.navigationController pushViewController:[DHRealNameVC new] animated:YES];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.card_XMTF.text = dAppManager.currentUser.realname;
    self.userModel = dAppManager.currentUser;
}

-   (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    if (![textField.text isEqualToString:@""]) {
        return NO;
    }
    return YES;
}

#pragma mark - 支付宝认证
- (IBAction)alipayCretificationAction:(id)sender {
    if (dAppManager.currentUser.realname == nil || dAppManager.currentUser.realname.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请先设置真实姓名"];
        [self.navigationController pushViewController:[DHRealNameVC new] animated:YES];
        return;
    }
    if ([MyTool isNULL:_alipayTF.text]) {
        [self showHint:_alipayTF.placeholder];
        return;
    }
    WS(weakSelf)
    [SVProgressHUD show];
    [MyAPI AppAlipayCreateWithNum:_alipayTF.text WithName:_nameTF.text WithMoney:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [SVProgressHUD dismiss];
            dAppManager.currentUser.alipay = weakSelf.alipayTF.text;
            [dAppManager saveToUSERDEFAULT];
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后重试"];
    }];
}

#pragma mark - 银行卡
- (IBAction)cardSubmitMethod:(id)sender {
    if (dAppManager.currentUser.realname == nil || dAppManager.currentUser.realname.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请先设置真实姓名"];
        [self.navigationController pushViewController:[DHRealNameVC new] animated:YES];
        return;
    }
    if ([MyTool isNULL:_card_YHTF.text]) {
        [self showHint:_card_YHTF.placeholder];
        return;
    }
    if ([MyTool isNULL:_card_KHTF.text]) {
        [self showHint:_card_KHTF.placeholder];
        return;
    }
    WS(weakSelf)
    [SVProgressHUD show];
    [MyAPI AppBankCreateWithBankName:_card_YHTF.text WithName:@"" WithCardNo:_card_KHTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [SVProgressHUD dismiss];
            dAppManager.currentUser.bankName = weakSelf.card_YHTF.text;
            dAppManager.currentUser.bankNumber = weakSelf.card_KHTF.text;
            [dAppManager saveToUSERDEFAULT];
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"请求失败，请稍后重试"];
    }];
}


#pragma mark - 提现
- (IBAction)switchTixianTypeMethod:(id)sender {
    [self presentViewController:self.actionSheetController animated:YES completion:nil];
}

- (IBAction)withdrawalsMehtod:(id)sender {
    
    if (self.moneyTF.text.length == 0) {
        [self showHint:@"请输入提现金额"];
        return;
    }
    if ([self.moneyTF.text integerValue] == 0) {
        [self showHint:@"提现金额必须大于0"];
        return;
    }
    
    [self sendRedAction:@""];
}


-   (void)sendRedAction:(NSString*)payPsdStr
{
    WS(weakSelf)
    [self showHudInView:self.view hint:@"正在加载"];
    [MyAPI AppWithdrawalsWithNum:[NSString stringWithFormat:@"%ld",self.withdtype] WithName:payPsdStr WithMoney:_moneyTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
                
        if ([result isEqualToString:@"0"]){
            if (weakSelf.alipayCertificationBlock_backReloadAction) {
                weakSelf.alipayCertificationBlock_backReloadAction();
            }
            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel_Main object:nil userInfo:nil];
            [weakSelf.navigationController popViewControllerAnimated:YES];
            
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [weakSelf hideHud];
        [MBProgressHUD showError:@"请求失败，请稍后重试"];
    }];
}

@end
