//
//  ZCZCreateJLHomeController.m
//  hongbao
//
//  Created by admin on 2017/12/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZCreateJLHomeController.h"

@interface ZCZCreateJLHomeController ()

@property (nonatomic,strong) NSMutableArray<ZCZWelfareModel *> *dataSource_ph;

@property (nonatomic,strong) NSString *punishType;
@property (nonatomic,copy) NSString *roomBossId;
@property (nonatomic,copy) NSString *roomBossName;

@end

@implementation ZCZCreateJLHomeController

- (IBAction)changePsdShowStatus:(UIButton *)sender {
    sender.selected = !sender.selected;
    if (sender.selected) {
        [_passwordStatusIV setHighlighted:YES];
        self.passwordTF.secureTextEntry = NO;
    }else{
        [_passwordStatusIV setHighlighted:NO];
        self.passwordTF.secureTextEntry = YES;
    }
}


- (IBAction)choiceRateAction:(UIButton *)sender {
    [self changeRateBtnStatus:sender.tag];
}


- (IBAction)createHomeAction:(UIButton *)sender {
    
    if ([MyTool isNULL:_homeNameTF.text]) {
        [self showHint:_homeNameTF.placeholder];
        return;
    }
    if ([MyTool isNULL:_redNumTF.text]) {
        [self showHint:_redNumTF.placeholder];
        return;
    }
    if ([MyTool isNULL:_redMoneyTF.text]) {
        [self showHint:_redMoneyTF.placeholder];
        return;
    }

//    if ([MyTool isNULL:_passwordTF.text]) {
//        [self showHint:_passwordTF.placeholder];
//        return;
//    }
    WS(weakSelf)
    
    NSString * punishType = @"-1";
    if (_rateMaxBtn.selected) {
        punishType = @"0";
    }
    
    if (![MyTool isObjectNULL:_homeListModel]) {
        __weak typeof(self) weakself = self;
        
        [MyAPI AppChangeHomeWithHuanxinGroupId:_homeListModel.huanxinGroupId  withNotice:nil WithName:_homeNameTF.text withType:_type WithbagAmount:_redNumTF.text withOdds:nil WithPunishType:punishType WithPassword:_passwordTF.text WithMoneyMin:_redMoneyTF.text WithMoneyMax:_redMoneyTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [weakSelf hideHud];
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"0" : @"1";
            NSString *message = retmodel.retMsg;
            NSLog(@"---------%@",dic);
            
            if ([result isEqualToString:@"0"]){
                ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:retmodel.retData];
                [MyTool saveHomeMsg:model AndHomeId:model.huanxinGroupId];
                [weakself.navigationController popViewControllerAnimated:YES];
            }else{
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakSelf hideHud];
            [MBProgressHUD showError:@"请求失败，请稍后重试"];
        }];
    }else{
        [self showHudInView:self.view hint:@"正在加载"];
        [MyAPI AppCreateHomeWithName:_homeNameTF.text withType:_type WithbagAmount:_redNumTF.text withOdds:nil WithPunishType:punishType WithPassword:_passwordTF.text WithMoneyMin:_redMoneyTF.text WithMoneyMax:_redMoneyTF.text WithRoomBossId:weakSelf.roomBossId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [weakSelf hideHud];
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"0" : @"1";
            NSString *message = retmodel.retMsg;
            NSLog(@"---------%@",dic);
            if ([result isEqualToString:@"0"]){
                ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:retmodel.retData];
                [MyTool saveHomeMsg:model AndHomeId:model.huanxinGroupId];
                
                [weakSelf showHint:message];
                [weakSelf.navigationController popViewControllerAnimated:YES];
            }else{
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakSelf hideHud];
            [MBProgressHUD showError:@"请求失败，请稍后重试"];
        }];
    }
}

