//
//  CWTXJLViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWTXJLViewController.h"
#import "ZCZMyWalletModel.h"

@interface CWTXJLViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    
}
@property (nonatomic,strong) UITableView* tabView;
@property (nonatomic,strong) NSMutableArray *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation CWTXJLViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"提现记录";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    _dataSource=[NSMutableArray array];
    
    [self createTabView];
    
    _pageIndex = 1;
    [_tabView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    
    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
    __weak typeof(self) weakSelf = self;
    [header setRefreshingBlock:^(void){
        [weakSelf getListData:1];
    }];
    
    _tabView.mj_header = header;
    
    //下拉刷新
    _tabView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        [weakSelf getListData:weakSelf.pageIndex+1];
    }];
    
    [_tabView.mj_header beginRefreshing];
    
    // Do any additional setup after loading the view from its nib.
}

-(void)getListData:(NSInteger)status{
    
    WS(weakSelf)
    [MyAPI AppRechargeAndWithdrawalsWithType:@"2" WithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [_tabView.mj_header endRefreshing];
        [_tabView.mj_footer endRefreshing];
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            DHObjectListModel * obj = retmodel.retData;
            if (status == 1) {
                weakSelf.dataSource = [NSMutableArray arrayWithArray:obj.list];
            }else{
                [weakSelf.dataSource addObjectsFromArray:obj.list];
            }
            if (obj.isLastPage) {
                [weakSelf.tabView.mj_footer endRefreshingWithNoMoreData];
            }
            weakSelf.pageIndex = status;
            [weakSelf.tabView reloadData];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [_tabView.mj_header endRefreshing];
        [_tabView.mj_footer endRefreshing];
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 40, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight-40)];
    _tabView.backgroundColor=[UIColor whiteColor];
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(_dataSource==nil||_dataSource.count==0){
        return 0;
    }
    return _dataSource.count;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

-   (UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* strID=@"cellID";
    
    UITableViewCell* cell=[tableView dequeueReusableCellWithIdentifier:nil];
    if (cell==nil) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:strID];
    }
    cell.selectionStyle=NO;
    
    NSDictionary *dict  = _dataSource[indexPath.row];
    
    UILabel* timeLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH/3.0, 50)];
    NSString * time = [NSString stringWithFormat:@"%@",[MyTool timeIntervalSince1970Format:[dict[@"createTime"] integerValue]/1000]];
    time = [time stringByReplacingOccurrencesOfString:@" " withString:@"\n"];
    timeLabel.text=time;
    timeLabel.font=[UIFont systemFontOfSize:11.0f];
    timeLabel.textColor=DH_Color_UIColorFromRGB(0x999999);
    [cell.contentView addSubview:timeLabel];
    timeLabel.textAlignment = NSTextAlignmentCenter;
    timeLabel.numberOfLines = 2;
    
    UILabel* statusLabel=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH*2/3.0, 0, SCREEN_WIDTH/3.0, 50)];
    statusLabel.textAlignment=NSTextAlignmentCenter;
    statusLabel.font=[UIFont systemFontOfSize:11.0f];
    statusLabel.textColor=DH_Color_UIColorFromRGB(0x999999);
    statusLabel.numberOfLines = 2;
    NSInteger status = [dict[@"status"] integerValue];
    if (status == 1) {
        statusLabel.text=@"审核成功";
    }
    else if (status == 2)
    {
        statusLabel.text=@"审核失败";
    }
    else
    {
        statusLabel.text=@"待审核";
    }
    [cell.contentView addSubview:statusLabel];
    
    UILabel* priceLabel=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/3.0, 0, SCREEN_WIDTH/3.0, 50)];
    priceLabel.textAlignment=NSTextAlignmentRight;
    priceLabel.text=[NSString stringWithFormat:@"￥%.2f",[dict[@"money"] floatValue]];
    priceLabel.textColor=DH_Color_UIColorFromRGB(0x999999);
    priceLabel.font=[UIFont systemFontOfSize:11.0f];
    priceLabel.textAlignment = NSTextAlignmentCenter;
    priceLabel.numberOfLines = 2;
    [cell.contentView addSubview:priceLabel];
    
    return cell;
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
