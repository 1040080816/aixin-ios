//
//  MineViewController.m
//  redPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "MineViewController.h"
#import "ShopViewController.h"
#import "UIView+Util.h"
#import "NavView.h"
#import "headCell.h"
#import "DetailCell.h"
#import "BackCell.h"
#import "MyTool.h"

#import "InfoSetViewController.h"
#import "TransferAccountsView.h"
#import "TranAViewController.h"

#import "CreateRoomView.h"
#import "MyAPI.h"
#import "PeoPleInfo.h"
#import <SDWebImage/SDImageCache.h>
#import <SDWebImage/SDWebImageManager.h>
#import "DetailCell2.h"
#import "ZCZCreateHomeMainController.h"
#import "EQViewController.h"
#import "WXPayViewController.h"
#import "WthdrawalViewController.h"
#import "ZCZSignViewController.h"
#import "ZCZRedRecordController.h"
#import "ZCZListViewController.h"
#import "ZCZAgencyCenterController.h"
#import "ZCZCreditExchangeController.h"
#import "ZCZMianWebViewController.h"
#import "ZCZSuggestionController.h"
#import "ZCZApplyAgentController.h"
#import "ZCZAuditAgencyController.h"
#import "ZCZMyWalletController.h"

#import "UIAlertView+Block.h"

#import <UShareUI/UShareUI.h>

#import "ZCZShareModel.h"
#import "ChangePassWordVC.h"
#import "QRCodeController.h"
#import "ZCZAgencyListController.h"

@interface MineViewController ()<UITableViewDelegate,UITableViewDataSource,EMChatManagerDelegate,UITextFieldDelegate,UITabBarControllerDelegate>
@property(nonatomic,strong)UITableView *tableView;
@property(nonatomic,strong)NSArray *dataSource;

@property (nonatomic,strong)CreateRoomView *createRoomView;
@property (nonatomic,strong)UIView *bgView;
@property (nonatomic,copy)NSString *iconString;
@property (nonatomic,copy)NSString *freezeString;


@property (nonatomic,copy) NSString *promotionAgencyMoney_XT;

@property (nonatomic,copy) NSString *promotionAgencyMoney_TJR;

@property (nonatomic,strong) ZCZShareModel *shareModel;

@end

@implementation MineViewController
-(UITableView *)tableView{
    if (nil == _tableView){
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height-44-64) style:UITableViewStylePlain];
        _tableView.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];
    }
    return _tableView;
}
-(UIView *)bgView{
    if (nil == _bgView) {
        _bgView = [[UIView alloc]initWithFrame:self.view.frame];
        _bgView.backgroundColor = [UIColor blackColor];
        _bgView.alpha = 0.5;
    }
    return _bgView;
}

-(CreateRoomView *)createRoomView{
    if (nil == _createRoomView) {
        _createRoomView = [[CreateRoomView alloc]initWithFrame:CGRectMake(40, -self.view.height, self.view.width-90, SHeight*0.51)];
        _createRoomView.type = @"1";
        [self.view addSubview:_createRoomView];
    }
    return _createRoomView;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    [self.tableView reloadData];
    
    //唯一的透传，刷新申请代理的刷新
    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupAchieveUnAduitCount" object:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    [self config];
    self.tabBarController.delegate=self;
    
    _shareModel = [ZCZShareModel new];
    _shareModel.title = @"爱信红包";
    _shareModel.desc = @"爱信红包天天红包抢不停，注册就送大红包！";
    _shareModel.thumbs = nil;
    _shareModel.shareUrl = [NSString stringWithFormat:@"http://www.koio4.cn/weiliao/api/frontBase/user/webLogin"];
}

