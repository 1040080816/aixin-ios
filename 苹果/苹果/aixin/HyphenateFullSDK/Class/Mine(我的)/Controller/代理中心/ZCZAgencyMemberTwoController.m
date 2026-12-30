//
//  ZCZAgencyMemberTwoController.m
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZAgencyMemberTwoController.h"
#import "ZCZAgencyMemberCell.h"
#import "ZCZAgencyMemberModel.h"


@interface ZCZAgencyMemberTwoController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZAgencyMemberModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;


@end

@implementation ZCZAgencyMemberTwoController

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
//    count = 0;
//    createTime = "2018-01-02 15:22:05";
//    credit = 0;
//    freezeMoney = 0;
//    funMoney = 0;
//    gender = 0;
//    id = 77;
//    inviteCode = 000077;
//    isPayPsd = 0;
//    nickname = "\U4e0e\U65a4\U65a4\U8ba1\U8f83";
//    openid = "";
//    password = 8bed53cfe61f0bc34f53abcd8a71f183;
//    phone = 18056096066;
//    proxy = 2;
//    proxyInviteCode = "";
//    proxyOne = 72;
//    proxyTwo = 0;
//    qrCode = "";
//    recommendPhone = "";
//    recommendUserId = 72;
//    robot = 0;
//    signature = "";
//    state = "";
//    status = 0;
    ZCZAgencyMemberModel *model  = [ZCZAgencyMemberModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    
    static NSString *CellIdentifier = @"ZCZAgencyMemberCell";
    ZCZAgencyMemberCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    [cell.cellIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    cell.cellTitleLb.text = model.nickname;
    cell.cellSubTitleLb.text = [model.phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
    
    if ([model.proxy isEqualToString:@"2"]) {
        cell.cellCenterLb.text = [NSString stringWithFormat:@"%@ 注册",model.createTime];
        cell.cellDetailLb.text = [NSString stringWithFormat:@"玩家:%@个\n推荐码:%@",model.count,model.inviteCode];
    }else{
        cell.cellCenterLb.text = @"";
         cell.cellDetailLb.text = [NSString stringWithFormat:@"%@ 注册",model.createTime];
    }
    
   
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}



#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
    
    WS(weakSelf)
  [MyAPI AppProxyAndUserDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithProxy:_proxy withSearch:@"" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
            
            NSArray<ZCZAgencyMemberModel *>  *dataArr = [ZCZAgencyMemberModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
            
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
