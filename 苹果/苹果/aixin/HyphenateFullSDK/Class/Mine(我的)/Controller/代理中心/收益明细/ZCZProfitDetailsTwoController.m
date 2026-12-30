//
//  ZCZProfitDetailsTwoController.m
//  hongbao
//
//  Created by admin on 2018/1/9.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZProfitDetailsTwoController.h"
#import "ZCZAgencyListModel.h"
#import "ZCZAgencyMemberCell.h"

@interface ZCZProfitDetailsTwoController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZAgencyListModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZProfitDetailsTwoController

- (void)viewDidLoad {
    [super viewDidLoad];
    _dataSource = [NSMutableArray array];
    [self initTableViewUI];
    
    _pageIndex = 1;
    
    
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

   ZCZAgencyListModel *model  = [ZCZAgencyListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    static NSString *CellIdentifier = @"ZCZAgencyMemberCell";
    ZCZAgencyMemberCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
//    cell.cellDetailLb.text = [NSString stringWithFormat:@"手续费(2%%)\n金额:%.2f",[model.money floatValue]];
        cell.cellDetailLb.text = [NSString stringWithFormat:@"金额:%.2f",[model.money floatValue]];
    [cell.cellIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    cell.cellTitleLb.text = model.nickname;
    cell.cellSubTitleLb.text = [model.phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
    
    cell.cellCenterLb.text = [NSString stringWithFormat:@"%@ 注册",model.createTime];
    
    return cell;

}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}



#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
    NSString *proxy = self.userModel.proxy;
    NSString *type = nil;
    if ([proxy isEqualToString:@"1"]) {
        if (_selectedRow == 0) {
            type = @"2";
        }else{
            type = @"1";
        }
    }else{
        type = @"3";
    }
    WS(weakSelf)
    [MyAPI AppRecommendIncomeListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] withDateType:_dateType withType:type WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
    
            
            NSArray<ZCZAgencyListModel *>  *dataArr = [ZCZAgencyListModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
            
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