-(void)changeRateBtnStatus:(NSInteger)status{
    if (status == 0) {
        _punishType = @"-1";
        [_rateMinBtn setSelected:YES];
        [_rateMaxBtn setSelected:NO];
        
        [_rateMinBtn setBackgroundColor:main_btnColor];
        [_rateMaxBtn setBackgroundColor:RGBJ(244)];
    }else{
           _punishType = @"1";
        [_rateMinBtn setSelected:NO];
        [_rateMaxBtn setSelected:YES];
        
        [_rateMinBtn setBackgroundColor:RGBJ(244)];
        [_rateMaxBtn setBackgroundColor:main_btnColor];
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    NSLog(@"====1111:%@",_homeListModel.id);

    if (![MyTool isObjectNULL:_homeListModel]) {
        _type = _homeListModel.type;
            self.title = @"接龙房间设置";
        if ([_homeListModel.userId isEqualToString:self.userModel.userid]) {
            [self.createHomeBtn setTitle:@"确定" forState:0];
        }else{
            [self.passwordView setHidden:YES ];
            [self.view setUserInteractionEnabled:NO];
            [self.createHomeBtn setHidden:YES];
        }
        self.homeNameTF.text = _homeListModel.name;
        self.redNumTF.text = _homeListModel.amount;
//        self.redMoneyTF.text = _homeListModel.moneyMin;
//        self.redMoney_maxTF.text = _homeListModel.moneyMax;
//        if ([self.homeListModel.punishType isEqualToString:@"-1"]) {
//            [self changeRateBtnStatus:0];
//        }else{
//
//        }
        [self changeRateBtnStatus:1];
        self.passwordTF.text = _homeListModel.password;
    }else{
            self.title = @"接龙房间";
      if ([_type isEqualToString:homeType_DZ]) {//对战
            [self getOnlyStrWithParentCode:@"FIGHT_RED_BAG" AndItemCode:nil AndStatus:1];
        }else{
            [self getOnlyStrWithParentCode:@"MINE_RED_BAG" AndItemCode:nil AndStatus:2];
        }
          [self changeRateBtnStatus:0];
    }
    
    [_rateMinBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [_rateMinBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
    
    [_rateMaxBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [_rateMaxBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
    
  
    if ([MyTool isObjectNULL:_homeListModel]) {
        self.roomBossId = self.userModel.userid;
        self.roomBossName = self.userModel.nickName;
        UIBarButtonItem *bossItem = [[UIBarButtonItem alloc] initWithTitle:(self.roomBossName.length > 0 ? self.roomBossName : @"选择群主") style:UIBarButtonItemStylePlain target:self action:@selector(selectRoomBoss)];
        self.navigationItem.rightBarButtonItem = bossItem;
    }
    [self getRoomDetail];


}


- (void)selectRoomBoss {
    __weak typeof(self) weakSelf = self;
    [MyAPI AppGetRoomBossListWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (!ret.retSuccess) {
            [MBProgressHUD showError:ret.retMsg];
            return;
        }
        NSArray *list = [ret.retData isKindOfClass:[NSArray class]] ? ret.retData : @[];
        UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"选择群主" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"我自己（%@）", weakSelf.userModel.nickName ?: @""] style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            weakSelf.roomBossId = weakSelf.userModel.userid;
            weakSelf.roomBossName = weakSelf.userModel.nickName;
            weakSelf.navigationItem.rightBarButtonItem.title = weakSelf.roomBossName.length > 0 ? weakSelf.roomBossName : @"选择群主";
        }]];
        NSMutableSet *seen = [NSMutableSet set];
        for (NSDictionary *dict in list) {
            if (seen.count >= 50) {
                break;
            }
            NSString *bossId = [NSString stringWithFormat:@"%@", dict[@"id"] ?: @""];
            if (bossId.length == 0 || [seen containsObject:bossId]) {
                continue;
            }
            [seen addObject:bossId];
            NSString *nick = dict[@"nickName"] ?: @"";
            NSString *phone = dict[@"phone"] ?: @"";
            NSString *title = phone.length > 0 ? [NSString stringWithFormat:@"%@（%@）", nick, phone] : nick;
            [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                weakSelf.roomBossId = bossId;
                weakSelf.roomBossName = nick;
                weakSelf.navigationItem.rightBarButtonItem.title = weakSelf.roomBossName.length > 0 ? weakSelf.roomBossName : @"选择群主";
            }]];
        }
        [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [weakSelf presentViewController:sheet animated:YES completion:nil];
    } WithFailure:^(NSError *error) {
        [MBProgressHUD showError:@"获取群主列表失败"];
    }];
}

