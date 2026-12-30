//
//  ZCZCreditRecordController.m
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZCreditExchangeRecordController.h"
//#import "ZCZCreditExchangeRecordCell.h"
#import "ZCZRedRecordCell.h"
#import "ZCZCreditExchangeRecordModel.h"

@interface ZCZCreditExchangeRecordController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZCreditExchangeRecordModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZCreditExchangeRecordController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"兑换记录";
    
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
    
    ZCZCreditExchangeRecordModel *model  = [ZCZCreditExchangeRecordModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    
    static NSString *CellIdentifier = @"ZCZRedRecordCell";
    ZCZRedRecordCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    
    cell.cellNameLb.text = @"积分兑换";
    cell.cellMoneyLb.text = [NSString stringWithFormat:@"获得%@%@",model.money,moneyStr_normal];
    cell.cellTimeLb.text = model.createTime;
    cell.cellDetailMsgLb.text = [NSString stringWithFormat:@"使用%@积分",model.credit];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}



#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
    
    
    WS(weakSelf)
    [MyAPI AppGetExchangeListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
            NSArray<ZCZCreditExchangeRecordModel *>  *dataArr = [ZCZCreditExchangeRecordModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:@"obj"]];
            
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
