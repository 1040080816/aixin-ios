//
//  GameDetailViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/20.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "GameDetailViewController.h"
#import "SendSingleView.h"
#import "ZCZHomeListTableView.h"
#import "ChatViewController2.h"

@interface GameDetailViewController ()
{
    UITableView* _tabView;
    
    NSMutableArray* _dataArr;
}

@property (nonatomic,copy) NSString *type;

@property (nonatomic,assign) NSInteger pageIndex;

@property (nonatomic,strong) ZCZUserModel* userModel;

@property (nonatomic,strong) SendSingleView * sendSingleView;

@property (nonatomic,copy) NSString *homeGroupId;
@property (nonatomic,copy) NSString *homePsdStr;
@property (nonatomic,copy) NSString *homeHuanxinGroupId;

@end

@implementation GameDetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"扫雷";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    _dataArr=[NSMutableArray array];
    
    [self createTabView];
    
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    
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
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createTabView
{
    if (self.flag==10) {
        
        [MyTool saveObject:mainObject_homeType WithObjectValue:homeType_CL];
        
        _tabView = ({
            ZCZHomeListTableView *tableView = [[ZCZHomeListTableView alloc]initWithCGRect:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight) withType:homeType_CL];
            tableView.backgroundColor=[UIColor clearColor];
            WS(weakSelf)
            tableView.homeListTableViewBlock_enterChatVC = ^(ZCZHomeListModel *homeListModel) {
                [weakSelf enterChatHomeWith:homeListModel];
            };
            tableView;
        });
        [self.view addSubview:_tabView];
    }
    else
    {
        [MyTool saveObject:mainObject_homeType WithObjectValue:homeType_DZ];
        
        _tabView  = ({
            ZCZHomeListTableView *tableView = [[ZCZHomeListTableView alloc]initWithCGRect:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight) withType:@"3"];
            tableView.backgroundColor=[UIColor clearColor];
            WS(weakSelf)
            tableView.homeListTableViewBlock_enterChatVC = ^(ZCZHomeListModel *homeListModel) {
                
                [weakSelf enterChatHomeWith:homeListModel];
            };
            tableView;
        });
        [self.view addSubview:_tabView];
    }
}

#pragma mark - 进入聊天页
-(void)enterChatHomeWith:(ZCZHomeListModel *)homeListModel{
    {
        ZCZHomeListModel *model = homeListModel;
        if ([self.userModel.nickName isEqualToString:model.userName]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeChatRoom];
                
                chatVC.roomId = model.huanxinGroupId;
                [self.navigationController pushViewController:chatVC animated:YES];
            });
            
        }else{
            [SVProgressHUD show];
            __weak typeof(self) weakSelf = self;
            self.homeGroupId = model.huanxinGroupId;
            self.homeHuanxinGroupId = model.huanxinGroupId;
            
            [[EMClient sharedClient].roomManager getChatroomSpecificationFromServerWithId:[NSString stringWithFormat:@"%@-aixin",model.huanxinGroupId] completion:^(EMChatroom *aChatroom, EMError *aError) {
                [SVProgressHUD dismiss];
                NSLog(@"===aError:%@",aError.errorDescription);
                if (aError) {
                    weakSelf.homePsdStr = @"";
                    weakSelf.type = model.type;
                    if (![MyTool isNULL:model.password]) {
                        [weakSelf showInputView];
                    }else{
                        [weakSelf addHomeAction];
                    }
                }else{
                    if ([aChatroom.memberList containsObject:[NSString stringWithFormat:@"%@",dAppManager.currentUser.userid]]) {
                        ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeChatRoom roomType:[model.type integerValue]];
                        [weakSelf.navigationController pushViewController:chatVC animated:YES];
                    }else{
                        weakSelf.homePsdStr = @"";
                        weakSelf.type = model.type;
                        if (![MyTool isNULL:model.password]) {
                            [weakSelf showInputView];
                        }else{
                            [weakSelf addHomeAction];
                        }
                    }
                }
            }];
        }
    }
}

-(void)showInputView{
    _homePsdStr = nil;
    [self.sendSingleView setHidden:NO];
}

#pragma mark - 加入房间的方法
-(void)addHomeAction{
    WS(weakSelf)
    [MyAPI AppJoinRoomWithGroupId:_homeGroupId withPassword:weakSelf.homePsdStr  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            if ([retmodel.retData isKindOfClass:[NSDictionary class]] && [retmodel.retData[@"pending"] boolValue]) {
                [MBProgressHUD showError:retmodel.retData[@"message"] ?: @"申请已提交，等待管理员通过"];
                return;
            }
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:weakSelf.homeHuanxinGroupId conversationType:EMConversationTypeChatRoom roomType:[_type integerValue]];
            [weakSelf.navigationController pushViewController:chatVC animated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    }WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
}


-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [SVProgressHUD dismiss];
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
