//
//  CWTeamViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWTeamViewController.h"

@interface CWTeamViewController ()<UITableViewDataSource,UITableViewDelegate>
{
    
}

@property (nonatomic,strong) NSMutableArray * dataSource;
@property (nonatomic,assign) NSInteger currentIndex;

@property (nonatomic,strong) UITableView* tabView;
@end

@implementation CWTeamViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    self.dataSource = [[NSMutableArray alloc]init];
    
    _currentIndex = 1;
    
    [self createTabView];
    
    __weak typeof(self) weakSelf = self;
    _tabView.mj_header = [MJRefreshHeader headerWithRefreshingBlock:^{
        [weakSelf getListData:1];
    }];
    
    //下拉刷新
    _tabView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        [weakSelf getListData:weakSelf.currentIndex+1];
    }];
    [self getListData:weakSelf.currentIndex];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    NSLog(@"flag=%ld",self.flag);
    
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    formatter.numberStyle = kCFNumberFormatterRoundHalfDown;
    NSString *string = [formatter stringFromNumber:[NSNumber numberWithInteger:self.flag]];
    
    self.title=[NSString stringWithFormat:@"%@级直推",string];
}

#pragma mark - 会员列表
-(void)getListData:(NSInteger)status{
    WS(weakSelf)
    [MyAPI AppProxyAndUserDataWithPage:[NSString stringWithFormat:@"%ld",status] WithProxy:self.userId  withSearch:@"" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf.tabView.mj_header endRefreshing];
        [weakSelf.tabView.mj_footer endRefreshing];
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            DHObjectListModel * obj = retmodel.retData;
            if (status == 1) {
                weakSelf.dataSource = [ZCZUserModel mj_objectArrayWithKeyValuesArray:[NSArray arrayWithArray:obj.list]];
            }else{
                [weakSelf.dataSource addObjectsFromArray:[ZCZUserModel mj_objectArrayWithKeyValuesArray:[NSArray arrayWithArray:obj.list]]];
            }
            weakSelf.currentIndex = status;
            if (obj.isLastPage) {
                [weakSelf.tabView.mj_footer endRefreshingWithNoMoreData];
            }
            [weakSelf.tabView reloadData];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"请求失败"];
        [weakSelf.tabView.mj_header endRefreshing];
        [weakSelf.tabView.mj_footer endRefreshing];
    }];
}

-   (void)createTabView
{
//    UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(15, 0, SCREEN_WIDTH-30, 40)];
//    label.text=@"#直属下级";
//    label.textColor=DH_Color_UIColorFromRGB(0x333333);
//    label.font=[UIFont systemFontOfSize:14.0f];
//    [self.view addSubview:label];
    
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight-SCREEN_TabBarFootHeight)];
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
    return self.dataSource.count;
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
    
    if (self.dataSource.count>0) {
        ZCZUserModel *model  = self.dataSource[indexPath.row];
        
        UIImageView* iconView=[[UIImageView alloc] initWithFrame:CGRectMake(15, 9, 32, 32)];
        iconView.backgroundColor=[UIColor yellowColor];
        iconView.layer.cornerRadius=16.0f;
        iconView.layer.masksToBounds=YES;
        [iconView sd_setImageWithURL:[NSURL URLWithString:model.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        [cell.contentView addSubview:iconView];
        
        UILabel* phoneLabel=[[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(iconView.frame)+15, 15, SCREEN_WIDTH/2, 20)];
        if (![MyTool isObjectNULL:model.phone]) {
            NSString * phone = [NSString stringWithFormat:@"%@",model.phone];
            if (phone.length == 11) {
                phoneLabel.text=[phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
            }else{
                phoneLabel.text=@"无";
            }
        }else{
            phoneLabel.text=@"无";
        }
        phoneLabel.font=[UIFont systemFontOfSize:14.0f];
        [cell.contentView addSubview:phoneLabel];
        
        UILabel* ztLabel=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 15, SCREEN_WIDTH/2-15, 20)];
        ztLabel.text= [NSString stringWithFormat:@"%d",model.oneLevelNum];
        ztLabel.textAlignment=NSTextAlignmentRight;
        ztLabel.font=[UIFont systemFontOfSize:15.0f];
        [cell.contentView addSubview:ztLabel];
    }
    
    return cell;
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    ZCZUserModel *model  = self.dataSource[indexPath.row];
    
    if (model.oneLevelNum==0) {
        [MBProgressHUD showError:@"无直推下级"];
    }
    else
    {
        if (self.flag<10) {
            CWTeamViewController* ct=[[CWTeamViewController alloc] init];
            ct.userId=model.userid;
            ct.flag=self.flag+1;
            [self.navigationController pushViewController:ct animated:YES];
        }
    }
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
