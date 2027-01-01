//
//  CWMineViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/18.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWMineViewController.h"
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
#import "CWAdministrationViewController.h"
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


#import <UShareUI/UShareUI.h>

#import "ZCZShareModel.h"
#import "ChangePassWordVC.h"
#import "QRCodeController.h"
#import "ZCZAgencyListController.h"
#import "CWWithdrawalViewController.h"
#import "CWCardViewController.h"
#import "CWWalletViewController.h"
#import "CWProfitViewController.h"
#import "CWSetViewController.h"
#import "CWEWMViewController.h"
#import "CWKEFUCenterVC.h"
#import "CWKEFUViewController.h"

#import "ZCZAlipayCertificationController.h"

#import "DHRealNameVC.h"
#import "DHZJJLVC.h"

@interface CWMineViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    UITableView* _tabView;
    
    NSArray* _titleArr;
    
    NSArray* _imageArr;
    
    UILabel* _nameLabel;
    
    UILabel* _phoneLabel;
    
    UIButton* _vipBtn;
    
    UIImageView* _iconView;
    
    UILabel* _moneyLabel;
}
@end

@implementation CWMineViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = DH_Color_UIColorFromRGB(0xf7f7f7);
    
    _iconView=[[UIImageView alloc] initWithFrame:CGRectMake(15, 10, 60, 60)];
    _iconView.layer.cornerRadius=3.0f;
    _iconView.layer.masksToBounds=YES;
    
    _nameLabel=[[UILabel alloc] initWithFrame:CGRectMake(85, 15, SCREEN_WIDTH/2, 20)];
    _nameLabel.text=@"我的ID";
    _nameLabel.textColor=RGBA(70, 70, 70, 1);
    
    _phoneLabel=[[UILabel alloc] initWithFrame:CGRectMake(85, 45, SCREEN_WIDTH/2, 20)];
    _phoneLabel.font=[MyTool FONT:15];
    _phoneLabel.text=@"爱信号：";
    _phoneLabel.textColor=RGBA(70, 70, 70, 1);
    
    _imageArr=@[@[@"qianbao"],@[@"tx"],@[@"zhgl",@"td",@"erweimashengc",@"qunliao"],@[@"shez"]];
    _titleArr=@[@[@"钱包"],@[@"提现"],@[@"账号管理",@"我的代理团队",@"代理二维码生成",@"创建房间"],@[@"设置"]];
    
    [self createTabView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_TabBarHeight)];
    _tabView.backgroundColor=[UIColor clearColor];
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    _tabView.separatorStyle=NO;
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 5;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section==3) {
        return 4;
    }
    return 1;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section==0) {
        return 80;
    }
    return 50;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 10;
}

-   (UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView* vv=[[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 10)];
    vv.backgroundColor=[UIColor clearColor];
    return vv;
}

-   (UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* strID=@"cellid";
    
    UITableViewCell* cell=[tableView dequeueReusableCellWithIdentifier:nil];
    if (cell==nil) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:strID];
    }
    cell.selectionStyle=NO;
    cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
    
    if (indexPath.section==0) {
        [cell.contentView addSubview:_iconView];
        [cell.contentView addSubview:_nameLabel];
        [cell.contentView addSubview:_phoneLabel];
        
        UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-55, 30, 20, 20)];
        iView.image=[UIImage imageNamed:@"erweima"];
        [cell.contentView addSubview:iView];
    }
    else
    {
        cell.imageView.image=[UIImage imageNamed:_imageArr[indexPath.section-1][indexPath.row]];
        cell.textLabel.text=_titleArr[indexPath.section-1][indexPath.row];
        cell.textLabel.textColor=RGBA(70, 70, 70, 1);
        
        if (indexPath.section==3) {
            if (indexPath.row!=3) {
                UIView* line=[[UIView alloc] initWithFrame:CGRectMake(0, 49, SCREEN_WIDTH, 0.5)];
                line.backgroundColor=RGBA(242, 242, 242, 1);
                [cell.contentView addSubview:line];
            }
        }
    }
    
    return cell;
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section==0) {
        [self.navigationController pushViewController:[InfoSetViewController new] animated:YES];
    }
    else if (indexPath.section==1)
    {
        [self.navigationController pushViewController:[ZCZMyWalletController new] animated:YES];
    }
    else if (indexPath.section==2)
    {
        [self.navigationController pushViewController:[CWWithdrawalViewController new] animated:YES];
    }
    else if (indexPath.section==3)
    {
        if (indexPath.row==0) {
            [self.navigationController pushViewController:[CWAdministrationViewController new] animated:YES];
        }
        else if (indexPath.row==1)
        {
            //推荐
            [self.navigationController pushViewController:[CWProfitViewController new] animated:YES];
        }
        else if (indexPath.row==2)
        {
            ZCZMianWebViewController *vc = [[ ZCZMianWebViewController alloc]init];
            vc.title = @"推广海报";
            [self.navigationController pushViewController:vc animated:YES];
        }
        else
        {
            [self.navigationController pushViewController:[ZCZCreateHomeMainController new] animated:YES];
        }
    }
    else
    {
        //设置
        CWSetViewController * set = [[CWSetViewController alloc]init];
        [self.navigationController pushViewController:set animated:YES];
    }
}

