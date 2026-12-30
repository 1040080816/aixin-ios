//
//  ZCZServiceCenterController.m
//  hongbao
//
//  Created by admin on 2018/1/10.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZServiceCenterController.h"
#import "ZCZAgencyMemberCell.h"
#import "SerTableViewCell.h"
#import "AdminViewController.h"
#import "ChatViewController.h"
#import "ZCZPlatformNoticeController.h"

#import "EQViewController.h"

@interface ZCZServiceCenterController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZUserModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZServiceCenterController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUntreatedApplyCount" object:nil];
    [self.tableView reloadData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    
    self.title = @"服务中心";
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
    
}

-(void)initTableViewUI{
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.bounces = YES;
    _tableView.tableFooterView = [[UIView alloc]init];
}


#pragma -mark TableView
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if(_dataSource==nil||_dataSource.count==0){
        return 4;
    }
    return _dataSource.count + 4;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 70;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    

    
    if(_dataSource==nil||_dataSource.count==0){
        static NSString *CellIdentifier = @"SerTableViewCell";
        SerTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
            cell.selectionStyle = main_BGSelected_style;
        }

        [cell.unReadNumLb setHidden:YES];
        
        if (indexPath.row == 0) {
            
            [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUnreadMessageCount" object:nil];
            
            cell.titleStr.text = @"系统通知";
            [cell.iconImage setImage:[UIImage imageNamed:@"系统通知"]];
            NSArray *conversations =  [[EMClient sharedClient].chatManager getAllConversations];
            NSInteger unreadCount = 0;
            for (EMConversation *conversation in conversations) {
                EaseConversationModel *model = nil;
                model = [[EaseConversationModel alloc] initWithConversation:conversation];
                id<IConversationModel> newModel = model;
                NSLog(@"%@",newModel.title);
                
                if ([newModel.title isEqualToString:HX_redMsg_admin]) {
                    unreadCount += conversation.unreadMessagesCount;
                    
                }
            }
            
            
            if (unreadCount == 0) {
                [cell.unReadNumLb setHidden:YES];
            }else{
                [cell.unReadNumLb setHidden:NO];
                if (unreadCount > 99) {
                    cell.unReadNumLb.text = @"N+";
                }else{
                    cell.unReadNumLb.text = [NSString stringWithFormat:@"%ld",unreadCount];
                }
            }
            
            
        }else if (indexPath.row == 1) {
            cell.titleStr.text = @"平台公告";
            [cell.iconImage setImage:[UIImage imageNamed:@"平台公告"]];
            [self setupUntreatedApplyCount:cell];
        }else if (indexPath.row == 2) {
            cell.titleStr.text = @"接龙玩法说明";
            [cell.iconImage setImage:[UIImage imageNamed:@"接龙玩法说明"]];
//            [self setupUntreatedApplyCount:cell];
        }else if (indexPath.row == 3) {
            cell.titleStr.text = @"踩雷玩法说明";
            [cell.iconImage setImage:[UIImage imageNamed:@"踩雷玩法说明"]];
//            [self setupUntreatedApplyCount:cell];
        }
        return cell;
    }else{
       
        
        static NSString *CellIdentifier = @"SerTableViewCell";
        SerTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
            cell.selectionStyle = main_BGSelected_style;
        }
        [cell.unReadNumLb setHidden:YES];
        if (indexPath.row == _dataSource.count) {
            
          [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUnreadMessageCount" object:nil];
            
            cell.titleStr.text = @"系统通知";
            [cell.iconImage setImage:[UIImage imageNamed:@"系统通知"]];
            NSArray *conversations =  [[EMClient sharedClient].chatManager getAllConversations];
            NSInteger unreadCount = 0;
            for (EMConversation *conversation in conversations) {
                EaseConversationModel *model = nil;
                model = [[EaseConversationModel alloc] initWithConversation:conversation];
                id<IConversationModel> newModel = model;
                NSLog(@"%@",newModel.title);
                
                if ([newModel.title isEqualToString:HX_redMsg_admin]) {
                    unreadCount += conversation.unreadMessagesCount;
                    
                }
            }
            if (unreadCount == 0) {
                [cell.unReadNumLb setHidden:YES];
            }else{

                [cell.unReadNumLb setHidden:NO];
                if (unreadCount > 99) {
                      cell.unReadNumLb.text = @"N+";
                }else{
                   cell.unReadNumLb.text = [NSString stringWithFormat:@"%ld",unreadCount];
                }
            }
            
            
        }else if (indexPath.row == _dataSource.count+1) {
            
            cell.titleStr.text = @"平台公告";
            [cell.iconImage setImage:[UIImage imageNamed:@"平台公告"]];
            
            [self setupUntreatedApplyCount:cell];
        }else if (indexPath.row == _dataSource.count+2) {
            cell.titleStr.text = @"接龙玩法说明";
            [cell.iconImage setImage:[UIImage imageNamed:@"接龙玩法说明"]];
//            [self setupUntreatedApplyCount:cell];
        }else if (indexPath.row == _dataSource.count+3) {
            cell.titleStr.text = @"踩雷玩法说明";
            [cell.iconImage setImage:[UIImage imageNamed:@"踩雷玩法说明"]];
//            [self setupUntreatedApplyCount:cell];
        }else{
            ZCZUserModel *model = _dataSource[indexPath.row];
            cell.titleStr.text = model.nickName;
            [cell.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"icon"]];
        }

        return cell;
    }

}


