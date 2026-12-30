//
//  ZCZHomeSearchController.m
//  hongbao
//
//  Created by admin on 2018/1/17.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZHomeSearchController.h"
#import "ZCZHomeListModel.h"
#import "RoomListCell.h"

#import "ChatViewController2.h"
#import "SendSingleView.h"

@interface ZCZHomeSearchController ()<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate>


@property (nonatomic,strong) NSMutableArray<ZCZHomeListModel *> *dataSource;
@property (nonatomic,strong) NSMutableArray *dataSourceImage;
@property (nonatomic,assign) NSInteger pageIndex;

@property (nonatomic,strong) NSString *roomId;

@property(nonatomic,strong) SendSingleView * sendSingleView;
@property (nonatomic,copy) NSString *homeGroupId;
@property (nonatomic,copy) NSString *homePsdStr;
@property (nonatomic,copy) NSString *homeHuanxinGroupId;

@end

@implementation ZCZHomeSearchController

- (void)viewDidLoad {
    [super viewDidLoad];

    [self initNaviUI];

    
    _dataSource = [NSMutableArray array];
    
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    
//    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
//    __weak typeof(self) weakSelf = self;
//    [header setRefreshingBlock:^(void){
//        _pageIndex = 1;
//        [weakSelf getListData:0];
//    }];
//
//    self.tableView.mj_header = header;
    
//    //下拉刷新
//    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
//        _pageIndex ++;
//        [weakSelf getListData:1];
//    }];
    
//    [_tableView.mj_header beginRefreshing];
    
    _sendSingleView = [[SendSingleView alloc] shareInstance:state_homePsd];
    __weak typeof(self) weakSelf = self;
    _sendSingleView.sendSingleViewBlock = ^(NSInteger selectIndex,NSString *oneRowStr,NSString *twoRowStr){
        NSLog(@"=====%ld",(long)selectIndex);
        weakSelf.homePsdStr = nil;
        if (selectIndex == 0) {
            [weakSelf.sendSingleView setHidden:YES];
        }else if (selectIndex == 1){
            if ([MyTool isNULL:oneRowStr]) {
                [KVNProgress showErrorWithStatus:@"请输入密码"];
                return ;
            }else{
                [weakSelf.sendSingleView setHidden:YES];
                weakSelf.homePsdStr = oneRowStr;
                [weakSelf addHomeAction];
            }
        }
    };
    [self.view addSubview:_sendSingleView];
    [_sendSingleView setHidden:YES];
    
    
    
    if ([MyTool isObjectNULL:_shareRoomId] || [MyTool isNULL:_shareRoomId]) {
     
    }else{
        _roomId = _shareRoomId;
        [self getListData:0];
    }
}

-(void)showInputView{
    _homePsdStr = nil;
    [self.sendSingleView setHidden:NO];
}

-(void)initNaviUI{
    [self.navigationItem setHidesBackButton:YES];
    self.navigationItem.rightBarButtonItem = ({
        UIButton *naviBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [naviBtn setTitle:@"取消" forState:UIControlStateNormal];
        naviBtn.frame = CGRectMake(0,0,40,20);
        [naviBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        naviBtn.titleLabel.font = [UIFont systemFontOfSize:14];
        [naviBtn addTarget:self action:@selector(backClick) forControlEvents:UIControlEventTouchUpInside];
        
        UIBarButtonItem * naviButtonItem = [[UIBarButtonItem alloc] initWithCustomView:naviBtn];
        naviButtonItem;
    });

    UITextField *searchTF = ({
        UITextField *textField = [[UITextField alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width - 80, 35)];
        textField.placeholder = @"搜索";
        if ([MyTool isObjectNULL:_shareRoomId] || [MyTool isNULL:_shareRoomId]) {
            
        }else{
            textField.text = _shareRoomId;
        }
        textField.backgroundColor = [UIColor whiteColor];
        textField.textColor = RGBJ(113);
        textField.layer.masksToBounds = YES;
        textField.layer.cornerRadius = 4;
        textField.delegate = self;
        textField.textAlignment = NSTextAlignmentCenter;
        textField;
    });

    self.navigationItem.titleView = searchTF;
    
    self.tableHeadView = ({
        UIView *tableHeadView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, 70)];
        tableHeadView.backgroundColor = [UIColor clearColor];
        UILabel *promptLb = ({
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0,0,CGRectGetWidth(tableHeadView.frame),CGRectGetHeight(tableHeadView.frame))];
            label.textAlignment =NSTextAlignmentCenter;
            label.font = [UIFont systemFontOfSize:18];
            label.textColor = RGBJ(134);
            label.text = @"房间号搜索房间";
            label;
        });
        [tableHeadView addSubview:promptLb];
  
        tableHeadView;
    });
    self.tableView.tableHeaderView = self.tableHeadView;
}

