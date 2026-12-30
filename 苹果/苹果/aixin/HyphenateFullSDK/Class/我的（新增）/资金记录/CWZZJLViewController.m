//
//  CWZZJLViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWZZJLViewController.h"
#import "ZCZTransferMoneyModel.h"

@interface CWZZJLViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    
}
@property (nonatomic,strong) UITableView* tabView;
@property (nonatomic,strong) NSMutableArray *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation CWZZJLViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"转账记录";
    
    _dataSource=[NSMutableArray array];
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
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
        [weakSelf getListData:weakSelf.pageIndex];
    }];
    
    [_tabView.mj_header beginRefreshing];
    
    // Do any additional setup after loading the view from its nib.
}

-(void)getListData:(NSInteger)status{
    WS(weakSelf)
    [MyAPI AppTransferMoneyListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] withFriendUserId:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
    
    NSDictionary * dict = _dataSource[indexPath.row];
    
    UILabel* timeLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH/4.0, 50)];
    NSString * time = [NSString stringWithFormat:@"%@",[MyTool timeIntervalSince1970Format:[dict[@"createTime"] integerValue]/1000]];
    time = [time stringByReplacingOccurrencesOfString:@" " withString:@"\n"];
    timeLabel.text=time;
    timeLabel.font=[UIFont systemFontOfSize:11.0f];
    timeLabel.textColor=DH_Color_UIColorFromRGB(0x999999);
    timeLabel.numberOfLines = 2;
    timeLabel.textAlignment = NSTextAlignmentCenter;
    [cell.contentView addSubview:timeLabel];
    
    UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/4.0, 0, SCREEN_WIDTH/4.0, 50)];
    label.font=[UIFont systemFontOfSize:11.0f];
    label.textColor=DH_Color_UIColorFromRGB(0x999999);
    label.text = dict[@"transferNickName"];
    label.numberOfLines = 2;
    label.textAlignment = NSTextAlignmentCenter;
    [cell.contentView addSubview:label];
    
    UILabel* label1=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2.0, 0, SCREEN_WIDTH/4.0, 50)];
    label1.font=[UIFont systemFontOfSize:11.0f];
    label1.textColor=DH_Color_UIColorFromRGB(0x999999);
    if ([dict[@"transferType"] integerValue] == 1) {
        label1.text = [NSString stringWithFormat:@"+%0.2f元",[dict[@"money"] floatValue]];
    }else{
        label1.text = [NSString stringWithFormat:@"-%0.2f元",[dict[@"money"] floatValue]];
    }
    label1.numberOfLines = 2;
    label1.textAlignment = NSTextAlignmentCenter;
    [cell.contentView addSubview:label1];
    
    
    UILabel* label2=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH*3/4.0, 0, SCREEN_WIDTH/4.0, 50)];
    label2.font=[UIFont systemFontOfSize:11.0f];
    label2.textColor=DH_Color_UIColorFromRGB(0x999999);
    label2.text = [dict[@"transferType"] integerValue] == 1 ? @"转入" : @"转出";
    label2.numberOfLines = 2;
    label2.textAlignment = NSTextAlignmentCenter;
    [cell.contentView addSubview:label2];
    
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