-(void)createRoomAction{
    [self canleEnd];
}
-(void)config{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(createRoomAction) name:@"createRoom" object:nil];
    
    //刷新用户数据的通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(raloadUserModel) name:mainNoti_RaloadUserModel object:nil];
   
    self.dataSource = @[@[@""],@[@"我的钱包"],@[@"我的收益",@"红包记录",@"推广二维码赚钱"],@[@"修改密码",@"关于我们",@"投诉举报"]];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    UIView * bgview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, kScreen_Height)];
    bgview.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];
    self.tableView.backgroundView = bgview;
    [self.tableView registerNib:[UINib nibWithNibName:@"headCell" bundle:nil] forCellReuseIdentifier:@"cell1"];
    [self.tableView registerNib:[UINib nibWithNibName:@"DetailCell" bundle:nil] forCellReuseIdentifier:@"DetailCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"DetailCell2" bundle:nil] forCellReuseIdentifier:@"DetailCell2"];
    self.tableView.tableFooterView = [[UIView alloc] init];
    if ([self.tableView respondsToSelector:@selector(setSeparatorInset:)]) {
        [self.tableView setSeparatorInset:UIEdgeInsetsZero];
    }
    if ([self.tableView respondsToSelector:@selector(setLayoutMargins:)]) {
        [self.tableView setLayoutMargins:UIEdgeInsetsZero];
    }
    [self.view addSubview:self.tableView];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(canleEnd)];
    [self.bgView addGestureRecognizer:tap];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"NewMoney" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(shop) name:@"shop" object:nil];
    
    //转账
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(notiAction:) name:@"turnMoney" object:nil];
    
    [self getOnlyStrWithParentCode:@"AGENT_CORE" AndItemCode:@"AGENT_CORE_SYS" withStatus:0];
    [self getOnlyStrWithParentCode:@"AGENT_CORE" AndItemCode:@"AGENT_CORE_PROXY" withStatus:1];
}

-(void)shop{
//    [self loadData1];
}

-(void)notiAction:(NSNotification *)not{
//    [self loadData];
   
}

-(void)notclick{
//    [self loadData];
}
-(void)canleEnd{
    [self.view endEditing:YES];
    [UIView animateWithDuration:0.2 animations:^{
        self.createRoomView.y = -self.view.height;
        [self.bgView removeFromSuperview];
    }];
    
}
-(void)transforClick:(UIButton *)btn{
    if (btn.tag == 101) {
        [self canleEnd];
    }else{
        [self canleEnd];
        [self.navigationController pushViewController:[TranAViewController new] animated:YES];
    }
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 4;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    NSArray * arr = self.dataSource[section];
    return arr.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 0) {
        return 85;
    }
//    else{
//        if (indexPath.row == 1 || indexPath.row == 7) {
//            return 20;
//        }
//        if (([self.userModel.proxy isEqualToString:@"0"] || [MyTool isNULL:self.userModel.proxy])&&(indexPath.row == 2 ||indexPath.row == 3 || indexPath.row == 5)) {
//            return 0;
//        }
//        if (([self.userModel.proxy isEqualToString:@"1"] || [MyTool isNULL:self.userModel.proxy])&&(indexPath.row == 4 )) {
//            return 0;
//        }
//        if (([self.userModel.proxy isEqualToString:@"2"] || [MyTool isNULL:self.userModel.proxy])&&(indexPath.row == 2 || indexPath.row == 5 )) {
//            return 0;
//        }
//        return 50;
//    }
    return 50;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
