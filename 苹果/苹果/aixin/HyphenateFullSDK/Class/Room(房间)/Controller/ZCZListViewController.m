//
//  ZCZListViewController.m
//  hongbao
//
//  Created by admin on 2017/11/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZListViewController.h"
#import "ZCZListFriendModel.h"
#import "ZCZListHeadCell.h"
#import "ZCZListNormalCell.h"
#import "AppDelegate+EaseMob.h"

@interface ZCZListViewController ()<UITableViewDelegate,UITableViewDataSource>


@property (nonatomic,strong) NSMutableArray<ZCZListFriendModel *> *dataSource;
@property (nonatomic,strong) NSMutableArray *dataSourceImage;
@property (nonatomic,assign) NSInteger pageIndex;

@property (nonatomic,strong) NSMutableArray *userlist;
@end

@implementation ZCZListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"积分排行";
//    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
//    MError *error = nil;
    NSArray *userlist = [[EMClient sharedClient].contactManager getContacts];
//    if (!error) {
        NSLog(@"获取成功 -- %@",userlist);
    _userlist = [NSMutableArray array];
    [_userlist addObjectsFromArray:userlist];
//    }
    
    [self getUserListData];
 
    
    self.userIV.layer.masksToBounds = YES;
    self.userIV.layer.cornerRadius = self.userIV.frame.size.height/2;
    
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
    if (indexPath.row == 0) {
        return 120;
    }
    return 60;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ZCZListFriendModel *model  = [ZCZListFriendModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    

    if (indexPath.row == 0) {
        static NSString *CellIdentifier = @"ZCZListHeadCell";
        ZCZListHeadCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        cell.indexPath = indexPath;
        cell.cellRankingLb.text = [NSString stringWithFormat:@"NO.%@",model.rownum];
        [cell.cellIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"tab11"]];
        cell.cellNameLb.text = model.nickname;
        
        cell.cellEarningsLb.text = [NSString stringWithFormat:@"积分：%.f",[model.credit floatValue]];
        [_userlist enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            NSString *userId = [NSString stringWithFormat:@"%@",obj];
            if ([userId isEqualToString:model.userId]) {
                [cell.cellAddFriendBtn setHidden:YES];
            }
        }];
        if ([model.userId isEqualToString:self.userModel.userid]) {
            [cell.cellAddFriendBtn setHidden:YES];
        }
        WS(weakSelf)
        cell.listHeadCellBlock_addFriendAction = ^(NSIndexPath *indexPath) {
            [weakSelf addFriendAction:indexPath.row];
        };
        
        return cell;
    }else{
        static NSString *CellIdentifier = @"ZCZListNormalCell";
        ZCZListNormalCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        cell.indexPath = indexPath;
        cell.cellRankingLb.text = [NSString stringWithFormat:@"NO.%@",model.rownum];
        [cell.cellIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"tab11"]];
        cell.cellNameLb.text = model.nickname;
        cell.cellEarningsLb.text = [NSString stringWithFormat:@"积分：%.f",[model.credit floatValue]];
        [_userlist enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            NSString *userId = [NSString stringWithFormat:@"%@",obj];
            if ([userId isEqualToString:model.userId]) {
                [cell.cellAddfriendsBtn setHidden:YES];
            }
        }];
        if ([model.userId isEqualToString:self.userModel.userid]) {
             [cell.cellAddfriendsBtn setHidden:YES];
        }
        WS(weakSelf)
        cell.listNormalCellBlock_addFriendAction = ^(NSIndexPath *indexPath) {
            [weakSelf addFriendAction:indexPath.row];
        };
        return cell;
    }
}


-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{

}


#pragma mark - 加好友
-(void)addFriendAction:(NSInteger)row{
    ZCZListFriendModel *model  = [ZCZListFriendModel mj_objectWithKeyValues:_dataSource[row]];
    EMError *error = [[EMClient sharedClient].contactManager addContact:model.userId message:@"我想加您为好友"];
    if (!error) {
        NSLog(@"添加成功");
        [self.userlist addObject:model.userId];
        [self.tableView reloadData];
    }
    
//    WS(weakSelf)
//    [MyAPI AppAddFriendWithFriendId:model.userId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//        NSDictionary *dic = (NSDictionary *)json;
//        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//        NSLog(@"---------%@",dic);
//        if ([result isEqualToString:@"0"]){
//            [weakSelf.userlist addObject:model.userId];
//            [weakSelf.tableView reloadData];
//        }else{
//            [MBProgressHUD showError:message];
//        }
//    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//        [KVNProgress dismiss];
//        [KVNProgress showErrorWithStatus:@"连接超时"];
//    }];
}

#pragma mark - 获取自己排行
-(void)getUserListData{
    WS(weakSelf)
    [MyAPI AppGetUserListDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        if ([result isEqualToString:@"0"]){
            ZCZListFriendModel *model = [ZCZListFriendModel mj_objectWithKeyValues:[dic objectForKey:@"obj"]];
            weakSelf.userRankingLb.text = [NSString stringWithFormat:@"NO.%@",model.rownum];
            [weakSelf.userIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"tab11"]];
            weakSelf.userNameLb.text = model.nickname;
            weakSelf.userEarningLb.text = [NSString stringWithFormat:@"积分：%.2f",[model.funMoney floatValue]];
            
        }else{
           
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

#pragma mark - 获取排行列表
-(void)getListData:(NSInteger)status{
    
    
    WS(weakSelf)
    [MyAPI AppGetListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
            
            NSArray<ZCZListFriendModel *>  *dataArr = [ZCZListFriendModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:@"obj"]];
            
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
