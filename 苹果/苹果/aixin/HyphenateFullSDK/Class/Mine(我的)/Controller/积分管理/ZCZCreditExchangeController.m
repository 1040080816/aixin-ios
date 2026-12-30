//
//  ZCZCreditExchangeController.m
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZCreditExchangeController.h"
#import "ZCZCreditExchangeModel.h"
#import "ZCZCreditExchangeCell.h"
#import "ZCZCreditExchangeRecordController.h"

@interface ZCZCreditExchangeController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZCreditExchangeModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@property (nonatomic,strong) UILabel *tableViewHeadLb;

@end

@implementation ZCZCreditExchangeController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"积分兑换";
    
     self.navigationItem.rightBarButtonItem = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeRoundedRect];
        [clickBtn setTitle:@"兑换记录" forState:UIControlStateNormal];
        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:14]];
        
        [clickBtn setBackgroundColor:[UIColor clearColor]];
        [clickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    
        clickBtn.frame = CGRectMake(0, 0, 80, 20);
        WS(weakSelf)
        clickBtn.block = ^(BlockButton *btn) {
            ZCZCreditExchangeRecordController *vc = [[ZCZCreditExchangeRecordController alloc]init];
            [weakSelf.navigationController pushViewController:vc animated:YES];
        };
         UIBarButtonItem * naviButtonItem = [[UIBarButtonItem alloc] initWithCustomView:clickBtn];
         naviButtonItem;
    });

    
    _dataSource = [NSMutableArray array];
    
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    
    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
    __weak typeof(self) weakSelf = self;
    [header setRefreshingBlock:^(void){
        _pageIndex = 1;
        [weakSelf getListData:0];
    }];
    
    self.tableView.mj_header = header;
    
    //下拉刷新
    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        _pageIndex ++;
        [weakSelf getListData:1];
    }];
    
    [_tableView.mj_header beginRefreshing];

}


-(void)initTableViewUI{
    
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.bounces = YES;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.backgroundColor = [UIColor whiteColor];
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
 
    
    self.tableHeadView = ({
        UIView * tableHeaderView = [[UIView alloc]initWithFrame:CGRectMake(0, 0,kScreen_Width,40)];
        
        UILabel *label = [[UILabel alloc]initWithFrame:tableHeaderView.frame];
        label.textAlignment =NSTextAlignmentCenter;
        label.font = [UIFont systemFontOfSize:15];
        label.textColor = [UIColor blackColor];
        label.text = [NSString stringWithFormat:@"%@：%@        积分：%@",moneyStr_normal,self.userModel.funMoney,self.userModel.credit];
        [tableHeaderView addSubview:label];
        _tableViewHeadLb = label;
        
        UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(10, tableHeaderView.frame.size.height-0.5, tableHeaderView.frame.size.width-20, 0.5)];
        lineLabel.backgroundColor = RGBJ(198);
        [tableHeaderView addSubview:lineLabel];
        tableHeaderView;
    });
    
    self.tableView.tableHeaderView = self.tableHeadView;
    
    self.tableFooterView = ({
        UIView * view = [[UIView alloc]initWithFrame:CGRectMake(0, 0,kScreen_Width,[MyAdapter aDapter:160])];
        float ivGap = 20;
        UIImageView *bgIV = [[UIImageView alloc]initWithFrame:CGRectMake(ivGap, ivGap, CGRectGetWidth(view.frame)-ivGap*2, CGRectGetHeight(view.frame)-ivGap*2)];
        bgIV.image = [UIImage imageNamed:@"img_creditBg"];
        [view addSubview:bgIV];
        
        UILabel *title = ({
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(20,0,100,CGRectGetHeight(bgIV.frame)/6)];
            label.textAlignment =NSTextAlignmentCenter;
            label.font = [UIFont systemFontOfSize:13];
            label.textColor = [UIColor whiteColor];
            label.text = @"如何获取积分";
            label;
        });
        [bgIV addSubview:title];
        
        
       
        UILabel *contentLb = ({
            float llbGap = 20;
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(llbGap,CGRectGetHeight(bgIV.frame)/6,CGRectGetWidth(bgIV.frame) - 2*llbGap,CGRectGetHeight(bgIV.frame)*5/6)];
            label.textAlignment =NSTextAlignmentLeft;
            label.font = [UIFont systemFontOfSize:15];
            label.textColor = [UIColor whiteColor];
            label.numberOfLines = 0;
            label.text = @"（1）注册就送1000积分。\n（2）每日签到可获得500个积分。\n（3）每日分享一次可获得500个积分。\n（4）密切关注平台通知另有赠送积分活动。";
            label;
        });
        [bgIV addSubview:contentLb];
        
        view;
    });
    self.tableView.tableFooterView = self.tableFooterView;
    
    
}