//    float cellHeight = 50;
//    float border = 0;
//    float lineLbHeight = 0.5;
//        if (indexPath.section == 0) {
//            headCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"cell1" forIndexPath:indexPath];
//            if(cell == nil){
//                cell = [[headCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell1"];
//            }
//            [cell.useIcon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.userModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
//            NSString *username = [MyTool isNULL:self.userModel.nickname]?self.userModel.phone:self.userModel.nickname;
//            cell.userName.text = username;
//            cell.userID.text = self.userModel.phone;
//            return cell;
//        } else if (indexPath.section == 1){
//              if (indexPath.row == 1 || indexPath.row == 7) {
//                static NSString *cellIdentifier = @"cellIdentifier";
//                UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//                if (cell == nil)
//                {
//                    cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
//                                                  reuseIdentifier:cellIdentifier];
//                }
//                  cell.selectionStyle = UITableViewCellSelectionStyleNone;
//                cell.backgroundColor = main_BGColor;
//                return cell;
//            }
//            if (([self.userModel.proxy isEqualToString:@"0"] || [MyTool isNULL:self.userModel.proxy])&&(indexPath.row == 2 ||indexPath.row == 3 || indexPath.row == 5)) {
//                static NSString *cellIdentifier = @"cellIdentifier2";
//                UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//                if (cell == nil)
//                {
//                    cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
//                                                  reuseIdentifier:cellIdentifier];
//                }
//                cell.selectionStyle = UITableViewCellSelectionStyleNone;
//                cell.backgroundColor = main_BGColor;
//                return cell;
//            }
//
//            if (([self.userModel.proxy isEqualToString:@"1"] || [MyTool isNULL:self.userModel.proxy])&&(indexPath.row == 4 )) {
//                static NSString *cellIdentifier = @"cellIdentifier3";
//                UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//                if (cell == nil)
//                {
//                    cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
//                                                  reuseIdentifier:cellIdentifier];
//                }
//                cell.selectionStyle = UITableViewCellSelectionStyleNone;
//                cell.backgroundColor = main_BGColor;
//                return cell;
//            }
//
//            if (([self.userModel.proxy isEqualToString:@"2"] || [MyTool isNULL:self.userModel.proxy])&&(indexPath.row == 2 || indexPath.row == 5 )) {
//                static NSString *cellIdentifier = @"cellIdentifier4";
//                UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//                if (cell == nil)
//                {
//                    cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
//                                                  reuseIdentifier:cellIdentifier];
//                        cell.selectionStyle = main_BGSelected_style;
//                }
//                cell.selectionStyle = UITableViewCellSelectionStyleNone;
//                cell.backgroundColor = main_BGColor;
//                return cell;
//            }
//            DetailCell2 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"DetailCell2" forIndexPath:indexPath];
//            if(cell == nil){
//                cell = [[DetailCell2 alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"DetailCell2"];
//                 cell.selectionStyle = main_BGSelected_style;
//            }
//            //cell.selectionStyle = UITableViewCellSelectionStyleNone;
//           if (indexPath.row == 0){
//                cell.img1.image = [UIImage imageNamed:@"img_wallet"];
//                cell.lb1.text = @"我的钱包";
//               UILabel *topLineLb = ({
//                   UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, CGRectGetWidth(self.tableView.frame), lineLbHeight)];
//                   lineLabel.backgroundColor = RGBJ(206);
//                   lineLabel;
//               });
//               [cell addSubview:topLineLb];
//               UILabel *bottomLineLb = ({
//                   UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame), lineLbHeight)];
//                   lineLabel.backgroundColor = RGBJ(206);
//                   lineLabel;
//               });
//               [cell addSubview:bottomLineLb];
//            }else if (indexPath.row == 1){
//
//            }else if (indexPath.row == 2){
//                cell.img1.image = [UIImage imageNamed:@"img_createRoom"];
//                cell.lb1.text = @"创建房间";
//                UILabel *topLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, CGRectGetWidth(self.tableView.frame), lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:topLineLb];
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(border, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame) - border, lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            }else if (indexPath.row == 3){
//                cell.img1.image = [UIImage imageNamed:@"img_agencyCenter"];
//                cell.lb1.text = @"代理中心";
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(border, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame) - border, lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            }else if (indexPath.row == 4){
//                cell.img1.image = [UIImage imageNamed:@"img_applyAgency"];
//                cell.lb1.text = @"申请代理";
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(border, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame) - border, lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            }else if (indexPath.row == 5){
//                cell.img1.image = [UIImage imageNamed:@"img_gotoAduit"];
//                cell.lb1.text = @"我要审核";
//
//                NSString *unAduitNum = [MyTool getAchieveUnAduitNum];
//                if ([MyTool isNULL:unAduitNum] || [unAduitNum integerValue] == 0) {
//                    [cell.unAduitNumLb setHidden:YES];
//                }else{
//                    [cell.unAduitNumLb setHidden:NO];
//                    if ([unAduitNum integerValue]> 99) {
//                       cell.unAduitNumLb.text = @"N+";
//                    }else{
//                       cell.unAduitNumLb.text = unAduitNum;
//                    }
//                    cell.unAduitNumLb.text = unAduitNum;
//                }
//
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame), lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            }else if (indexPath.row == 6){
//                cell.img1.image = [UIImage imageNamed:@"img_redRecord"];
//                cell.lb1.text = @"红包记录";
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame), lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            }else if (indexPath.row == 7){
//
//
//
//            }else if (indexPath.row == 8){
//                cell.img1.image = [UIImage imageNamed:@"img_share"];
//                cell.lb1.text = @"分享";
//                UILabel *topLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, CGRectGetWidth(self.tableView.frame),lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:topLineLb];
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(border, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame) - border, lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            }else if (indexPath.row == 9){
//                cell.img1.image = [UIImage imageNamed:@"img_aboutUs"];
//                cell.lb1.text = @"关于我们";
//                UILabel *topLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, CGRectGetWidth(self.tableView.frame),lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:topLineLb];
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(border, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame) - border, lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            } else if (indexPath.row == 10){
//                cell.img1.image = [UIImage imageNamed:@"img_suggestion"];
//                cell.lb1.text = @"投诉举报";
//                UILabel *bottomLineLb = ({
//                    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, cellHeight-lineLbHeight, CGRectGetWidth(self.tableView.frame), lineLbHeight)];
//                    lineLabel.backgroundColor = RGBJ(206);
//                    lineLabel;
//                });
//                [cell addSubview:bottomLineLb];
//            }
//
//            return cell;
//        }
//
    if (indexPath.section == 0) {
        headCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"cell1" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[headCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell1"];
        }
        [cell.useIcon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.userModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        NSString *username = [MyTool isNULL:self.userModel.nickName]?self.userModel.phone:self.userModel.nickName;
        cell.userName.text = username;
        if (self.userModel.phone && self.userModel.phone.length > 0) {
            cell.userID.text = self.userModel.phone; //[self.userModel.phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"]
        }else{
            cell.userID.text = self.userModel.phone;
        }
        return cell;
    }else{
        DetailCell2 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"DetailCell2" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[DetailCell2 alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"DetailCell2"];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        NSArray * arr = self.dataSource[indexPath.section];
        cell.lb1.text = arr[indexPath.row];
        cell.img1.image = [UIImage imageNamed:[NSString stringWithFormat:@"mine_%@",arr[indexPath.row]]];
        return cell;
    }
    
    return nil;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 10;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    UIView *view1 = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, 10)];
    view1.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];
    return view1;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{

        if (indexPath.section == 0) {
            [self.navigationController pushViewController:[InfoSetViewController new] animated:YES];
        }else if(indexPath.section == 1){
            ZCZMyWalletController *vc = [ZCZMyWalletController new];
            [self.navigationController pushViewController:vc animated:YES];
        }else if(indexPath.section == 2){
            if (indexPath.row == 0) {
                ZCZAgencyListController *vc = [[ZCZAgencyListController alloc]init];
                [self.navigationController pushViewController: vc animated:YES];
            }else if (indexPath.row == 1) {
                ZCZRedRecordController *vc = [[ZCZRedRecordController alloc]init];
                [self.navigationController pushViewController:vc animated:YES];
            }else{
                QRCodeController * qrCodeVC = [[QRCodeController alloc]init];
                [self.navigationController pushViewController:qrCodeVC animated:YES];
            }
        }else if(indexPath.section == 3){
            if (indexPath.row == 0) {
                ChangePassWordVC *vc = [[ChangePassWordVC alloc]init];
                [self.navigationController pushViewController:vc animated:YES];
            }else if (indexPath.row == 1) {
                EQViewController *vc = [[EQViewController alloc]init];
                vc.url = [NSString stringWithFormat:@"%@%@",mainUrl_Base,@"/api/frontBase/user/aboutOur"];
                vc.navTitle = @"关于我们";
                [self.navigationController pushViewController: vc animated:YES];
            }else{
                ZCZSuggestionController *vc = [ZCZSuggestionController new];
                [self.navigationController pushViewController:vc animated:YES];
            }
        }
            
//        if (indexPath.section == 1) {
//            switch (indexPath.row) {
//                case 0://我的钱包
//                {
//                    ZCZMyWalletController *vc = [ZCZMyWalletController new];
//                    [self.navigationController pushViewController:vc animated:YES];
//                }
//                    break;
//                case 1:
//                {
//
//
//                    break;
//                }
//                case 2://创建房间
//                {
//                    ZCZCreateHomeMainController *vc = [[ZCZCreateHomeMainController alloc]init];
//                    [self.navigationController pushViewController:vc animated:YES];
//                }
//                    break;
//                case 3://代理中心
//                {
//                    if ([self.userModel.proxy integerValue]==0) {
//
//                        NSString *message = [NSString stringWithFormat:@"晋升代理需要扣除%ld元，确定吗?",[_promotionAgencyMoney_XT integerValue] +  [_promotionAgencyMoney_TJR integerValue]];
//                        WS(weakSelf)
//                        [UIAlertView alertWithCallBackBlock:^(NSInteger buttonIndex) {
//                            if (buttonIndex == 1) {
//                                [weakSelf promotionAgencyAction];
//                            }
//                        } title:@"提示" message:message cancelButtonName:@"取消" otherButtonTitles:@"确定", nil];
//
//
//                    }else{
//                        ZCZAgencyCenterController *vc = [[ZCZAgencyCenterController alloc]init];
//                        [self.navigationController pushViewController: vc animated:YES];
//                    }
//                    break;
//                }
//
//                case 4://申请代理
//                {
//                    ZCZApplyAgentController *vc = [[ZCZApplyAgentController alloc]init];
//                    [self.navigationController pushViewController:vc animated:YES];
//                }
//                        break;
//                case 5://我要审核
//                {
//                    ZCZAuditAgencyController *vc = [[ZCZAuditAgencyController alloc]init];
//                    vc.type = type_auditList;
//                    [self.navigationController pushViewController:vc animated:YES];
//                }
//                    break;
//                case 6://红包记录
//                {
//                    ZCZRedRecordController *vc = [[ZCZRedRecordController alloc]init];
//                    [self.navigationController pushViewController:vc animated:YES];
//                }
//                    break;
//                case 7:
//                {
//
//                }
//                    break;
//                case 8://分享
//                {
//                        [self showShareView];
//                }
//                    break;
//                case 9://关于我们
//                {
//                    EQViewController *vc = [[EQViewController alloc]init];
//                    vc.url = [NSString stringWithFormat:@"%@%@",mainUrl_Base,@"/api/frontBase/user/aboutOur"];
//                    vc.navTitle = @"关于我们";
//                    [self.navigationController pushViewController: vc animated:YES];
//                }
//                    break;
//                case 10://投诉举报
//                {
//                    ZCZSuggestionController *vc = [ZCZSuggestionController new];
//                    [self.navigationController pushViewController:vc animated:YES];
//                }
//                    break;
//
//
//
//                default:
//                    break;
//            }
//
//        }
    
}