-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)initTableViewUI{
    
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.bounces = YES;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.backgroundColor = [UIColor whiteColor];
    
    
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
}

#pragma -mark textFleid
-(BOOL)textFieldShouldEndEditing:(UITextField *)textField{
    _roomId = textField.text;
    [self getListData:0];
    return YES;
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
    
    ZCZHomeListModel *model  = [ZCZHomeListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    
    model = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:model.huanxinGroupId]];
    
    static NSString *CellIdentifier = @"RoomListCell";
    RoomListCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = main_BGSelected_style;
    }
    
    if ([model.type isEqualToString:homeType_DZ]) {
        cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
    }else{
        cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
    }
    
    cell.label2.font = [MyTool FONT:17];
    cell.label2.font = [MyTool FONT:15];
    
//    if ([model.type isEqualToString:@"1"]) {
//        cell.label2.text = [NSString stringWithFormat:@"%@%@/%@个包",model.moneyMax,moneyStr_normal,model.amount];
//    }else{
//        cell.label2.text = [NSString stringWithFormat:@"%@个包(倍率为:%.1f)",model.amount,[model.odds floatValue]];
//    }
    cell.label2.text = [NSString stringWithFormat:@"%@个包(倍率为:%.1f)",model.amount,[model.odds floatValue]];
    
    if ([MyTool isNULL:model.password]) {
        [cell.suoImg setHidden:YES];
    }else{
        [cell.suoImg setHidden:NO];
    }
    [cell.icon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.roomUrl)] placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
    
    if ([model.userId isEqualToString:self.userModel.userid]) {
        cell.label1.textColor = [UIColor redColor];
    }else{
        cell.label1.textColor = [UIColor blackColor];
    }
    return cell;
}


-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    ZCZHomeListModel *model  = [ZCZHomeListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    [self enterChatHomeWith:model];
}


#pragma mark - 进入聊天页
-(void)enterChatHomeWith:(ZCZHomeListModel *)homeListModel{
    //        [self showHudInView:self.view hint:nil];
    ZCZHomeListModel *model = homeListModel;
    if ([self.userModel.nickName isEqualToString:model.userName]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeChatRoom];
            chatVC.roomId = model.huanxinGroupId;
            [self.navigationController pushViewController:chatVC animated:YES];
        });
        
    }else{
        EMGroup *chatgroup = [EMGroup groupWithId:model.huanxinGroupId];
        EMError *error = nil;
        EMGroup *group = [[EMClient sharedClient].groupManager getGroupSpecificationFromServerWithId:chatgroup.groupId error:&error];
        
        _homeGroupId = group.groupId;
        _homeHuanxinGroupId = model.huanxinGroupId;
        if (!error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeChatRoom];
                chatVC.roomId = model.huanxinGroupId;
                [self.navigationController pushViewController:chatVC animated:YES];
            });
        }else{
            _homePsdStr = @"";
            if (![MyTool isNULL:model.password]) {
                [self showInputView];
                return;
            }else{
                [self addHomeAction];
            }
        }
    }
    //    [self hideHud];
}

#pragma mark - 加入房间的方法
-(void)addHomeAction{
    WS(weakSelf)
    [MyAPI AppJoinRoomWithGroupId:_homeGroupId withPassword:_homePsdStr  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        [weakSelf hideHud];
        if ([result isEqualToString:@"0"]){
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:weakSelf.homeHuanxinGroupId conversationType:EMConversationTypeChatRoom];
            chatVC.roomId = weakSelf.homeHuanxinGroupId;
            [weakSelf.navigationController pushViewController:chatVC animated:YES];
        }else{
            
            [MBProgressHUD showError:message];
        }
    }WithFailure:^(NSError * _Nonnull error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}


#pragma mark - 获取房间列表
-(void)getListData:(NSInteger)status{
    
    
    WS(weakSelf)
    [MyAPI AppGetHomeDetailWithRoomId:_roomId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
            
            NSArray *dataArr = [NSArray arrayWithObjects:[dic objectForKey:obj_Paramter], nil];
            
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
            weakSelf.tableView.tableHeaderView = weakSelf.tableHeadView;
            [MBProgressHUD showError:message];
        }
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

@end
