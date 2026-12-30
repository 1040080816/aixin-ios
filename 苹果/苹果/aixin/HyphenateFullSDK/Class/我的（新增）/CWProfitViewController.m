//
//  CWProfitViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWProfitViewController.h"
#import "CWTeamViewController.h"

@interface CWProfitViewController ()<UITableViewDataSource,UITableViewDelegate>
{
    UILabel* _moneyLabel;
    
    UILabel* _allMoneyLabel;
    
    UILabel* _personLabel;
}
@property (nonatomic,strong) UITableView * tabView;
@property (nonatomic,strong) NSMutableArray* dataArr;
@property (nonatomic,assign) NSInteger pageIndex;
@end

@implementation CWProfitViewController

-(NSMutableArray *)dataArr{
    if (!_dataArr) {
        _dataArr = [NSMutableArray array];
    }
    return _dataArr;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"我的代理团队";
    
    UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
    rightBtn.title = @"推荐列表";
    rightBtn.target = self;
    rightBtn.action = @selector(myTuiJianMethod);
    self.navigationItem.rightBarButtonItem = rightBtn;
    
    self.view.backgroundColor=[UIColor whiteColor];
    
    [self getProfitData];
    _dataArr=[NSMutableArray array];
    
    _pageIndex = 1;
    
    [self createView];
    
    [self createTabView];
    
    [self getAllPeople];
    
     WS(weakSelf)
    _tabView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        [weakSelf getListData:1];
    }];
    //下拉刷新
    _tabView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        [weakSelf getListData:weakSelf.pageIndex+1];
    }];
    
    [_tabView.mj_header beginRefreshing];
    
    // Do any additional setup after loading the view from its nib.
}

#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
    WS(weakSelf)
    [MyAPI AppRecommendIncomeListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf.tabView.mj_header endRefreshing];
        [weakSelf.tabView.mj_footer endRefreshing];
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            DHObjectListModel * obj = retmodel.retData;
            if (status == 1) {
                weakSelf.dataArr = [NSMutableArray arrayWithArray:obj.list];
            }else{
                [weakSelf.dataArr addObjectsFromArray:[NSMutableArray arrayWithArray:obj.list]];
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
        [weakSelf.tabView.mj_header endRefreshing];
        [weakSelf.tabView.mj_footer endRefreshing];
        [SVProgressHUD showErrorWithStatus:@"请求超时"];
    }];
}

#pragma mark - 获取代理收益
-(void)getProfitData{
    WS(weakSelf)
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/award/getTodayAndMonthAward",mainUrl_Base] Param:nil Result:^(id obj, id  _Nullable responseObject) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            float dayp = [retmodel.retData[@"todayAward"] floatValue];
            
            NSString* testString=[NSString stringWithFormat:@"今日收益%0.2f元",dayp];
            NSMutableAttributedString  *setString = [[NSMutableAttributedString alloc] initWithString:testString];
            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            [paragraphStyle setAlignment:NSTextAlignmentCenter];
            [setString  addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [testString length])];
            NSUInteger firstLoc = [[setString string] rangeOfString:@"益"].location;
            // 需要改变的最后一个文字的位置
            NSRange rang = [[setString string] rangeOfString:@"元" options:NSBackwardsSearch] ;
            NSUInteger secondLoc = rang.location;
            NSRange range = NSMakeRange(firstLoc+1, secondLoc - firstLoc-1);
            [setString addAttribute:NSForegroundColorAttributeName value:DH_UIColorFromRGB(0xF13C27) range:range];
            [_moneyLabel setAttributedText:setString];
            
            
            float monthp = [retmodel.retData[@"monthAward"] floatValue];
            NSString* testStrin=[NSString stringWithFormat:@"月总收益%0.2f元",monthp];
            NSMutableAttributedString  *setStrin = [[NSMutableAttributedString alloc] initWithString:testStrin];
            NSMutableParagraphStyle *paragraphStyl = [[NSMutableParagraphStyle alloc] init];
            [paragraphStyl setAlignment:NSTextAlignmentCenter];
            [setStrin  addAttribute:NSParagraphStyleAttributeName value:paragraphStyl range:NSMakeRange(0, [testStrin length])];
            NSUInteger firstLo = [[setStrin string] rangeOfString:@"益"].location;
            // 需要改变的最后一个文字的位置
            NSRange ran = [[setStrin string] rangeOfString:@"元" options:NSBackwardsSearch] ;
            NSUInteger secondLo = ran.location;
            NSRange range2 = NSMakeRange(firstLo+1, secondLo - firstLo-1);
            [setStrin addAttribute:NSForegroundColorAttributeName value:DH_UIColorFromRGB(0xF13C27) range:range2];
            [_allMoneyLabel setAttributedText:setStrin];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"获取收益出错"];
    }];
}

-(void)myTuiJianMethod{
    CWTeamViewController* ct=[[CWTeamViewController alloc] init];
    ct.userId = self.userModel.userid;
    ct.flag=1;
    [self.navigationController pushViewController:ct animated:YES];
}