-(void)createRoom{
    [self.view addSubview:_bgView];
    [self.view bringSubviewToFront:self.createRoomView];
    [UIView animateWithDuration:0.2 animations:^{
        self.createRoomView.y = SHeight*0.21739;
    }];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Tabbar代理方法
-(void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController
{
    if (self.tabBarController.selectedIndex==3) {
//        [self loadData1];
    }
}

//防止通个页面一直点击tabbar 的方法
-(BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController{
    UIViewController *tbselect = tabBarController.selectedViewController;
    if([tbselect isEqual:viewController]){
        return NO;
    }
    return YES;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat sectionHeaderHeight = 40;
    if (scrollView.contentOffset.y <= sectionHeaderHeight && scrollView.contentOffset.y >=0) {
        scrollView.contentInset = UIEdgeInsetsMake(-scrollView.contentOffset.y, 0, 0, 0);
    } else if (scrollView.contentOffset.y >= sectionHeaderHeight) {
        scrollView.contentInset = UIEdgeInsetsMake(-sectionHeaderHeight, 0, 0, 0);
    }
}

#pragma UITextField 代理方法
-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [self.view endEditing:YES];
    return YES;
}

-(BOOL)textFieldShouldBeginEditing:(UITextField *)textField{
    self.createRoomView.y = 50;
    return YES;
}

#pragma mark - 查询特定的数据
-(NSString *)getOnlyStrWithParentCode:(NSString *)parentCode AndItemCode:(NSString *)itemCode withStatus:(NSInteger)status{
    WS(weakSelf)
    [MyAPI AppGetOnlyOneDicWithParentCode:parentCode WithItemCode:itemCode DataSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSString *returnStr = [NSString stringWithFormat:@"%@",[dic objectForKey:obj_Paramter]];
            NSLog(@"%@",returnStr);
            
            if (status == 0) {
                weakSelf.promotionAgencyMoney_XT = returnStr;
            }else{
                weakSelf.promotionAgencyMoney_TJR = returnStr;
            }
            [weakSelf.tableView reloadData];
        }else{
            //            return @"";
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showSuccess:@"请求失败,请稍后重试"];
        [weakSelf hideHud];
    }];
    return nil;
}

