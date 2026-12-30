//
//  ZCZRoomViewController.m
//  hongbao
//
//  Created by admin on 2017/12/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZRoomViewController.h"
#import "ZCZSearchView.h"
#import "ZCZSwitchBtnView.h"
#import "ZCZHomeListTableView.h"
#import "ChatViewController2.h"
#import "SendSingleView.h"
#import "ZCZHomeSearchController.h"

@interface ZCZRoomViewController ()<UIScrollViewDelegate>

@property (nonatomic,strong)UISegmentedControl *segmented;

@property(nonatomic,strong)NSMutableArray * titleArray;

@property (nonatomic,strong) UITableView *leftTableView;
@property (nonatomic,strong) UITableView *rightTableView;

@property (nonatomic,strong) ZCZUserModel *userModel;

@property(nonatomic,strong) SendSingleView * sendSingleView;


@property (nonatomic,copy) NSString *homeGroupId;
@property (nonatomic,copy) NSString *homePsdStr;
@property (nonatomic,copy) NSString *homeHuanxinGroupId;

@end

@implementation ZCZRoomViewController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    UINavigationBar *bar = self.navigationController.navigationBar;
    [bar setHeight:88];
    [_leftTableView reloadData];
    [_rightTableView reloadData];
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    UINavigationBar *bar = self.navigationController.navigationBar;
    [bar setHeight:44];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self initNaviView];
    
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    
     [MyTool saveObject:mainObject_homePersonal_left WithObjectValue:homePersonalType_official];
    [MyTool saveObject:mainObject_homePersonal_right WithObjectValue:homePersonalType_official];
    
    [MyTool saveObject:mainObject_homeType WithObjectValue:homeType_CL];
    
    [self initMainScrollView];
    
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
}


-(void)showInputView{
    _homePsdStr = nil;
    [self.sendSingleView setHidden:NO];
}

-(void)initNaviView{
    //分段器
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(segMentedClick:) name:mainNoti_Home_goto object:nil];
}

