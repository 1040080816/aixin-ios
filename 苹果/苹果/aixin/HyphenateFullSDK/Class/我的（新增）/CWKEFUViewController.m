//
//  CWKEFUViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWKEFUViewController.h"
#import "DHSheetView.h"
#import "SerTableViewCell.h"
#import "ChatViewController.h"

@interface CWKEFUViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    DHSheetView* _sheetView;
}

@property (nonatomic,strong) NSMutableArray *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@property (strong, nonatomic) UITableView *tableView;

@end

@implementation CWKEFUViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = DH_UIColorFromRGB(0xf7f7f7);
    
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
    //    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
    //        _pageIndex ++;
    //        [weakSelf getListData:1];
    //    }];
    
    _pageIndex = 1;
    [weakSelf getListData:0];
    
    // Do any additional setup after loading the view from its nib.
}

-(void)initTableViewUI{
    _tableView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight)];
    _tableView.backgroundColor= DH_UIColorFromRGB(0xf7f7f7);
    _tableView.delegate=self;
    _tableView.dataSource=self;
    _tableView.showsVerticalScrollIndicator=NO;
    _tableView.tableFooterView=[[UIView alloc] init];
    if (@available(iOS 11.0, *)) {
        _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tableView];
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
    static NSString *CellIdentifier = @"SerTableViewCell";
    SerTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = main_BGSelected_style;
    }
    cell.selectionStyle=NO;
    [cell.unReadNumLb setHidden:YES];
    NSDictionary *model = _dataSource[indexPath.row];
    cell.titleStr.text = [NSString stringWithFormat:@"%@",model[@"nickName"]];
    [cell.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model[@"headImg"])] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSDictionary *model = _dataSource[indexPath.row];
    ChatViewController *chatController = [[ChatViewController alloc] initWithConversationChatter:[NSString stringWithFormat:@"%ld-aixin",[model[@"id"] integerValue]] conversationType:EMConversationTypeChat];
    
    chatController.nickName = model[@"nickName"];
    chatController.titleName = [NSString stringWithFormat:@"%@",model[@"id"]];
    [self.navigationController pushViewController:chatController animated:YES];
}

#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUntreatedApplyCount" object:nil];
    WS(weakSelf)
    NSString* str=@"";
    if ([self.title isEqualToString:@"人工充值客服"]) {
        str=@"roomUser/findRoomCustomerService";
    }
    else if ([self.title isEqualToString:@"游戏问题客服"])
    {
        str=@"user/gameQuestionList";
    }
    else if ([self.title isEqualToString:@"我的上级"])
    {
        str=@"user/findLastAgent";
    }
    else
    {
        str=@"user/findRoomBoos";
    }
    [MyAPI AppGetKeFuListDataWithPage:str WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        
        [weakSelf.tableView.mj_header endRefreshing];
        [weakSelf.tableView.mj_footer endRefreshing];
        
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            NSMutableArray *cleanList = [NSMutableArray array];
            for (id item in retmodel.retData) {
                if ([item isKindOfClass:[NSDictionary class]] && item[@"id"] != nil && ![[NSString stringWithFormat:@"%@", item[@"id"]] isEqualToString:@"(null)"]) {
                    [cleanList addObject:item];
                }
            }
            weakSelf.dataSource = cleanList;
            [weakSelf.tableView reloadData];
            [weakSelf.dataSource enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                
                ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
                peopleModel.avatarUrl = obj[@"headImg"];
                peopleModel.userid = obj[@"id"];
                peopleModel.nickname = obj[@"nickName"];
                peopleModel.phone = obj[@"phone"];
                peopleModel.proxy = @"";
                [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
            }];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showInfoWithStatus:@"请求失败"];
    }];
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