#pragma mark - 查询特定的数据(0:福利)
-(NSString *)getOnlyStrWithParentCode:(NSString *)parentCode AndItemCode:(NSString *)itemCode AndStatus:(NSInteger)status{
    
    
    WS(weakSelf)
    [MyAPI AppGetOnlyOneDicWithParentCode:parentCode WithItemCode:itemCode DataSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            
            switch (status) {
                case 0:
                {
         
                    
                }
                    break;
                case 1:
                {
                    weakSelf.dataSource_ph = [ZCZWelfareModel mj_objectArrayWithKeyValuesArray:retmodel.retData];
                    __block NSString *moneyMax = 0;
                    __block NSString *moneyMin = 0;
                    __block NSString *numMax = 0;
                    __block NSString *numMin = 0;
                    [weakSelf.dataSource_ph enumerateObjectsUsingBlock:^(ZCZWelfareModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        ZCZWelfareModel *model = [ZCZWelfareModel mj_objectWithKeyValues:obj];
                        if ([model.itemCode isEqualToString:@"FIGHT_RED_BAG_COUNT_MAX"]) {
                            numMax = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"FIGHT_RED_BAG_COUNT_MIN"]) {
                            numMin = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"FIGHT_RED_BAG_MONEY_MAX"]) {
                            moneyMax = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"FIGHT_RED_BAG_MONEY_MIN"]) {
                            moneyMin = model.remartk;
                        }
                        weakSelf.redNumTF.placeholder = [NSString stringWithFormat:@"设定红包个数(%@~%@)",numMin,numMax];
                        weakSelf.redMoneyTF.placeholder = [NSString stringWithFormat:@"请输入红包金额(%@~%@)",moneyMin,moneyMax];
                    }];
                    
                }
                    break;
                case 2:
                {
                    weakSelf.dataSource_ph = [ZCZWelfareModel mj_objectArrayWithKeyValuesArray:retmodel.retData];
                    __block NSString *moneyMax = 0;
                    __block NSString *moneyMin = 0;
                    __block NSString *numMax = 0;
                    __block NSString *numMin = 0;
                    __block NSString *pointMax = 0;
                    __block NSString *pointMin = 0;
                    [weakSelf.dataSource_ph enumerateObjectsUsingBlock:^(ZCZWelfareModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        ZCZWelfareModel *model = [ZCZWelfareModel mj_objectWithKeyValues:obj];
                        if ([model.itemCode isEqualToString:@"MINE_RED_BAG_COUNT_MAX"]) {
                            numMax = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"MINE_RED_BAG_COUNT_MIN"]) {
                            numMin = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"MINE_RED_BAG_MONEY_MAX"]) {
                            moneyMax = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"MINE_RED_BAG_MONEY_MIN"]) {
                            moneyMin = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"MINE_RED_BAG_ODDS_MAX"]) {
                            pointMax = model.remartk;
                        }else if ([model.itemCode isEqualToString:@"MINE_RED_BAG_ODDS_MIN"]) {
                            pointMin = model.remartk;
                        }
                        weakSelf.redNumTF.placeholder = [NSString stringWithFormat:@"设定红包个数(%@~%@)",numMin,numMax];
                        weakSelf.redMoneyTF.placeholder = [NSString stringWithFormat:@"请输入红包金额(%@~%@)",moneyMin,moneyMax];
//                        weakSelf.feilv.placeholder = [NSString stringWithFormat:@"请输入%@~%@倍",pointMin,pointMax];
                    }];
                    
                }
                    break;
                default:
                    break;
            }
 
            
            
        }else{
            //            return @"";
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showSuccess:@"请求失败,请稍后重试"];
        [weakSelf hideHud];
        NSLog(@"==error:%@",error);
    }];
    return nil;
}

#pragma mark - 获取房间详情
-(void)getRoomDetail{
    WS(weakSelf)
    [KVNProgress showWithStatus:@"获取设置信息..."];
    NSString * roomId = [NSString stringWithFormat:@"%@",_homeListModel.id];
    [MyAPI AppGetHomeDetailWithRoomId:roomId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSInteger result = retmodel.retSuccess ? 0 : 1;
        NSDictionary * obj = [retmodel.retData isKindOfClass:[NSDictionary class]] ? retmodel.retData : @{};
        NSLog(@"---------%@",dic);
        NSInteger punishType = -1;
        if (result == 0) {
            NSString * p = [NSString stringWithFormat:@"%@",obj[@"punishType"]];
            if ([p isEqualToString:@"0"]) {
                punishType = 0;
            }
        }
        _rateMinBtn.selected = (punishType==-1);
        _rateMaxBtn.selected = (punishType==0);
        [KVNProgress dismiss];
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

@end