#pragma -mark TableView
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if(_dataSource==nil||_dataSource.count==0){
        return 0;
    }
    return _dataSource.count;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return [MyAdapter aDapter:145];
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ZCZCreditExchangeModel *model  = [ZCZCreditExchangeModel mj_objectWithKeyValues:_dataSource[indexPath.row]];

    static NSString *CellIdentifier = @"ZCZCreditExchangeCell";
    ZCZCreditExchangeCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    cell.indexPath = indexPath;
    cell.cellCreditLb.text = [NSString stringWithFormat:@"%@积分",model.credit];
    cell.cellMoneyLb.text = [NSString stringWithFormat:@"%@%@",model.money,moneyStr_normal];
    WS(weakSelf)
    cell.creditExchangeCellBlock_ExchangeCreditAction = ^(NSIndexPath *indexPath) {
        ZCZCreditExchangeModel *model  = [ZCZCreditExchangeModel mj_objectWithKeyValues:weakSelf.dataSource[indexPath.row]];
        [weakSelf exchangeCreditWithExchangeId:model.id];
    };
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}


#pragma mark - 兑换积分
-(void)exchangeCreditWithExchangeId:(NSString *)exchangeId{
    [self showHudInView:self.view hint:@"正在兑换"];
    WS(weakSelf)
    [MyAPI AppExchangeCreditWithExchangeId:exchangeId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        if ([result isEqualToString:@"0"]){
            [MBProgressHUD showSuccess:message];
            
            [weakSelf raloadUserModel];
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
         [weakSelf hideHud];
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
            weakSelf.userModel = dAppManager.currentUser;
            weakSelf.tableViewHeadLb.text = [NSString stringWithFormat:@"%@：%@        积分：%@",moneyStr_normal,self.userModel.funMoney,self.userModel.credit];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
}

    
#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
        
        WS(weakSelf)
        [MyAPI AppGetCreditListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [weakSelf.tableView.mj_header endRefreshing];
            [weakSelf.tableView.mj_footer endRefreshing];
            
            NSDictionary *dic = (NSDictionary *)json;
            NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
            NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
            NSLog(@"---------%@",dic);
            
            if ([result isEqualToString:@"0"]){
                if (status == 0) {
                    [weakSelf.dataSource removeAllObjects];
                }
                
                NSArray<ZCZCreditExchangeModel *>  *dataArr = [ZCZCreditExchangeModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:@"obj"]];
                
                if ([MyTool isObjectNULL:dataArr]||dataArr.count==0) {
                    if (weakSelf.dataSource.count == 0) {
                        weakSelf.tableView.tableHeaderView = weakSelf.tableHeadView;
                    }else{
                        weakSelf.tableView.tableHeaderView = nil;
                    }
                    [weakSelf.tableView.mj_footer endRefreshingWithNoMoreData];
                }else{
                    weakSelf.tableView.tableHeaderView = nil;
                    [weakSelf.dataSource addObjectsFromArray:dataArr];
                }
                
                [weakSelf.tableView reloadData];
            }else{
                [MBProgressHUD showError:message];
            }
            
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [KVNProgress dismiss];
            [KVNProgress showErrorWithStatus:@"连接超时"];
        }];
    }

@end
