//
//  UserRoomViewController.m
//  hongbao
//
//  Created by luoping on 2017/3/23.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "UserRoomViewController.h"
#import "MyAPI.h"
#import "RoomListCell.h"
#import "ChatRoomModel1.h"
#import "ChatViewController2.h"
@interface UserRoomViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic,strong)NSMutableArray *dataArray;
@property (nonatomic,strong)UITableView *tableView;

@property (nonatomic) NSInteger pageNum;
@property (nonatomic,strong) NSMutableArray <ZCZHomeListModel *>*homeListArr;

@end

@implementation UserRoomViewController
-(NSMutableArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray = [NSMutableArray array];
    }
    return _dataArray;
}
-(UITableView *)tableView{
    if (_tableView == nil) {
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height) style:UITableViewStylePlain];
        _tableView.backgroundColor = [UIColor whiteColor];
    }
    return _tableView;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    [self configUI];
    
    
    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
    __weak typeof(self) weakSelf = self;
    [header setRefreshingBlock:^(void){
        _pageNum = 1;
        [weakSelf loadData];
    }];
    
    self.tableView.mj_header = header;
    
    //下拉刷新
    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        _pageNum ++;
        [weakSelf loadData];
    }];
    
    [self.tableView.mj_header beginRefreshing];
}
-(void)configUI{
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = @"我的群组";
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
     self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.tableView registerNib:[UINib nibWithNibName:@"RoomListCell" bundle:nil] forCellReuseIdentifier:@"RoomCell"];
    [self.view addSubview:self.tableView];
}
#pragma mark - 获取房间列表数据

-(void)loadData{
    //    [self showHudInView:self.view hint:@"正在加载"];
    //        [weakself hideHud];
    __weak typeof(self) weakself = self;
    [KVNProgress showWithStatus:@"正在加载" onView:self.view];
    [MyAPI AppGetAllRoomWithPage:[NSString stringWithFormat:@"%ld",(long)_pageNum] Withtype:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [KVNProgress dismiss];
        [weakself.tableView.mj_header endRefreshing];
        [weakself.tableView.mj_footer endRefreshing];
        NSDictionary *dic = (NSDictionary *)json;
        NSLog(@"%@",dic);
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSMutableArray <ZCZHomeListModel *>* dataArr = [ZCZHomeListModel mj_keyValuesArrayWithObjectArray:retmodel.retData];
        
        if (_pageNum == 1) {
            [weakself.homeListArr removeAllObjects];
            weakself.homeListArr = dataArr;
        }else{
            [weakself.homeListArr addObjectsFromArray:dataArr];
        }
        if ([MyTool isObjectNULL:dataArr]||dataArr.count==0) {
            [weakself.tableView.mj_footer endRefreshingWithNoMoreData];
        }
        
        [weakself saveHomeId];
        
        [weakself.tableView reloadData];
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [weakself.tableView.mj_header endRefreshing];
        [weakself.tableView.mj_footer endRefreshing];
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}


#pragma mark - 把房间号，保存到plist文件中
-(void)saveHomeId{
    NSArray *homeIdArr = [MyTool getArrFromPlistFile];
    if ([MyTool isObjectNULL:homeIdArr] || homeIdArr.count == 0) {
        [self saveHomeMsgData];
    }else{
        //删除以前的房间数据
        //        for (NSString *homeId in homeIdArr) {
        //            [MyTool removeHomeMsgFromHomeId:homeId];
        //        }
        [self saveHomeMsgData];
    }
}

#pragma mark - 保存房间数据
-(void)saveHomeMsgData{
    //    NSMutableArray *homeIdArr = [NSMutableArray array];
    [self.homeListArr enumerateObjectsUsingBlock:^(ZCZHomeListModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:obj];
        NSLog(@"-----%@",model.huanxinGroupId);
        //        [homeIdArr addObject:model.huanxinGroupId];
        [MyTool saveHomeMsg:model AndHomeId:model.huanxinGroupId];
    }];
    //    [MyTool createPlistFileToSaveArr:homeIdArr];
}



- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
  
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if ([MyTool isObjectNULL:_homeListArr]||_homeListArr.count == 0) {
        return 0;
    }
     return self.homeListArr.count;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 70;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:self.homeListArr[indexPath.row]];
    
    static NSString *CellIdentifier = @"RoomCell";
    RoomListCell *cell = (RoomListCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    
    if (cell == nil) {
        cell = [[RoomListCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    
    if ([model.type isEqualToString:homeType_DZ]) {
        cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
    }else{
        cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
    }
    
    cell.label2.font = [MyTool FONT:17];
    cell.label2.font = [MyTool FONT:15];
    
//    if ([model.type isEqualToString:@"1"]) {
//        cell.label2.text = [NSString stringWithFormat:@"%@%@/%@个包(红包接龙)",model.money,moneyStr_normal,model.amount];
//    }else{
//        cell.label2.text = [NSString stringWithFormat:@"%@%@/%@个包/倍率为:%@（红包踩雷）",model.money,moneyStr_normal,model.amount,model.odds];
//    }
    
    [cell.icon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.roomUrl)] placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
    if ([model.userId isEqualToString:self.userModel.userid]) {
        cell.label1.textColor = [UIColor redColor];
    }else{
        cell.label1.textColor = [UIColor blackColor];
    }
    

    return cell;

}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:self.homeListArr[indexPath.row]];
    
    if ([self.userModel.nickName isEqualToString:model.userName]) {
        
        ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeGroupChat];
        chatVC.roomId = model.huanxinGroupId;
        [self.navigationController pushViewController:chatVC animated:YES];
    }else{
        EMGroup *chatgroup = [EMGroup groupWithId:model.huanxinGroupId];
        EMError *error = nil;
        EMGroup *group = [[EMClient sharedClient].groupManager getGroupSpecificationFromServerWithId:chatgroup.groupId error:&error];
        if (!error) {
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeGroupChat];
            chatVC.roomId = model.huanxinGroupId;
            [self.navigationController pushViewController:chatVC animated:YES];
        }else{
            WS(weakSelf)
            [MyAPI AppJoinRoomWithGroupId:group.groupId withPassword:nil  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                NSDictionary *dic = (NSDictionary *)json;
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                NSString *result = retmodel.retSuccess ? @"0" : @"1";
                NSString *message = retmodel.retMsg;
                NSLog(@"---------%@",dic);
                
                if ([result isEqualToString:@"0"]){
            if ([retmodel.retData isKindOfClass:[NSDictionary class]] && [retmodel.retData[@"pending"] boolValue]) {
                [MBProgressHUD showError:retmodel.retData[@"message"] ?: @"申请已提交，等待管理员通过"];
                return;
            }
                    ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeGroupChat];
                    chatVC.roomId = model.huanxinGroupId;
                    [weakSelf.navigationController pushViewController:chatVC animated:YES];
    
                }else{
                    [self hideHud];
                    [MBProgressHUD showError:message];
                }
            }WithFailure:^(NSError * _Nonnull error) {
                [KVNProgress dismiss];
                [KVNProgress showErrorWithStatus:@"连接超时"];
            }];
        }
        
    }
}

@end
