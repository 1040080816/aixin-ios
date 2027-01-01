//
//  DeleteViewController.m
//  hongbao
//
//  Created by luoping on 2017/3/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "DeleteViewController.h"
#import "DuiCell.h"
#import "MyAPI.h"
@interface DeleteViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (strong, nonatomic) EMChatroom *chatroom;
@property(nonatomic,strong)UITableView *tableView;
@property (strong, nonatomic) NSMutableArray *cellDataSource;
@property (strong,nonatomic)UIButton *btn;
@end

@implementation DeleteViewController
-(NSMutableArray *)dataSource{
    if (_dataSource == nil) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}
-(NSMutableArray *)cellDataSource{
    if (_cellDataSource == nil) {
        _cellDataSource = [NSMutableArray array];
    }
    return _cellDataSource;
}
-(UITableView *)tableView{
    if (nil == _tableView){
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height) style:UITableViewStylePlain];
        _tableView.backgroundColor = [UIColor whiteColor];
    }
    return _tableView;
}
-(EMChatroom *)chatroom{
    if (_chatroom == nil) {
//        chatGroup = [EMGroup groupWithId:chatGroupId];
        _chatroom = [EMChatroom chatroomWithId:self.chatroomId];
    }
    return _chatroom;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    
//    NSInteger selectIndex = -1;
//    for (int i = 0; i<_dataSource.count; i++) {
//        if ([_dataSource[i] isEqualToString:_homeListModel.userId]) {
//            selectIndex = i;
//        }
//    }
    

    
    [self config];
    
 

}
-(void)config{
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = @"删除成员";
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerNib:[UINib nibWithNibName:@"DuiCell" bundle:nil] forCellReuseIdentifier:@"duicell"];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.tableView];
    UIButton *addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 100, 20)];
    [addButton setTitle:@"删除"  forState:UIControlStateNormal];
    self.btn = addButton;
    [addButton addTarget:self action:@selector(deleteFriendAction) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *addFriendItem = [[UIBarButtonItem alloc] initWithCustomView:addButton];
    self.navigationItem.rightBarButtonItems = @[addFriendItem];
   
}
#pragma mark - 删除好友的点击事件
-(void)deleteFriendAction{
    __weak typeof(self) weakself = self;
    NSMutableArray *array = [NSMutableArray array];
    BOOL ctr = NO;
    for (int i=0; i<self.cellDataSource.count; i++) {
        DuiCell *cell = self.cellDataSource[i];
        if (cell.isSelected) {
            ctr = YES;
            if([self.roomMasterName isEqualToString:cell.realname]){
                [MBProgressHUD showError:@"您已经在房间了"];
            }else{
                [array addObject:cell.realname];
            }
            
        }
    }
    if ([MyTool JudgeIsEmpty:array]) {
         [weakself.navigationController popViewControllerAnimated:YES];
    }else{
        NSString *idsStr = @"";
        for (int i = 0; i<array.count; i++) {
            if (i==0) {
                idsStr = array[i];
            }else{
                idsStr = [NSString stringWithFormat:@"%@,%@",idsStr,array[i]];
            }
        }
        
    [self showHudInView:self.view hint:@"正在删除"];
    [MyAPI AppDeleteRoomPeopleWithRoomId:self.homeListModel.huanxinGroupId WithNames:idsStr WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
         [weakself hideHud];
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        
        if (retmodel.retSuccess) {
            
            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_HX_reloadGroupNum_home object:nil];
            
            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_HX_reloadGroupNum_detail object:nil];
            
            [weakself.navigationController popViewControllerAnimated:YES];
            
           
        }else{
            [MBProgressHUD showError:retmodel.retMsg];
        }
        
       
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
         [weakself hideHud];
        [MBProgressHUD showError:@"连接超时"];
    }];
    }
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.dataSource.count;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{

    return 60;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
 
    ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:_dataSource[indexPath.row]]];
    
    DuiCell *cell = (DuiCell *)[tableView dequeueReusableCellWithIdentifier:@"duicell"];
    
    
    if (cell == nil) {
        cell = [[DuiCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"duicell"];
    }

    cell.realname = model.userid;

    cell.indexPath = indexPath;
    if (cell.isSelected) {
        cell.icon1.image = [UIImage imageNamed:@"dui1"];
    }else{
        cell.icon1.image = [UIImage imageNamed:@"dui2"];
    }

    
   
    [cell.icon2 sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    NSString *ownerId = _homeListModel.roomBossId;
    if (ownerId.length == 0 && _homeListModel.roomBossDTOList.count > 0) {
        NSDictionary *boss = _homeListModel.roomBossDTOList.firstObject;
        ownerId = [NSString stringWithFormat:@"%@", boss[@"id"] ?: @""];
    }
    NSString *rank = self.roomUserRanks[model.userid];
    BOOL isCustomerService = ([model.userType integerValue] == 3 || [model.proxy isEqualToString:@"11"]);
    if ([ownerId isEqualToString:model.userid]) {
        cell.userInteractionEnabled = NO;
        cell.backgroundColor = RGBJ(198);
        cell.name.text = [NSString stringWithFormat:@"%@(群主)",model.nickname];
    }else if ([rank integerValue] == 1) {
        cell.name.text = [NSString stringWithFormat:@"%@(管理员)",model.nickname];
    }else if ([rank integerValue] == 2) {
        cell.name.text = [NSString stringWithFormat:@"%@(人工充值客服)",model.nickname];
    }else if (isCustomerService) {
        cell.name.text = [NSString stringWithFormat:@"%@(人工客服)",model.nickname];
    }else if ([_homeListModel.userId isEqualToString:model.userid]) {
        cell.name.text = [NSString stringWithFormat:@"%@(财务)",model.nickname];
    }else{
        cell.name.text = model.nickname;
    }

    cell.isSelected = NO;
    [self.cellDataSource addObject:cell];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
  
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
     NSString *username = [self.dataSource objectAtIndex:indexPath.row];
    DuiCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    if ([self.roomMasterName isEqualToString:username]) {
        return;
    }
    cell.isSelected = !cell.isSelected;
    if (cell.isSelected) {
        cell.icon1.image = [UIImage imageNamed:@"dui1"];
    }else{
        cell.icon1.image = [UIImage imageNamed:@"dui2"];
    }
    [self.cellDataSource replaceObjectAtIndex:indexPath.row withObject:cell];
    int num1 = 0;
    BOOL ctr= NO;
    for (int i=0; i<self.cellDataSource.count; i++) {
        DuiCell *cell = self.cellDataSource[i];
        
        if (cell.isSelected) {
            
            num1 += 1;
           
              ctr= YES;
        }
        if (ctr == NO ) {
            num1 = 0;
        }
    }
    if (num1 == 0) {
         [self.btn setTitle:[NSString stringWithFormat:@"删除"] forState:UIControlStateNormal];
    }else{
        [self.btn setTitle:[NSString stringWithFormat:@"删除(%d)",num1] forState:UIControlStateNormal];
    }
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
   
}



@end
