//
//  ZCZRedRecordController.m
//  hongbao
//
//  Created by admin on 2017/12/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZRedRecordController.h"
#import "ZCZRedRecordModel.h"
#import "ZCZRedRecordCell.h"

@interface ZCZRedRecordController ()<UITableViewDelegate,UITableViewDataSource>


@property (nonatomic,strong) NSMutableArray *dataSource;
@property (nonatomic,strong) NSMutableArray *dataSourceImage;
@property (nonatomic,assign) NSInteger pageIndex;

@property (nonatomic,strong) NSMutableArray *userlist;
@end

@implementation ZCZRedRecordController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"红包记录";
    
    
    _dataSource = [NSMutableArray array];
    
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    
    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
    __weak typeof(self) weakSelf = self;
    [header setRefreshingBlock:^(void){
        [weakSelf getListData:1];
    }];
    
    self.tableView.mj_header = header;
    
    //下拉刷新
    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        [weakSelf getListData:weakSelf.pageIndex+1];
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

    return 50;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{

    ZCZRedRecordModel *model  = [ZCZRedRecordModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    static NSString *CellIdentifier = @"ZCZRedRecordCell";
    ZCZRedRecordCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    
//    money = "7.94\U8da3\U5e01";
//    name = "\U7ea2\U5305\U5bf9\U6218";
//    time = "2017-12-28 11:55:50";
    NSDictionary *dict  = _dataSource[indexPath.row];
    NSString * time = [NSString stringWithFormat:@"%@",[MyTool timeIntervalSince1970Format:[dict[@"createTime"] integerValue]/1000]];
    time = [time stringByReplacingOccurrencesOfString:@" " withString:@"\n"];
    cell.cellTimeLb.text = time;
    cell.cellMoneyLb.text = [NSString stringWithFormat:@"%.2f",[dict[@"money"] floatValue]];
    NSMutableString * mustr = [[NSMutableString alloc]init];
    cell.cellServiceMoneyLb.text = [NSString stringWithFormat:@"%@",dict[@"description"]];
    return cell;
}


-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}


#pragma mark - 获取红包记录
-(void)getListData:(NSInteger)status{
    WS(weakSelf)
    [MyAPI AppRedRecordDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf.tableView.mj_header endRefreshing];
        [weakSelf.tableView.mj_footer endRefreshing];
        
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            DHObjectListModel * obj = retmodel.retData;
            if (status == 1) {
                weakSelf.dataSource = [NSMutableArray arrayWithArray:obj.list];
            }else{
                [weakSelf.dataSource addObjectsFromArray:obj.list];
            }
            if (obj.isLastPage) {
                [weakSelf.tableView.mj_footer endRefreshingWithNoMoreData];
            }
            weakSelf.pageIndex = status;
            [weakSelf.tableView reloadData];
            [[NSNotificationCenter defaultCenter] postNotificationName:@"RedPacketRecordDidReload" object:nil];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [weakSelf.tableView.mj_header endRefreshing];
        [weakSelf.tableView.mj_footer endRefreshing];
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
}


@end