#pragma mark - 晋升二级代理
-(void)promotionAgencyAction{
    WS(weakSelf)

    [MyAPI AppPromotionAgencyActionWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            [weakSelf showHudInView:self.view hint:@"升级代理中..."];
            
            [[NSNotificationCenter defaultCenter]postNotificationName:mainNoti_PromotionAgency_ReloadHomeData object:nil];
            
             [[NSNotificationCenter defaultCenter]postNotificationName:mainNoti_PromotionAgency_DeleteAllMsgData object:nil];
            
            [weakSelf raloadUserModel];
        }else{
            [MBProgressHUD showError:message];
        }
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
//    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//        [weakSelf hideHud];
//        NSDictionary *dic = (NSDictionary *)json;
//        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//        NSLog(@"---------%@",dic);
//        if ([result isEqualToString:@"0"]){
            ZCZUserModel *model = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
            weakSelf.userModel = model;
            [MyTool saveUserModel:model];
            
            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
            peopleModel.avatarUrl = weakSelf.userModel.avatarUrl;
            peopleModel.userid = weakSelf.userModel.userid;
            peopleModel.nickname = weakSelf.userModel.nickName;
            peopleModel.phone = [MyTool isNULL:weakSelf.userModel.phone]?@"客服":weakSelf.userModel.phone;
            peopleModel.proxy = weakSelf.userModel.proxy;
            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
            
            [weakSelf.tableView reloadData];
//        }else{
//
//            [MBProgressHUD showError:message];
//        }
//    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//        NSLog(@"%@",[error description]);
//    }];
}

