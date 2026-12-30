//
//  ServiceViewController.m
//  hongbao
//
//  Created by luoping on 2017/2/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ServiceViewController.h"
#import "SerTableViewCell.h"
#import "ChatViewController.h"
#import "ZCZUserModel.h"

@interface ServiceViewController ()<UITableViewDelegate,UITableViewDataSource>
@property(nonatomic,strong)UITableView *tableView;

@property (nonatomic,strong) NSMutableArray<ZCZUserModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ServiceViewController
-(UITableView *)tableView{
    if (nil == _tableView){
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height) style:UITableViewStylePlain];
        _tableView.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:242.0/255];
    }
    return _tableView;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    [self configUI];
}
-(void)configUI{
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = @"系统客服";
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    
    [self.tableView registerNib:[UINib nibWithNibName:@"SerTableViewCell" bundle:nil] forCellReuseIdentifier:@"sercell"];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.tableView];
    
    
    _dataSource = [NSMutableArray array];
    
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
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if ([MyTool isObjectNULL:_dataSource] || _dataSource.count == 0) {
        return 0;
    }
    return _dataSource.count;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 50;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    ZCZUserModel *model = _dataSource[indexPath.row];
 
    SerTableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"sercell" forIndexPath:indexPath];
    if(cell == nil){
        cell = [[SerTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"sercell"];
    }
    cell.selectionStyle = main_BGSelected_style;
    cell.titleStr.text = model.nickName;
        return cell;
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    ZCZUserModel *model = _dataSource[indexPath.row];
        ChatViewController *chatController = [[ChatViewController alloc] initWithConversationChatter:model.userid conversationType:EMConversationTypeChat];
        chatController.nickName = model.nickName;
        chatController.titleName = model.userid;
        [self.navigationController pushViewController:chatController animated:YES];
    
    
}

#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{

    WS(weakSelf)
    [MyAPI AppGetKeFuListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex]  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
            
            NSArray<ZCZUserModel *>  *dataArr = [ZCZUserModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
            
            [dataArr enumerateObjectsUsingBlock:^(ZCZUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                ZCZUserModel *model = [ZCZUserModel mj_objectWithKeyValues:obj];
                
                ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
                peopleModel.avatarUrl = model.avatarUrl;
                peopleModel.userid = model.userid;
                peopleModel.nickname = model.nickName;
                peopleModel.phone = [MyTool isNULL:model.phone]?@"客服":model.phone;
                peopleModel.proxy = model.proxy;
                [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
            }];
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