-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
            
            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
            peopleModel.avatarUrl = dAppManager.currentUser.avatarUrl;
            peopleModel.userid = dAppManager.currentUser.userid;
            peopleModel.nickname = dAppManager.currentUser.nickName;
            peopleModel.phone = dAppManager.currentUser.phone;
            peopleModel.proxy = dAppManager.currentUser.proxy;
            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
            
            _phoneLabel.text = [NSString stringWithFormat:@"爱信号：%@",dAppManager.currentUser.phone];
            _nameLabel.text = [NSString stringWithFormat:@"%@",dAppManager.currentUser.nickName];
            [_iconView sd_setImageWithURL:[NSURL URLWithString:dAppManager.currentUser.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            
//            weakSelf.userMoneyLB.text = [NSString stringWithFormat:@"¥ %0.2f",dAppManager.currentUser.money];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/getAccount",mainUrl_Base] Param:nil Result:^(id obj, id  _Nullable responseObject) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            if (retmodel.retData) {
                [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
                [dAppManager saveToUSERDEFAULT];
                NSLog(@"===getAccountInfo:%@",dAppManager.currentUser.mj_keyValues);
            }
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self raloadUserModel];
}

#pragma mark - 余额

- (IBAction)moneyMethod:(UIButton *)sender {
    if (sender.tag == 100) {
        //转账
        [[NSNotificationCenter defaultCenter] postNotificationName:@"updateMessage" object:nil];
        [self.navigationController popViewControllerAnimated:YES];
    }else if (sender.tag == 101) {
        //充值
        ZCZMianWebViewController *vc = [[ ZCZMianWebViewController alloc]init];
        vc.title = @"充值";
        [self.navigationController pushViewController:vc animated:YES];
    }else if (sender.tag == 102) {
        //提现
        CWWithdrawalViewController *vc = [CWWithdrawalViewController new];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (IBAction)zjjlMethod:(id)sender {
    [self.navigationController pushViewController:[DHZJJLVC new] animated:YES];
}


- (IBAction)otherMethod:(UIControl *)sender {
    if (sender.tag == 100) {
        //推荐
        [self.navigationController pushViewController:[CWProfitViewController new] animated:YES];
    }else if (sender.tag == 101) {
        //银行卡
        ZCZAlipayCertificationController *vc = [ZCZAlipayCertificationController new];
        vc.isAlipayCertification = 2;
        [self.navigationController pushViewController:vc animated:YES];
    }else if (sender.tag == 102) {
        //支付宝
        ZCZAlipayCertificationController *vc = [ZCZAlipayCertificationController new];
        vc.isAlipayCertification = 1;
        [self.navigationController pushViewController:vc animated:YES];
    }else if (sender.tag == 103) {
        //推广海报
        //充值
        ZCZMianWebViewController *vc = [[ ZCZMianWebViewController alloc]init];
        vc.title = @"推广海报";
        [self.navigationController pushViewController:vc animated:YES];
    }else if (sender.tag == 104) {
        //客服中心
        [self.navigationController pushViewController:[CWKEFUViewController new] animated:YES];
    }else if (sender.tag == 105) {
        //设置
        CWSetViewController * set = [[CWSetViewController alloc]init];
        [self.navigationController pushViewController:set animated:YES];
    }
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