-   (void)createView
{
    UIView* bgView=[[UIView alloc] initWithFrame:CGRectMake(15, 0, SCREEN_WIDTH-30, 156)];
    bgView.backgroundColor=[UIColor whiteColor];
    [self.view addSubview:bgView];
    
    UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(0, 20, SCREEN_WIDTH-30, 20)];
    label.text=@"我的收益记录";
    label.textAlignment=NSTextAlignmentCenter;
    label.font=[UIFont fontWithName:@"PingFangSC-Medium" size:17];
    label.textColor=DH_Color_UIColorFromRGB(0x333333);
    [bgView addSubview:label];
    
    _personLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(label.frame)+5, SCREEN_WIDTH-30, 15)];
    _personLabel.text=@"我的团队总人数0人";
    _personLabel.textAlignment=NSTextAlignmentCenter;
    _personLabel.font=[UIFont systemFontOfSize:13.0f];
    _personLabel.textColor=[UIColor grayColor];
    [bgView addSubview:_personLabel];
    
    _moneyLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(label.frame)+35, (SCREEN_WIDTH-30)/2, 20)];
    _moneyLabel.textColor=DH_UIColorFromRGB(0x999999);
    _moneyLabel.font = [UIFont systemFontOfSize:14.0f];
    NSString* testString=@"今日收益0元";
    NSMutableAttributedString  *setString = [[NSMutableAttributedString alloc] initWithString:testString];
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setAlignment:NSTextAlignmentCenter];
    [setString  addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [testString length])];
    NSUInteger firstLoc = [[setString string] rangeOfString:@"益"].location;
    // 需要改变的最后一个文字的位置
    NSRange rang = [[setString string] rangeOfString:@"元" options:NSBackwardsSearch] ;
    NSUInteger secondLoc = rang.location;
    NSRange range = NSMakeRange(firstLoc+1, secondLoc - firstLoc-1);
    [setString addAttribute:NSForegroundColorAttributeName value:DH_UIColorFromRGB(0xF13C27) range:range];
    [_moneyLabel setAttributedText:setString];
    [bgView addSubview:_moneyLabel];
    
    
    _allMoneyLabel=[[UILabel alloc] initWithFrame:CGRectMake((SCREEN_WIDTH-30)/2, CGRectGetMaxY(label.frame)+35, (SCREEN_WIDTH-30)/2, 20)];
    _allMoneyLabel.textColor=DH_UIColorFromRGB(0x999999);
    _allMoneyLabel.font = [UIFont systemFontOfSize:14.0f];
    NSString* testStrin=@"月总收益0元";
    NSMutableAttributedString  *setStrin = [[NSMutableAttributedString alloc] initWithString:testStrin];
    NSMutableParagraphStyle *paragraphStyl = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyl setAlignment:NSTextAlignmentCenter];
    [setStrin  addAttribute:NSParagraphStyleAttributeName value:paragraphStyl range:NSMakeRange(0, [testStrin length])];
    NSUInteger firstLo = [[setStrin string] rangeOfString:@"益"].location;
    // 需要改变的最后一个文字的位置
    NSRange ran = [[setStrin string] rangeOfString:@"元" options:NSBackwardsSearch] ;
    NSUInteger secondLo = ran.location;
    NSRange range2 = NSMakeRange(firstLo+1, secondLo - firstLo-1);
    [setStrin addAttribute:NSForegroundColorAttributeName value:DH_UIColorFromRGB(0xF13C27) range:range2];
    [_allMoneyLabel setAttributedText:setStrin];
    [bgView addSubview:_allMoneyLabel];
    
    UIView* line=[[UIView alloc] initWithFrame:CGRectMake((SCREEN_WIDTH-30)/2, CGRectGetMaxY(label.frame)+30, 0.5, 30)];
    line.backgroundColor=DH_Color_UIColorFromRGB(0xE5E5E5);
    [bgView addSubview:line];
    
    
    UIView * tableH = [[UIView alloc]initWithFrame:CGRectMake(-15, 120, SCREEN_WIDTH, 36)];
    tableH.backgroundColor = DH_UIColorFromRGB(0xFE575D);
    [bgView addSubview:tableH];
    NSArray* array=[NSArray arrayWithObjects:@"昵称",@"佣金",@"下线级别",@"日期",nil];
    for (int i=0; i<4; i++) {
        UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/4*i, 0, SCREEN_WIDTH/4, 36)];
        label.textAlignment=NSTextAlignmentCenter;
        label.font=[UIFont systemFontOfSize:14.0f];
        label.text=array[i];
        label.textColor = [UIColor whiteColor];
        [tableH addSubview:label];
    }
}

-   (void)getAllPeople
{
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/award/listCountTotal",mainUrl_Base] Param:nil Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
        NSDictionary* dic=error;
        if ([dic[@"code"] integerValue]==200) {
            _personLabel.text=[NSString stringWithFormat:@"我的团队总人数%@人",dic[@"data"]];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 156, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight-156-SCREEN_TabBarFootHeight)];
    _tabView.backgroundColor=[UIColor whiteColor];
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    _tabView.separatorInset = UIEdgeInsetsMake(0, 0, 0, 0);
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (_dataArr.count>0) {
        return _dataArr.count;
    }
    return 0;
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
    if (_dataArr.count>0) {
        NSDictionary *dict  = _dataArr[indexPath.row];
        
        NSString *publishtimeStr = [MyTool timeIntervalSince1970Format:[dict[@"createTime"] integerValue]/1000];
        
        NSArray* array=[NSArray arrayWithObjects:dict[@"fromUserName"],[NSString stringWithFormat:@"￥%.4f(%@)",[dict[@"awardMoney"] floatValue],([dict[@"awardType"] integerValue] == 1 ? @"发" : @"抢")],[NSString stringWithFormat:@"%ld",[dict[@"level"] integerValue]],publishtimeStr,nil];
        for (int i=0; i<4; i++) {
            UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/4*i, 0, SCREEN_WIDTH/4, 50)];
            label.textAlignment=NSTextAlignmentCenter;
            label.font=[UIFont systemFontOfSize:13.0f];
            label.text=array[i];
            label.textColor=DH_Color_UIColorFromRGB(0x333333);
            label.numberOfLines = 2;
            [cell.contentView addSubview:label];
        }
    }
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