#pragma mark - UM分享页面
-(void)showShareView{
    
    
    _shareModel = [ZCZShareModel new];
    _shareModel.title = @"爱信红包";
    _shareModel.desc = @"爱信红包天天红包抢不停，注册就送大红包！";
    _shareModel.thumbs = nil;
        //客户要求必须是域名
    _shareModel.shareUrl = mainUrl_firmBase;

    
    [UMSocialUIManager setPreDefinePlatforms:@[@(UMSocialPlatformType_WechatSession),@(UMSocialPlatformType_WechatTimeLine)]];
    
    
    [UMSocialUIManager showShareMenuViewInWindowWithPlatformSelectionBlock:^(UMSocialPlatformType platformType, NSDictionary *userInfo) {
        
        
        NSLog(@"%@",userInfo);
        
        
          [self shareWebPageToPlatformType:platformType];
    }];
}

- (void)shareWebPageToPlatformType:(UMSocialPlatformType)platformType
{
    if (_shareModel) {
        //创建分享消息对象
        UMSocialMessageObject *messageObject = [UMSocialMessageObject messageObject];
        
        NSString* thumbURL =  _shareModel.thumbs;
        
        if (![thumbURL containsString:@"http"]) {
            thumbURL = main_ImageURLWithDetail(thumbURL);
        }
        UIImage *shareImage = nil;
        if ([MyTool isNULL:_shareModel.thumbs]) {
            shareImage = [UIImage imageNamed:@"icon"];
        }else{
            shareImage = [UIImage imageWithData:[NSData dataWithContentsOfURL:[NSURL URLWithString:thumbURL]]];
        }
        
        UMShareWebpageObject *shareObject = [UMShareWebpageObject shareObjectWithTitle:_shareModel.title descr:_shareModel.desc thumImage:shareImage];
        //设置网页地址
        shareObject.webpageUrl = _shareModel.shareUrl;
        
        //分享消息对象设置分享内容对象
        messageObject.shareObject = shareObject;
        
        //调用分享接口
        [[UMSocialManager defaultManager] shareToPlatform:platformType messageObject:messageObject currentViewController:self completion:^(id data, NSError *error) {
            if (error) {
                UMSocialLogInfo(@"************Share fail with error %@*********",error);
            }else{
                if ([data isKindOfClass:[UMSocialShareResponse class]]) {
                    UMSocialShareResponse *resp = data;
                    //分享结果消息
                    UMSocialLogInfo(@"response message is %@",resp.message);
                    //第三方原始返回的数据
                    UMSocialLogInfo(@"response originalResponse data is %@",resp.originalResponse);
                    
                }else{
                    UMSocialLogInfo(@"response data is %@",data);
                }
            }
            //                [self showPrompt:error.domain];
        }];
        
    }
    
    //    }
}


@end