#pragma mark - 分段器
-(void)segMentedClick:(NSNotification *)not{
    NSString *dd = not.userInfo[@"value"];
    if ([dd isEqualToString:@"0"]) {
        
        [MyTool saveObject:mainObject_homeType WithObjectValue:homeType_CL];
        
        if (_mainScrollView.mj_offsetX==0) {
            return;
        }else{
            [_mainScrollView setContentOffset:CGPointMake(0, 0) animated:YES];
        }
    }else  if ([dd isEqualToString:@"1"]) {
         [MyTool saveObject:mainObject_homeType WithObjectValue:homeType_DZ];
        if (_mainScrollView.mj_offsetX==0) {
              [_mainScrollView setContentOffset:CGPointMake(CGRectGetWidth(_mainScrollView.frame), 0) animated:YES];
        }else{
            return;
        }
    }
}
#pragma mark - 初始化首页样式
-(void)initMainScrollView{
    
     WS(weakSelf)
    
    _mainScrollView_height = 0;
    
    self.mainScrollView = [[UIScrollView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, kScreen_Height - SCREEN_TabBarHeight - SCREEN_NavigationBarHeight)];
    self.mainScrollView.backgroundColor = [UIColor redColor];
    [self.view addSubview:self.mainScrollView];
    
    [self.mainScrollView setContentSize:CGSizeMake(kScreen_Width*2, _mainScrollView_height)];
    self.mainScrollView.bounces = NO;
//    self.mainScrollView.alwaysBounceVertical =NO;
//     self.mainScrollView.alwaysBounceHorizontal =NO;
    self.mainScrollView.pagingEnabled = YES;
    self.mainScrollView.tag = 1;
    self.mainScrollView.delegate = self;
    

    ZCZSearchView *searchView_left = [[ZCZSearchView alloc]initWithCGRect:CGRectMake(0, _mainScrollView_height, CGRectGetWidth(self.mainScrollView.frame), 70.0) ];
    searchView_left.searchViewBlock_scarchAction = ^{
        ZCZHomeSearchController *vc = [ZCZHomeSearchController new];
        [weakSelf.navigationController pushViewController:vc animated:YES];
    };
//    [self.mainScrollView addSubview:searchView_left];
    
    ZCZSearchView *searchView_right = [[ZCZSearchView alloc]initWithCGRect:CGRectMake(CGRectGetWidth(self.mainScrollView.frame), _mainScrollView_height, CGRectGetWidth(self.mainScrollView.frame), 70.0) ];
    searchView_right.searchViewBlock_scarchAction = ^{
        ZCZHomeSearchController *vc = [ZCZHomeSearchController new];
        [weakSelf.navigationController pushViewController:vc animated:YES];
    };
//    [self.mainScrollView addSubview:searchView_right];
    
    
//    _mainScrollView_height +=  CGRectGetHeight(searchView_left.frame);
    _mainScrollView.contentSize = CGSizeMake(CGRectGetWidth(_mainScrollView.frame)*2, _mainScrollView_height);
    
   
//    ZCZSwitchBtnView *switchView_left = [[ZCZSwitchBtnView alloc]initWithCGRect:CGRectMake(0, _mainScrollView_height, CGRectGetWidth(self.mainScrollView.frame), 50.0) ];
//    switchView_left.switchBtnViewBlock_switchAction = ^(NSInteger selectIndex) {
//        if (selectIndex == 0) {
//             [MyTool saveObject:mainObject_homePersonal_left WithObjectValue:homePersonalType_official];
//        }else{
             [MyTool saveObject:mainObject_homePersonal_left WithObjectValue:homePersonalType_peosonal];
//        }
//        [weakSelf.leftTableView.mj_header beginRefreshing];
//    };
//    [self.mainScrollView addSubview:switchView_left];
    
//    ZCZSwitchBtnView *switchView_right = [[ZCZSwitchBtnView alloc]initWithCGRect:CGRectMake(CGRectGetWidth(self.mainScrollView.frame), _mainScrollView_height, CGRectGetWidth(self.mainScrollView.frame), 50.0)  ];
//    switchView_right.switchBtnViewBlock_switchAction = ^(NSInteger selectIndex) {
//        if (selectIndex == 0) {
//             [MyTool saveObject:mainObject_homePersonal_right WithObjectValue:homePersonalType_official];
//        }else{
             [MyTool saveObject:mainObject_homePersonal_right WithObjectValue:homePersonalType_peosonal];
//        }
//        [weakSelf.rightTableView.mj_header beginRefreshing];
//    };
//    [self.mainScrollView addSubview:switchView_right];
    
//    _mainScrollView_height +=  CGRectGetHeight(switchView_left.frame);
//    _mainScrollView.contentSize = CGSizeMake(CGRectGetWidth(_mainScrollView.frame)*2, _mainScrollView_height);
    
    UILabel *switchLineLb = ({
        UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, _mainScrollView_height-0.5, CGRectGetWidth(_mainScrollView.frame)*2, 0.5)];
        lineLabel.backgroundColor = RGBJ(235);
        lineLabel;
    });
    [self.mainScrollView addSubview:switchLineLb];
    
    _leftTableView = ({
        ZCZHomeListTableView *tableView = [[ZCZHomeListTableView alloc]initWithCGRect:CGRectMake(0, _mainScrollView_height, CGRectGetWidth(self.mainScrollView.frame), CGRectGetHeight(self.mainScrollView.frame) - _mainScrollView_height) withType:homeType_CL];
        WS(weakSelf)
        tableView.homeListTableViewBlock_enterChatVC = ^(ZCZHomeListModel *homeListModel) {
            [weakSelf enterChatHomeWith:homeListModel];
        };
        tableView;
    });
    [self.mainScrollView addSubview:_leftTableView];
    
    _rightTableView  = ({
        ZCZHomeListTableView *tableView = [[ZCZHomeListTableView alloc]initWithCGRect:CGRectMake(CGRectGetWidth(self.mainScrollView.frame), _mainScrollView_height, CGRectGetWidth(self.mainScrollView.frame), CGRectGetHeight(self.mainScrollView.frame) - _mainScrollView_height) withType:homeType_DZ];
        WS(weakSelf)
        tableView.homeListTableViewBlock_enterChatVC = ^(ZCZHomeListModel *homeListModel) {

            [weakSelf enterChatHomeWith:homeListModel];
        };
        tableView;
    });
    [self.mainScrollView addSubview:_rightTableView];
    
    _mainScrollView_height +=  CGRectGetHeight(_leftTableView.frame);
    _mainScrollView.contentSize = CGSizeMake(CGRectGetWidth(_mainScrollView.frame)*2, _mainScrollView_height);
}
    
#pragma mark - ScrollView协议 偏移过后进行的界面转换
-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView.mj_offsetX==0) {
        [MyTool saveObject:mainObject_homeType WithObjectValue:homeType_CL];
          [[NSNotificationCenter defaultCenter]postNotificationName:mainNoti_Home_back object:@"0" userInfo:nil];
    }else{
         [MyTool saveObject:mainObject_homeType WithObjectValue:homeType_DZ];
         [[NSNotificationCenter defaultCenter]postNotificationName:mainNoti_Home_back object:@"1" userInfo:nil];
    }
}

#pragma mark - 进入聊天页
-(void)enterChatHomeWith:(ZCZHomeListModel *)homeListModel{
    {
//        [self showHudInView:self.view hint:nil];
        ZCZHomeListModel *model = homeListModel;
        if ([self.userModel.nickName isEqualToString:model.userName]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeGroupChat];
                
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
                    ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeGroupChat];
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
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:weakSelf.homeHuanxinGroupId conversationType:EMConversationTypeGroupChat];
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

#pragma mark - 刷新头部数据
-(void)reloadHeadNumData{
    WS(weakSelf)
    [MyAPI AppGetMemberNumDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSDictionary *objDic = [NSDictionary dictionaryWithDictionary:[dic objectForKey:obj_Paramter]];
            
            
        }else{
            [weakSelf hideHud];
            [MBProgressHUD showError:message toView:self.view];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [self hideHud];
        [MBProgressHUD showError:@"注册失败"];
        NSLog(@"%@",error);
    }];
}


@end
