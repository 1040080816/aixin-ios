//
//  ZCZAgencyListController.m
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZAgencyListController.h"
#import "ZCZAgencyListCell.h"
#import "ZCZAgencyListModel.h"
#import "ZCZAgencyMemberCell.h"

#import "ZCZAgencyMemberController.h"

@interface ZCZAgencyListController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZAgencyListController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"我的收益";
    
    _dataSource = [NSMutableArray array];
    
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    
    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
    __weak typeof(self) weakSelf = self;
    [header setRefreshingBlock:^(void){
        _pageIndex = 1;
        [weakSelf getListData:0];
        [weakSelf getMonthMoney];
    }];
    
    self.tableView.mj_header = header;
    
    //下拉刷新
    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        _pageIndex ++;
        [weakSelf getListData:1];
    }];
    
    [_tableView.mj_header beginRefreshing];
    
    [self getMonthMoney];
    
    UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
    rightBtn.title = @"我的团队";
    rightBtn.target = self;
    rightBtn.action = @selector(myTuiJianMethod);
    self.navigationItem.rightBarButtonItem = rightBtn;
}

-   (void)getMonthMoney
{
    [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/user/monthMoney",mainUrl_Base] params:nil success:^(NSURLSessionDataTask * _Nullable task, id  _Nullable responseObject) {
        NSDictionary* dic=responseObject;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:responseObject];

        if ([[NSString stringWithFormat:@"%@",retmodel.retData] rangeOfString:@"."].location == NSNotFound) {
            NSLog(@"string 不存在 martin");
        } else {
            self.priceLabel.text=[NSString stringWithFormat:@"%@元",retmodel.retData];
        }
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nullable error) {
        NSLog(@"taskDescription = %@",error.localizedDescription);
    }];
}

-(void)myTuiJianMethod{
    ZCZAgencyMemberController * memberVC = [[ZCZAgencyMemberController alloc]init];
    [self.navigationController pushViewController:memberVC animated:YES];
}

-(void)initTableViewUI{
    
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.bounces = YES;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.backgroundColor = [UIColor whiteColor];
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
    return [MyAdapter aDapter:60];
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dict  = self.dataSource[indexPath.row];
    
    static NSString *CellIdentifier = @"ZCZAgencyMemberCell";
    ZCZAgencyMemberCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    cell.cellDetailLb.text = [NSString stringWithFormat:@"金额：%.2f元",[dict[@"money"] floatValue]];
    
    [cell.cellIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(dict[@"userImg"])] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    cell.cellTitleLb.text = dict[@"nickName"];
    cell.cellSubTitleLb.text = [dict[@"userPhone"] stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
    
    cell.cellCenterLb.text = [NSString stringWithFormat:@"%@ 注册",dict[@"regiterTime"]];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}

#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
    WS(weakSelf)
    [MyAPI AppRecommendIncomeListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf.tableView.mj_header endRefreshing];
        [weakSelf.tableView.mj_footer endRefreshing];
        
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            if (status == 0) {
                [weakSelf.dataSource removeAllObjects];
            }
            
            
            NSArray* array=retmodel.retData;
            if (array.count>0) {
                for (NSDictionary* dict in array) {
                    [weakSelf.dataSource addObject:dict];
                }
            }
            
            if ([MyTool isObjectNULL:weakSelf.dataSource]||weakSelf.dataSource.count==0) {
                if (weakSelf.dataSource.count == 0) {
                    weakSelf.tableView.tableHeaderView = weakSelf.tableHeadView;
                }else{
                    weakSelf.tableView.tableHeaderView = nil;
                }
                [weakSelf.tableView.mj_footer endRefreshingWithNoMoreData];
            }else{
                weakSelf.tableView.tableHeaderView = nil;
            }
            
            [weakSelf.tableView reloadData];
        }else{
            [MBProgressHUD showError:message];
        }
        
    } WithFailure:^(NSError * _Nonnull error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

@end