#pragma mark - 服务中心未读消息数---平台公告
- (void)setupUntreatedApplyCount:(SerTableViewCell *)cell
{
//    NSArray *conversations =  [[EMClient sharedClient].chatManager getAllConversations];
    NSInteger unreadCount = 0;
//    for (EMConversation *conversation in conversations) {
//        EaseConversationModel *model = nil;
//        model = [[EaseConversationModel alloc] initWithConversation:conversation];
//        id<IConversationModel> newModel = model;
//        NSLog(@"%@",newModel.title);
//
//        if ([newModel.title isEqualToString:HX_redMsg_admin]) {
//            unreadCount += conversation.unreadMessagesCount;
//
//        }
//    }
    NSString *platNum = [MyTool getPlatformNoticeUnReadNum];
    if ([MyTool isNULL:platNum] || [platNum integerValue] == 0) {
        
    }else{
        unreadCount += [platNum intValue];
    }
    if (unreadCount == 0) {
        [cell.unReadNumLb setHidden:YES];
    }else{
        [cell.unReadNumLb setHidden:NO];
        
        if (unreadCount > 99) {
               cell.unReadNumLb.text =  @"N+";
        }else{
            cell.unReadNumLb.text =  [NSString stringWithFormat:@"%i",(int)unreadCount];
        }
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    
    if(_dataSource==nil||_dataSource.count==0){
        if(indexPath.row == 1) {//平台公告
            ZCZPlatformNoticeController *vc = [ZCZPlatformNoticeController new];
            [self.navigationController pushViewController:vc animated:YES];
        }else if(indexPath.row == 0){
            NSArray *conversations =  [[EMClient sharedClient].chatManager getAllConversations];
    
            
//            NSString * roomid = nil;
//            for (EMConversation *conversation in conversations) {
//                EaseConversationModel *model = nil;
//                model = [[EaseConversationModel alloc] initWithConversation:conversation];
//                id<IConversationModel> newModel = model;
//                NSLog(@"%@",newModel.title);
//
//                if ([newModel.title isEqualToString:HX_redMsg_admin]) {
//
//
//                    roomid = conversation.conversationId;
//
//                }
//            }
            
            EMConversation * conver = [[EMClient sharedClient].chatManager getConversation:@"admin" type:EMConversationTypeChat createIfNotExist:YES];
            
            AdminViewController *chatVC = [[AdminViewController alloc]initWithConversationChatter:conver.conversationId conversationType:EMConversationTypeChat];
            
            chatVC.titleName =  conver.conversationId;
            chatVC.nickName = @"系统通知";
            [self.navigationController pushViewController:chatVC animated:YES];
            
        }else if (indexPath.row == 2) {
            NSString *urlStr = [NSString stringWithFormat:@"%@%@?type=1",mainUrl_Base,@"/api/frontBase/user/howToPlay"];
            EQViewController *vc = [[EQViewController alloc]init];
            vc.url = urlStr;
            vc.navTitle = @"接龙玩法说明";
            [self.navigationController pushViewController: vc animated:YES];
        }else if (indexPath.row == 3) {
            NSString *urlStr = [NSString stringWithFormat:@"%@%@?type=2",mainUrl_Base,@"/api/frontBase/user/howToPlay"];
            EQViewController *vc = [[EQViewController alloc]init];
            vc.url = urlStr;
            vc.navTitle = @"踩雷玩法说明";
            [self.navigationController pushViewController: vc animated:YES];
        }
    }else{
        
        if (indexPath.row == _dataSource.count) {
            NSArray *conversations =  [[EMClient sharedClient].chatManager getAllConversations];
            
            NSString * roomid = nil;
            for (EMConversation *conversation in conversations) {
                EaseConversationModel *model = nil;
                model = [[EaseConversationModel alloc] initWithConversation:conversation];
                id<IConversationModel> newModel = model;
                NSLog(@"%@",newModel.title);
                
                if ([newModel.title isEqualToString:HX_redMsg_admin]) {
                    roomid = conversation.conversationId;
                }
            }
            
            if ([MyTool isNULL:roomid]) {
                roomid = HX_redMsg_admin;
            }
            AdminViewController *chatVC = [[AdminViewController alloc]initWithConversationChatter:roomid conversationType:EMConversationTypeChat];
            
            chatVC.titleName =  roomid;
            
            chatVC.nickName = @"系统通知";
            [self.navigationController pushViewController:chatVC animated:YES];
            
        }else if (indexPath.row == _dataSource.count+1) {//平台公告
            ZCZPlatformNoticeController *vc = [ZCZPlatformNoticeController new];
            [self.navigationController pushViewController:vc animated:YES]; 
        }else if (indexPath.row == _dataSource.count+2) {
            NSString *urlStr = [NSString stringWithFormat:@"%@%@?type=1",mainUrl_Base,@"/api/frontBase/user/howToPlay"];
            EQViewController *vc = [[EQViewController alloc]init];
            vc.url = urlStr;
            vc.navTitle = @"接龙玩法说明";
            [self.navigationController pushViewController: vc animated:YES];
        }else if (indexPath.row == _dataSource.count+3) {
            NSString *urlStr = [NSString stringWithFormat:@"%@%@?type=2",mainUrl_Base,@"/api/frontBase/user/howToPlay"];
            EQViewController *vc = [[EQViewController alloc]init];
            vc.url = urlStr;
            vc.navTitle = @"踩雷玩法说明";
            [self.navigationController pushViewController: vc animated:YES];
        }else{
            ZCZUserModel *model = _dataSource[indexPath.row];
            ChatViewController *chatController = [[ChatViewController alloc] initWithConversationChatter:model.userid conversationType:EMConversationTypeChat];
            chatController.nickName = model.nickName;
            chatController.titleName = model.userid;
            [self.navigationController pushViewController:chatController animated:YES];
            
        }
    
    }
  
}



#pragma mark - 积分列表
-(void)getListData:(NSInteger)status{
  [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUntreatedApplyCount" object:nil];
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
                [weakSelf.tableView.mj_footer endRefreshingWithNoMoreData];
            }else{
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
