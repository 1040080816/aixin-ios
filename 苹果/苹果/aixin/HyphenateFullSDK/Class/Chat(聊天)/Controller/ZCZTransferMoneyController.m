//
//  ZCZTransferMoneyController.m
//  hongbao
//
//  Created by admin on 2017/12/22.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZTransferMoneyController.h"
#import "ZCZTransferMoneyListCell.h"
#import "ZCZTransferMoneyModel.h"

@interface ZCZTransferMoneyController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZTransferMoneyModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZTransferMoneyController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"转账记录";
    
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
    return 70;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
   ZCZTransferMoneyModel *model  = [ZCZTransferMoneyModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    
    static NSString *CellIdentifier = @"ZCZTransferMoneyListCell";
    ZCZTransferMoneyListCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    
    if ([model.userId isEqualToString:self.userModel.userid]) {
        [cell.cellIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.friendAvatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
         cell.cellTitleLb.text = [NSString stringWithFormat:@"转账给(%@)",model.friendName];
         cell.cellMoneyLb.text = [NSString stringWithFormat:@"- %.2f%@",[model.money floatValue],moneyStr_normal];
    }else{
        [cell.cellIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
         cell.cellTitleLb.text = [NSString stringWithFormat:@"%@  给您转账",model.friendName];
        cell.cellMoneyLb.text = [NSString stringWithFormat:@"+ %.2f%@",[model.money floatValue],moneyStr_normal];
    }
    
//    cell.cellPoundageLb.text = [NSString stringWithFormat:@"手续费%.2f%@",[model.money floatValue],moneyStr_normal];
    
    cell.cellSubTitleLb.text = model.createTime;
 
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}



#pragma mark - 转账列表
-(void)getListData:(NSInteger)status{
    
    
    WS(weakSelf)
    [MyAPI AppTransferMoneyListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] withFriendUserId:_transferMoneyId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
            NSArray<ZCZTransferMoneyModel *>  *dataArr = [ZCZTransferMoneyModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:@"obj"]];
            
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
        
    } WithFailure:^(NSError * _Nonnull error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}
@end
