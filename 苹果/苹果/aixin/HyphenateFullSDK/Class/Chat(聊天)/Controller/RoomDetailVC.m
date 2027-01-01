//
//  RoomDetailVC.m
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RoomDetailVC.h"
#import "CWGroupQRCodeVC.h"
#import "PeopleInfoViewController.h"
#import "ContactView.h"
#import "ExitCell.h"
#import "AddFViewController.h"
#import "DeleteViewController.h"
#import "MyAPI.h"
#import "MyBaseAPI.h"
#import "RoomViewController.h"
#import "ShareView.h"
#import <UMShare/UMShare.h>
#import <UShareUI/UShareUI.h>

#import "RoomHeadTableViewCell.h"
#import "EQViewController.h"
#import "UserProfileViewController.h"
#import "UserProfileManager.h"
#import "RoomViewController.h"
#import "GroupSettingViewController.h"

#import "SolitaireViewController.h"
#import "ZCZCreateCLHomeController.h"
#import "ZCZCreateJLHomeController.h"

#import "ZCZHomeListModel.h"

#import "ZCZShareModel.h"



@interface RoomDetailVC ()<UITableViewDelegate,UITableViewDataSource,EMGroupManagerDelegate>{
    EMGroup *_group;
    BOOL _isOwner;
    UISwitch *_pushSwitch;
    UISwitch *_blockSwitch;
}
@property (strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) UIButton *addButton;
@property (strong, nonatomic) UIButton *deletleButton;
@property (nonatomic,strong)UITableView *tableView;
@property (nonatomic,strong)NSMutableArray *dataSource;

@property (strong, nonatomic) UILongPressGestureRecognizer *longPress;
@property (nonatomic,assign)int kColOfRow;
@property (nonatomic,assign)int kContactSize;
//分享界面的视图
@property (nonatomic,strong)UIView *bgView;
@property (nonatomic,strong)UIView *bgView1;
@property (nonatomic,strong)ShareView *hdView;

//房主详情信息
@property (nonatomic,copy)NSString *roomMasterNickName;
@property (nonatomic,copy)NSString *roomHead;
// 通知的高度
@property (nonatomic,assign)CGFloat Hight;
@property (nonatomic,strong)UILabel *label1;
//scrollView数据
@property (nonatomic,strong)NSDictionary *dic;
//
@property (nonatomic,assign)BOOL showAddButton;
@property (nonatomic,assign) BOOL isMembersExpanded;
@property (nonatomic,strong) UIButton *expandButton;
//scroView
@property (nonatomic,assign)NSArray *arrayContentView;
//
@property (strong, nonatomic) ContactView *selectedContact;
//群
@property (strong, nonatomic) EMGroup *chatGroup;
@property (strong, nonatomic) EMChatroom *chatroom;
@property (nonatomic, strong) NSString *cursor;
@property (nonatomic,strong)NSMutableArray* dataArray;
//删除是否加载
@property (nonatomic,assign)BOOL isLoadData;
//删除是否加载
@property (nonatomic,assign)BOOL isLoadDis;


@property (nonatomic,strong) ZCZHomeListModel *homeListModel;

@property (nonatomic,strong) ZCZPeopleHXModel *peopleModel;//群主对象
@property (nonatomic,strong) NSMutableDictionary *roomUserRanks;

@property (weak, nonatomic) IBOutlet UISwitch *stch;


@property (nonatomic,strong)  ZCZShareModel *shareModel;
@end


@interface RoomPlatformNoticeViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic,copy) NSString *roomId;
@property (nonatomic,strong) UITableView *tableView;
@property (nonatomic,strong) NSMutableArray *dataSource;
@end

@interface RoomNoticeDetailViewController : UIViewController
@property (nonatomic,copy) NSString *noticeTitle;
@property (nonatomic,copy) NSString *noticeContent;
@end

@interface RoomGroupInfoViewController : BaseViewController <UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic,strong) ZCZHomeListModel *homeListModel;
@property (nonatomic,strong) UIScrollView *scrollView;
@property (nonatomic,strong) UIImageView *avatarView;
@property (nonatomic,strong) UITextField *nameField;
@property (nonatomic,strong) UITextView *noticeView;
@property (nonatomic,copy) NSString *roomImg;
@end

@interface RoomNoticeCell : UITableViewCell
@property (nonatomic,strong) UILabel *titleLabel;
@property (nonatomic,strong) UILabel *detailLabel;
@property (nonatomic,strong) UILabel *noticeLabel;
@property (nonatomic,strong) UIView *line;
@end

@implementation RoomDetailVC
- (void)registerNotifications {
    [self unregisterNotifications];
    [[EMClient sharedClient].groupManager addDelegate:self delegateQueue:nil];
}

- (void)unregisterNotifications {
    [[EMClient sharedClient].groupManager removeDelegate:self];
}

- (void)dealloc {
    NSLog(@"是否只当");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self unregisterNotifications];
}
- (instancetype)initWithGroup:(EMGroup *)chatGroup
{
    
    self = [super init];
    if (self) {
        // Custom initialization
        _chatGroup = chatGroup;
        _group = _chatGroup;
        _dataSource = [NSMutableArray array];
        
        [self registerNotifications];
    }
    return self;
}

- (instancetype)initWithGroupId:(NSString *)chatGroupId
{
    EMGroup *chatGroup = nil;
    NSArray *groupArray = [[EMClient sharedClient].groupManager getJoinedGroups];
    for (EMGroup *group in groupArray) {
        if ([group.groupId isEqualToString:chatGroupId]) {
            chatGroup = group;
            break;
        }
    }
    
    _homeListModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:chatGroupId]];
    
    if (chatGroup == nil) {
        chatGroup = [EMGroup groupWithId:chatGroupId];
    }
    
    self = [self initWithGroup:chatGroup];
    if (self) {
        //
    }
    
    return self;
}
- (NSMutableArray *)dataArray
{
    if (_dataArray == nil) {
        _dataArray = [NSMutableArray array];
    }
    
    return _dataArray;
}

-(UITableView *)tableView{
    if (_tableView == nil) {
        
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height) style:UITableViewStylePlain];
        
    }
    return _tableView;
}
-(NSArray *)contactsSource{
    if (_contactsSource == nil) {
        _contactsSource = [NSArray array];
    }
    return  _contactsSource;
}
-(NSArray *)arrayContentView{
    if (_arrayContentView == nil) {
        _arrayContentView = [NSArray array];
    }
    return _arrayContentView;
}
-(ShareView *)hdView{
    if (nil == _hdView){
        _hdView = [[ShareView alloc]initWithFrame:CGRectMake(0, self.view.height, self.view.width, self.view.height*0.326)];
        _hdView.backgroundColor = [UIColor whiteColor];
        [_hdView  createShareViewWithSEL:@selector(shareClick:) WithVC:self];
        [self.view addSubview:_hdView];
    }
    return _hdView;
    
}
-(NSMutableArray *)dataSource{
    if (_dataSource == nil) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    _homeListModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:_homeListModel.huanxinGroupId]];
    [self.tableView reloadData];
    [self loadRoomUserRanks];
}

- (void)viewDidLoad {
    [super viewDidLoad];
     self.view.backgroundColor = [UIColor whiteColor];
    _peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:_homeListModel.userId]];
    self.cursor = @"";
     [self fetchChatroomInfo];
    self.isLoadData = YES;
    self.isLoadDis = YES;
    [self configUI];
    [self loadRoomUserRanks];
}

- (void)loadRoomUserRanks {
    NSString *roomId = self.homeListModel.id;
    if (roomId.length == 0) {
        return;
    }
    WS(weakSelf)
    [MyAPI AppGetRoomUserListWithRoomId:roomId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess && [ret.retData isKindOfClass:[NSDictionary class]]) {
            NSArray *list = ret.retData[@"list"];
            if ([list isKindOfClass:[NSArray class]]) {
                NSMutableDictionary *ranks = [NSMutableDictionary dictionary];
                for (NSDictionary *item in list) {
                    id uid = item[@"id"];
                    id rank = item[@"userRank"];
                    if (uid != nil && rank != nil) {
                        ranks[[NSString stringWithFormat:@"%@", uid]] = rank;
                    }
                }
                weakSelf.roomUserRanks = ranks;
                [weakSelf refreshScrollView];
            }
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
    }];
}

- (void)pushSwitchChanged:(id)sender
{
    if (self.isChatroom) {
        UISwitch *sw = (UISwitch *)sender;
        [self changeHomeMsgIsEnablePush:sw.isOn ? @"1" : @"0"];
        return;
    }
    if (_group.isPushNotificationEnabled) {
        [self changeHomeMsgIsEnablePush:@"0"];
        
  
    }else{
        [self changeHomeMsgIsEnablePush:@"1"];
        

    }



}


#pragma mark - private

- (void)enablePush:(BOOL)isEnable
{
    
    WS(weakSelf)
    [[EMClient sharedClient].groupManager updatePushServiceForGroup:_homeListModel.huanxinGroupId isPushEnabled:isEnable completion:^(EMGroup *aGroup, EMError *aError) {
        
        
        if (!aError) {
//            [weakSelf showHint:NSLocalizedString(@"group.setting.success", @"set success")];
        }
        else{
            [weakSelf showHint:NSLocalizedString(@"group.setting.fail", @"set failure")];
        }
    }];
}

- (void)saveAction:(id)sender
{
    if (self.isChatroom) {
        return;
    }
    if (_blockSwitch.isOn != _group.isBlocked) {
        __weak typeof(self) weakSelf = self;
        [self showHudInView:self.view hint:NSLocalizedString(@"group.setting.save", @"set properties")];
        if (_blockSwitch.isOn) {
            [[EMClient sharedClient].groupManager blockGroup:_group.groupId completion:^(EMGroup *aGroup, EMError *aError) {
                [weakSelf hideHud];
                if (aError) {
                    [weakSelf showHint:NSLocalizedString(@"group.setting.fail", @"set failure")];
                } else {
                    [weakSelf showHint:NSLocalizedString(@"group.setting.success", @"set success")];
                }
            }];
        }
        else{
            [[EMClient sharedClient].groupManager unblockGroup:_group.groupId completion:^(EMGroup *aGroup, EMError *aError) {
                [weakSelf hideHud];
                if (aError) {
                    [weakSelf showHint:NSLocalizedString(@"group.setting.fail", @"set failure")];
                } else {
                    [weakSelf showHint:NSLocalizedString(@"group.setting.success", @"set success")];
                }
            }];
        }
    }
    
//    if (_pushSwitch.isOn != _group.isPushNotificationEnabled) {
//        [self enablePush:_pushSwitch.isOn];
//    }
}

-(void)configUI{
    __weak typeof(self) weakSelf = self;
    if ([UIScreen mainScreen].bounds.size.height<= 568.000000) {
        self.kColOfRow  = 4;
    }else{
        self.kColOfRow  = 5;
    }
    self.kContactSize  = (self.view.width -20 )/ self.kColOfRow;
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = [NSString stringWithFormat:@"%@(%d)",self.titleName,(int)([self currentOccupantsCount])];
     _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, kScreen_Height-64) style:UITableViewStylePlain];
    _tableView.delegate = self;
    _tableView.dataSource = self;
   
    [_tableView registerNib:[UINib nibWithNibName:@"ExitCell" bundle:nil] forCellReuseIdentifier:@"ExitCell"];
    [_tableView registerNib:[UINib nibWithNibName:@"RoomHeadTableViewCell" bundle:nil] forCellReuseIdentifier:@"RoomHeadTableViewCell"];
     _tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:_tableView];
    UIView *v = [[UIView alloc] initWithFrame:CGRectZero];
    [_tableView setTableFooterView:v];
//    UIButton *addButton1 = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 21, 21)];
//    [addButton1 setImage:[UIImage imageNamed:@"icon-12"] forState:UIControlStateNormal];
//    [addButton1 addTarget:self action:@selector(addFriendAction1) forControlEvents:UIControlEventTouchUpInside];
//    UIBarButtonItem *addFriendItem1 = [[UIBarButtonItem alloc] initWithCustomView:addButton1];
//     self.navigationItem.rightBarButtonItems = @[addFriendItem1];

    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newAction1:) name:@"notice" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newAction2:) name:@"setroomname" object:nil];
    _tableView.backgroundColor = [UIColor colorWithRed:235/255.0 green:240/255.0 blue:243/255.0 alpha:1.0];
     _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
     _tableView.estimatedRowHeight = 50.0;
     NSString *newPeople = [NSString stringWithFormat:@"%@newPeople",self.roomId];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newPeople) name:newPeople object:nil];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(Navtitle) name:mainNoti_HX_reloadGroupNum_detail object:nil];
                               dispatch_queue_t queue = dispatch_queue_create("isFriend", DISPATCH_QUEUE_CONCURRENT);
    //使用异步函数封装三个任务
  
    dispatch_async(queue, ^{
        EMError *error = nil;
        
        weakSelf.contactsSource = [[EMClient sharedClient].contactManager getContactsFromServerWithError:&error];

    });
}
//房间人员发送变化
-(void)newPeople{
    self.navigationItem.title = [NSString stringWithFormat:@"%@(%d)",self.titleName,(int)([self currentOccupantsCount])];
    self.isLoadDis = NO;
    [self fetchChatroomInfo];
}
-(void)Navtitle{
    self.navigationItem.title = [NSString stringWithFormat:@"%@(%d)",self.titleName,(int)([self currentOccupantsCount])];
    self.isLoadData = NO;
    [self fetchChatroomInfo];
}
//分享点击事件
-(void)addFriendAction1{
    if (self.bgView1 == nil) {
        [self createGraView];
        [self createBtnView];
    }

}

//创建分享界面
-(void)createGraView{
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height*0.674)];
    bgView.backgroundColor  =[UIColor blackColor];
    bgView.alpha = 0.5;
    self.bgView = bgView;
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(fingerTapped:)];
    [bgView addGestureRecognizer:singleTap];
    [self.view addSubview:bgView];
    UIView *bgView1 = [[UIView alloc]initWithFrame:CGRectMake(0, self.view.height*0.674, self.view.width, self.view.height*0.326)];
    bgView1.backgroundColor  =[UIColor whiteColor];
    self.bgView1 = bgView1;
    [self.view addSubview:bgView1];
    
    
}
-(void)shareClick:(UIButton *)btn{
    switch (btn.tag-100) {
        case 0:
            if (![[UMSocialManager defaultManager] isInstall:UMSocialPlatformType_WechatTimeLine]){
                [self setupAlertController:@"微信"];
                [self cancleClick];
            }else{
                [self shareTextToPlatformType:UMSocialPlatformType_WechatTimeLine];
            }
            break;
        case 1:
            if (![[UMSocialManager defaultManager] isInstall:UMSocialPlatformType_Qzone]){
                [self setupAlertController:@"QQ"];
                [self cancleClick];
            }else{
                
                [self shareTextToPlatformType:UMSocialPlatformType_Qzone];
            }
            break;
        case 2:
            if (![[UMSocialManager defaultManager] isInstall:UMSocialPlatformType_WechatSession]){
                [self setupAlertController:@"微信"];
                [self cancleClick];
            }else{
                [self shareTextToPlatformType:UMSocialPlatformType_WechatSession];
            }
            break;
        case 3:
            if (![[UMSocialManager defaultManager] isInstall:UMSocialPlatformType_QQ]){
                [self setupAlertController:@"QQ"];
                [self cancleClick];
            }else{
                [self shareTextToPlatformType:UMSocialPlatformType_QQ ];
            }
            break;
        case 4:
            break;
        case 5:
            [self cancleClick];
            break;
        default:
            break;
    }
}
#pragma mark - 设置弹出提示语
- (void)setupAlertController:(NSString *)type {
    [KVNProgress showErrorWithStatus:[NSString stringWithFormat:@"尚未安装%@，请安装%@后重试",type,type]];
    
}

- (void)shareTextToPlatformType:(UMSocialPlatformType)platformType
{
    //设置文本
    NSString *title = @"";
    title = [NSString stringWithFormat:@"房间号为:%@",self.roomId];
    NSString *content = @"";
    if ([self.roomType isEqualToString:homeName_CL]) {
        content = [NSString stringWithFormat:@"%@%@ %@个包 倍率为:%@ ",self.bagMoney,moneyStr_normal,self.bagAcount,self.multiple];;
    }else{
        content = [NSString stringWithFormat:@"%@%@ %@个包",self.bagMoney,moneyStr_normal,self.bagAcount];;
    }
    UMSocialMessageObject *messageObject = [UMSocialMessageObject messageObject];
    UMShareWebpageObject *shareObject = [UMShareWebpageObject shareObjectWithTitle:title descr:content thumImage:[UIImage imageNamed:@"iTunesArtwork"]];
    
    shareObject.webpageUrl= @"http://a.app.qq.com/o/simple.jsp?pkgname=com.haoniu.qhb";
    
    //分享消息对象设置分享内容对象
    
    messageObject.shareObject= shareObject;
    
    [[UMSocialManager defaultManager] shareToPlatform:platformType messageObject:messageObject currentViewController:self completion:^(id result,NSError *error) {
        
        if(error) {
            
            UMSocialLogInfo(@"************Share fail with error %@*********",error);
            
        }else{
            
            if([result isKindOfClass:[UMSocialShareResponse class]]) {
                
                UMSocialShareResponse *resp = result;
                
                //分享结果消息
                
                UMSocialLogInfo(@"response message is %@",resp.message);
                
                //第三方原始返回的数据
                
                UMSocialLogInfo(@"response originalResponse data is %@",resp.originalResponse);
                
            }else{
                
                UMSocialLogInfo(@"response data is %@",result);
                
            }
            
        }
        
    }];

}
-(void)cancleClick{
    [self.bgView removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    self.bgView = nil;
    self.bgView1 = nil;
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height;
        
    }];
    
}
-(void)createBtnView{
     __weak typeof(self) weakSelf = self;
    [self.view bringSubviewToFront:self.hdView];
    [UIView animateWithDuration:0.2 animations:^{
       
        weakSelf.hdView.y = self.view.height*0.674;
        
    }];
}
//单机取消灰色页面
-(void)fingerTapped:(UITapGestureRecognizer *)gestureRecognizer{
    [self.bgView removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    self.bgView = nil;
    self.bgView1 = nil;
     __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:0.2 animations:^{
       
        weakSelf.hdView.y = self.view.height;
        
    }];
    
}
-(void)newAction1:(NSNotification*)not{
    self.navigationItem.title = [NSString stringWithFormat:@"%@(%d)",self.titleName,(int)([self currentOccupantsCount])];
    self.notices = not.userInfo[@"value"];
    self.isLoadData = NO;
    [self fetchChatroomInfo];
}
-(void)newAction2:(NSNotification*)not{
     self.titleName = not.userInfo[@"value"];
   self.navigationItem.title = [NSString stringWithFormat:@"%@(%d)",self.titleName,(int)([self currentOccupantsCount])];
    [self.tableView reloadData];
}


#pragma mark - 人数改变时：：：刷新群的样式
- (void)fetchChatroomInfo

{
    __weak typeof(self) weakSelf = self;
    if (self.isChatroom) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^(){
            EMError *error = nil;
            EMChatroom *room = [[EMClient sharedClient].roomManager getChatroomSpecificationFromServerWithId:weakSelf.chatGroup.groupId error:&error];
            if (!error && room) {
                weakSelf.chatroom = room;
                dispatch_async(dispatch_get_main_queue(), ^{
                    [weakSelf reloadDataSource];
                });
            }
        });
        return;
    }
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^(){
        EMError *error = nil;
        EMGroup *group = [[EMClient sharedClient].groupManager fetchGroupInfo:weakSelf.chatGroup.groupId includeMembersList:YES error:&error];
    
        if (!error) {
            weakSelf.chatGroup = group;
            EMConversation *conversation = [[EMClient sharedClient].chatManager getConversation:group.groupId type:EMConversationTypeChatRoom createIfNotExist:YES];
            if ([group.groupId isEqualToString:conversation.conversationId]) {
                NSMutableDictionary *ext = [NSMutableDictionary dictionaryWithDictionary:conversation.ext];
                [ext setObject:group.groupId forKey:@"subject"];
                [ext setObject:[NSNumber numberWithBool:group.isPublic] forKey:@"isPublic"];
                conversation.ext = ext;
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakSelf reloadDataSource];
            });
        }
        else{
//            dispatch_async(dispatch_get_main_queue(), ^{
//                [weakSelf showHint:NSLocalizedString(@"group.fetchInfoFail", @"failed to get the group details, please try again later")];
//                [weakSelf hideHud];
//            });
        }
    });
   
}

- (NSInteger)currentOccupantsCount {
    if (self.dataSource.count > 0) {
        return self.dataSource.count;
    }
    if (self.isChatroom) {
        return self.chatroom.occupantsCount;
    }
    return self.chatGroup.occupantsCount;
}

- (void)reloadDataSource
{
    [self.dataSource removeAllObjects];
    self.isMembersExpanded = NO;
    if (self.isChatroom) {
        [self.dataSource addObjectsFromArray:self.chatroom.memberList];
    } else {
        [self.dataSource addObjectsFromArray:self.chatGroup.occupants];
    }
    
     __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf loadMemberProfiles];
        [weakSelf hideHud];
    });
     self.navigationItem.title = [NSString stringWithFormat:@"%@(%d)",self.titleName,(int)([self currentOccupantsCount])];
}

- (void)loadMemberProfiles
{
    if (_homeListModel == nil || _homeListModel.id.length == 0) {
        [self refreshScrollView];
        if (self.isLoadData) {
            [self scrollViewData];
        }
        return;
    }
    NSDictionary *params = @{@"roomId": _homeListModel.id ?: @""};
    __weak typeof(self) weakSelf = self;
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/api/redPacket/room/getMembers", mainUrl_Base] Param:params Result:^(id obj, id responseObject) {
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            NSArray *arr = [retmodel.retData isKindOfClass:[NSArray class]] ? retmodel.retData : @[];
            NSMutableArray *usernames = [NSMutableArray array];
            for (NSDictionary *item in arr) {
                ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:item];
                if (model.userid.length > 0) {
                    [MyTool savePeopleMsg:model AndHomeId:model.userid];
                    [usernames addObject:[NSString stringWithFormat:@"%@-aixin", model.userid]];
                }
            }
            if (usernames.count > 0) {
                weakSelf.dataSource = [NSMutableArray arrayWithArray:usernames];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.isMembersExpanded = NO;
            [weakSelf refreshScrollView];
            if (weakSelf.isLoadData) {
                [weakSelf scrollViewData];
            }
            weakSelf.navigationItem.title = [NSString stringWithFormat:@"%@(%d)",weakSelf.titleName,(int)([weakSelf currentOccupantsCount])];
            [weakSelf.tableView reloadData];
        });
    } FailureBlock:^(NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf refreshScrollView];
            if (weakSelf.isLoadData) {
                [weakSelf scrollViewData];
            }
        });
    }];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
   
}

- (UIScrollView *)scrollView
{
    if (_scrollView == nil) {
        _scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width - 20, self.kContactSize)];
        _scrollView.tag = 0;
        
        //添加好友
//        _addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, self.kContactSize - 10, self.kContactSize - 10)];
//        _addButton.accessibilityIdentifier = @"add_member";
//        [_addButton setImage:[UIImage imageNamed:@"addF"] forState:UIControlStateNormal];
//
//        [_addButton addTarget:self action:@selector(addContact:) forControlEvents:UIControlEventTouchUpInside];
        //删除好友
        _deletleButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, self.kContactSize - 10, self.kContactSize - 10)];
        [_deletleButton setImage:[UIImage imageNamed:@"delF"] forState:UIControlStateNormal];
        [_deletleButton addTarget:self action:@selector(deleteRoom) forControlEvents:UIControlEventTouchUpInside];
        
        _longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(deleteContactBegin:)];
        
        _longPress.minimumPressDuration = 0.5;
    }
    
    return _scrollView;
}
-(void)deleteContactBegin:(UIButton *)btn{
    
}

//添加好友的点击事件
- (void)addContact:(id)sender
{   AddFViewController *vc = [AddFViewController new];
    vc.chatroomId = self.chatroomId;
    vc.roomMasterName = self.roomMasterName;
    vc.roomType = self.roomType;
    [self.navigationController pushViewController:vc animated:YES];
}
//删除好友的点击事件
-(void)deleteRoom{
    DeleteViewController *vc = [DeleteViewController new];
    NSMutableArray *array1 = [self.dataSource copy];
    vc.homeListModel = self.homeListModel;
    vc.dataSource = array1;
    vc.dic = self.dic;
    vc.roomUserRanks = self.roomUserRanks;
    vc.roomMasterName = self.roomMasterName;
    vc.chatroomId = self.chatroomId;
    vc.roomType = self.roomType;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - 刷新ScrollView
- (BOOL)canEditRoomInfo
{
    NSString *ownerId = self.homeListModel.roomBossId;
    if (ownerId.length == 0 && self.homeListModel.roomBossDTOList.count > 0) {
        NSDictionary *boss = self.homeListModel.roomBossDTOList.firstObject;
        ownerId = [NSString stringWithFormat:@"%@", boss[@"id"] ?: @""];
    }
    BOOL isOwner = [self.userModel.userid isEqualToString:ownerId];
    BOOL isCreator = [self.userModel.userid isEqualToString:self.homeListModel.userId];
    BOOL isCustomerService = [self.userModel.proxy isEqualToString:@"11"];
    return isOwner || isCreator || isCustomerService;
}

- (BOOL)canDissolveRoom
{
    NSString *ownerId = self.homeListModel.roomBossId;
    if (ownerId.length == 0 && self.homeListModel.roomBossDTOList.count > 0) {
        NSDictionary *boss = self.homeListModel.roomBossDTOList.firstObject;
        ownerId = [NSString stringWithFormat:@"%@", boss[@"id"] ?: @""];
    }
    if (ownerId.length == 0) {
        ownerId = self.homeListModel.userId;
    }
    return [self.userModel.userid isEqualToString:ownerId];
}

- (NSString *)roleTitleForMember:(ZCZPeopleHXModel *)peopleModel username:(NSString *)username
{
    NSString *ownerId = self.homeListModel.roomBossId;
    if (ownerId.length == 0 && self.homeListModel.roomBossDTOList.count > 0) {
        NSDictionary *boss = self.homeListModel.roomBossDTOList.firstObject;
        ownerId = [NSString stringWithFormat:@"%@", boss[@"id"] ?: @""];
    }
    if ([username isEqualToString:@"admin"] || [peopleModel.userid isEqualToString:ownerId]) {
        return @"群主";
    }
    NSString *rank = self.roomUserRanks[peopleModel.userid];
    if ([rank integerValue] == 1) {
        return @"管理员";
    }
    if ([rank integerValue] == 2) {
        return @"人工充值客服";
    }
    if ([peopleModel.userid isEqualToString:self.homeListModel.userId]) {
        return @"财务";
    }
    if ([peopleModel.userType integerValue] == 3 || [peopleModel.proxy isEqualToString:@"11"]) {
        return @"人工客服";
    }
    return @"";
}

- (void)refreshScrollView
{
     if ([UIScreen mainScreen].bounds.size.height<= 568.000000) {
          self.kColOfRow  = 4;
     }else{
         self.kColOfRow  = 5;
     }
    NSString *usernameId = self.userModel.userid;
    [self.scrollView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.scrollView removeGestureRecognizer:_longPress];
    [self.deletleButton removeFromSuperview];
    
    BOOL showAddButton = NO;
    
    if ([self.userModel.userid isEqualToString:self.peopleModel.userid]) {
        [self.scrollView addGestureRecognizer:_longPress];
        [self.scrollView addSubview:self.deletleButton];
        showAddButton = YES;
    }
    else{
        showAddButton = YES;
    }
    NSInteger totalItems = self.dataSource.count + (showAddButton ? 1 : 0);
    NSInteger totalRows = (totalItems + self.kColOfRow - 1) / self.kColOfRow;
    NSInteger collapsedRows = 2;
    NSInteger row = self.isMembersExpanded ? totalRows : MIN(totalRows, collapsedRows);
    BOOL needsExpand = totalRows > collapsedRows;
    CGFloat expandHeight = needsExpand ? 50 : 0;
    self.scrollView.tag = row;
    self.scrollView.frame = CGRectMake(10, 0, self.tableView.frame.size.width - 20, row * self.kContactSize + expandHeight);
    self.scrollView.contentSize = CGSizeMake(self.scrollView.frame.size.width, row * self.kContactSize + expandHeight);
    self.showAddButton = showAddButton;
    int i = 0;
    int j = 0;
    BOOL isEnd = NO;
    for (i = 0; i < row; i++) {
        for (j = 0; j < self.kColOfRow; j++) {
            NSInteger index = i * self.kColOfRow + j;
            if (index < [self.dataSource count]) {
                NSString *usernameId = [self.dataSource objectAtIndex:index];
                ContactView *contactView = [[ContactView alloc] initWithFrame:CGRectMake(j * self.kContactSize, i * self.kContactSize, self.kContactSize, self.kContactSize)];
                contactView.tag =  i * self.kColOfRow + j;
                contactView.index = i * self.kColOfRow + j;
                ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[usernameId stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
             
                contactView.label1.text = peopleModel.nickname;
                contactView.remark = [self roleTitleForMember:peopleModel username:usernameId];
                if ([usernameId isEqualToString:@"admin"]) {
                    [contactView.imageView setImage:[UIImage imageNamed:@"icon"]];
                    [contactView setImage:[UIImage imageNamed:@"icon"]];
                }else{
                    [contactView.imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                }
                
                UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(iconAction:)];
                [contactView addGestureRecognizer:tap];
                [self.scrollView addSubview:contactView];
            }
            else{
                if(showAddButton && index == self.dataSource.count)
                {
                    self.deletleButton.frame = CGRectMake(j * self.kContactSize + 5, i *self. kContactSize + 10, self.kContactSize - 10, self.kContactSize - 10);
                    
                }
            }
        }
        if (isEnd) {
            break;
        }
    }
    
    if (needsExpand) {
        if (!self.expandButton) {
            self.expandButton = [UIButton buttonWithType:UIButtonTypeSystem];
            [self.expandButton setTitleColor:[UIColor colorWithRed:0.1 green:0.45 blue:0.9 alpha:1.0] forState:UIControlStateNormal];
            self.expandButton.titleLabel.font = [MyTool FONT:14];
            [self.expandButton addTarget:self action:@selector(toggleMembersExpanded) forControlEvents:UIControlEventTouchUpInside];
        }
        self.expandButton.frame = CGRectMake(0, row * self.kContactSize, self.scrollView.frame.size.width, 50);
        [self.expandButton setTitle:(self.isMembersExpanded ? @"收起" : @"展开全部成员") forState:UIControlStateNormal];
        [self.scrollView addSubview:self.expandButton];
    } else {
        [self.expandButton removeFromSuperview];
    }

    [self.tableView reloadData];
    
    
}

- (void)toggleMembersExpanded
{
    self.isMembersExpanded = !self.isMembersExpanded;
    [self refreshScrollView];
}

#pragma mark ScrollView加载事件
-(void)scrollViewData{
    [self ScrollViewLoadData];
}
-(void)ScrollViewLoadData{
    NSLog(@"scrollView的长度%lu",(unsigned long)self.scrollView.subviews.count);
    int index = 0;
    for (ContactView *view1 in self.scrollView.subviews) {
        if ([view1 isKindOfClass:[ContactView class]]) {
            NSString *username = [self.dataSource objectAtIndex:index];
            
            
            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
            [view1.imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            view1.label1.text = peopleModel.nickname;
            view1.remark = [self roleTitleForMember:peopleModel username:username];
            index += 1;
        }
    }
}
//点击头像的点击事件
-(void)iconAction:(UITapGestureRecognizer *)tap{
    if (tap.view.tag < 0 || tap.view.tag >= self.dataSource.count) {
        return;
    }
    NSString *username1 = [self.dataSource objectAtIndex:tap.view.tag];
    NSString *username = self.userModel.userid;
    if ([username1 isEqualToString:username]) {
        return;
    }
    NSString *ownerId = self.homeListModel.roomBossId;
    if (ownerId.length == 0 && self.homeListModel.roomBossDTOList.count > 0) {
        NSDictionary *boss = self.homeListModel.roomBossDTOList.firstObject;
        ownerId = [NSString stringWithFormat:@"%@", boss[@"id"] ?: @""];
    }
    BOOL isOwner = [self.userModel.userid isEqualToString:ownerId];
    if (isOwner) {
        ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[username1 stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
        UIAlertController *sheet = [UIAlertController alertControllerWithTitle:peopleModel.nickname message:@"设置群内标识" preferredStyle:UIAlertControllerStyleActionSheet];
        [sheet addAction:[UIAlertAction actionWithTitle:@"设为管理员" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self setMemberRank:username1 rank:@"1"];
        }]];
        [sheet addAction:[UIAlertAction actionWithTitle:@"设为人工充值客服" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self setMemberRank:username1 rank:@"2"];
        }]];
        [sheet addAction:[UIAlertAction actionWithTitle:@"设为普通成员" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self setMemberRank:username1 rank:@"10"];
        }]];
        [sheet addAction:[UIAlertAction actionWithTitle:@"查看资料" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self showMemberProfile:username1];
        }]];
        [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:sheet animated:YES completion:nil];
        return;
    }
    [self showMemberProfile:username1];
}

- (void)setMemberRank:(NSString *)username rank:(NSString *)rank {
    NSString *userId = [username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
    WS(weakSelf)
    [MyAPI AppSetRoomUserRankWithRoomId:self.homeListModel.id userId:userId rank:rank WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess) {
            [weakSelf loadRoomUserRanks];
            [SVProgressHUD showSuccessWithStatus:@"设置成功"];
        } else {
            [SVProgressHUD showErrorWithStatus:ret.retMsg ?: @"设置失败"];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [SVProgressHUD showErrorWithStatus:@"设置失败"];
    }];
}

- (void)showMemberProfile:(NSString *)username1 {
    PeopleInfoViewController *vc = [[PeopleInfoViewController alloc] init];
    vc.username = username1;
    vc.chatType = @"room";
    vc.roomBossId = self.homeListModel.roomBossId;
    if (vc.roomBossId.length == 0 && self.homeListModel.roomBossDTOList.count > 0) {
        NSDictionary *boss = self.homeListModel.roomBossDTOList.firstObject;
        vc.roomBossId = [NSString stringWithFormat:@"%@", boss[@"id"] ?: @""];
    }
    vc.roomFinanceId = self.homeListModel.userId;
    vc.allowAddFriend = ![self.homeListModel.allowAddFriend isEqualToString:@"0"];
    [self.navigationController pushViewController:vc animated:YES];
}
#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section == 0) {
        return 2;
    }else{
        return 7;
    }
    
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    int row = (int)indexPath.row;
    if (indexPath.section == 0) {
        if (row == 0) {
            return 50;
        }else{
            return self.scrollView.frame.size.height + 20;
        }
    }else{
        if (row == 4) {
            return UITableViewAutomaticDimension;
        }else if (row == 6) {
            return 80;
        }else {
            return 50;
        }
  
    }
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 0) {
        NSString *CellIdentifier = indexPath.row == 0 ? @"MemberHeaderCell" : @"MemberGridCell";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        
        if (cell == nil) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        if (indexPath.row == 0){
            cell.textLabel.text = @"房间成员";
            cell.textLabel.font = [MyTool FONT:16];
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu人",(unsigned long)[self currentOccupantsCount]];
            return cell;
        }else{
            cell.selectionStyle = main_BGSelected_style;
            [cell.contentView addSubview:self.scrollView];
            cell.textLabel.text = @"";
            cell.detailTextLabel.text = @"";
            return  cell;
        }
    }else if (indexPath.section == 1){
        static NSString *CellIdentifier = @"Cell";
        
        UITableViewCell *cell = [_tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        
        if (cell == nil) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        for (UIView *subview in cell.contentView.subviews) {
            if (subview.tag == 4001) {
                [subview removeFromSuperview];
            }
        }
        for (UIView *subview in cell.subviews) {
            if (subview.tag == 4002) {
                [subview removeFromSuperview];
            }
        }
        
        if(indexPath.row == 0){
            cell.textLabel.text = @"房间名称";
             cell.textLabel.font = [MyTool FONT:16];
            UIView *line1 = [[UIView alloc]initWithFrame:CGRectMake(15, 49, self.view.width, 1)];
            line1.backgroundColor = [UIColor colorWithRed:239/255.0 green:239/255.0 blue:239/255.0 alpha:1.0];
            [cell addSubview:line1];
            cell.detailTextLabel.text = _homeListModel.name.length > 0 ? _homeListModel.name : self.titleName;
            cell.accessoryType = UITableViewCellAccessoryNone;
            return cell;
        }  if(indexPath.row == 1){
            cell.textLabel.text = @"房间号";
              cell.textLabel.font = [MyTool FONT:16];
            UIView *line1 = [[UIView alloc]initWithFrame:CGRectMake(15, 49, self.view.width,1)];
            line1.backgroundColor = [UIColor colorWithRed:239/255.0 green:239/255.0 blue:239/255.0 alpha:1.0];
            [cell addSubview:line1];
            cell.detailTextLabel.text = _homeListModel.roomNumber.length > 0 ? _homeListModel.roomNumber : _homeListModel.id;
            cell.accessoryType = UITableViewCellAccessoryNone;
            return cell;
            
        }else if (indexPath.row == 2){
            cell.textLabel.text = @"玩法说明";
              cell.textLabel.font = [MyTool FONT:16];
            UIView *line1 = [[UIView alloc]initWithFrame:CGRectMake(15, 49, self.view.width, 1)];
            line1.backgroundColor = [UIColor colorWithRed:239/255.0 green:239/255.0 blue:239/255.0 alpha:1.0];
            [cell addSubview:line1];
            
            cell.detailTextLabel.text = @"";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            return cell;
        }
        
        WS(weakSelf)
        if(indexPath.row == 3){
            cell.textLabel.text = @"房间二维码";
            cell.textLabel.font = [MyTool FONT:16];
            UIView *line1 = [[UIView alloc]initWithFrame:CGRectMake(15, 49, self.view.width, 1)];
            line1.backgroundColor = [UIColor colorWithRed:239/255.0 green:239/255.0 blue:239/255.0 alpha:1.0];
            [cell addSubview:line1];
            cell.detailTextLabel.text = @"";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            return cell;
        }else if(indexPath.row == 4){
            RoomNoticeCell *noticeCell = [tableView dequeueReusableCellWithIdentifier:@"RoomNoticeCell"];
            if (noticeCell == nil) {
                noticeCell = [[RoomNoticeCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RoomNoticeCell"];
            }
            noticeCell.noticeLabel.text = _homeListModel.notice.length > 0 ? _homeListModel.notice : @"暂无公告";
            noticeCell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            return noticeCell;
        }else if(indexPath.row == 5){
            cell.textLabel.text = @"房间福利";
            cell.textLabel.font = [MyTool FONT:16];
            UIView *line1 = [[UIView alloc]initWithFrame:CGRectMake(15, 49, self.view.width, 1)];
            line1.backgroundColor = [UIColor colorWithRed:239/255.0 green:239/255.0 blue:239/255.0 alpha:1.0];
            [cell addSubview:line1];
            cell.detailTextLabel.text = [_homeListModel.isWelfare isEqualToString:@"1"] ? @"开启" : @"关闭";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            return cell;
        }else if(indexPath.row == 6){
            ExitCell *cell = [_tableView dequeueReusableCellWithIdentifier:@"ExitCell" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[ExitCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ExitCell"];
            }
            if (![self canDissolveRoom]) {
                [cell.btn setTitle:@"退出群组" forState:UIControlStateNormal];
            }else{
                 [cell.btn setTitle:@"解散群组" forState:UIControlStateNormal];
            }
            cell.backCount = ^{
                [weakSelf exitRoom];
            };
            cell.separatorInset = UIEdgeInsetsMake(0, 0, 0, 0);
            cell.selectionStyle = main_BGSelected_style;
            return cell;
        }
    }
    return [[UITableViewCell alloc]init];
    
}

#pragma mark - Table view delegate------选择方法--群公告等


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0) {
//        if (indexPath.row == 0) {
//            RoomNoticeVC *changingController = [[RoomNoticeVC alloc] init];
//
//            changingController.homeListModel = _homeListModel;
//
//            changingController.addTime = self.addTime;
//            changingController.roomMasterName = self.roomMasterNickName;
//            changingController.roomHead = self.roomHead;
//            changingController.chatroomId = self.chatroomId;
//            changingController.titleName = self.titleName;
//            changingController.LabelString = self.notices;
//            changingController.roomName = self.roomMasterName;
//            changingController.roomType = self.roomType;
//            [self.navigationController pushViewController:changingController animated:YES];
//        }
    }else  if (indexPath.section == 1) {
        if (indexPath.row == 2) {
            //            http://192.168.1.183:8080/api/frontBase/user/howToPlay?type=1
            NSString *urlStr = nil;
            if ([_homeListModel.type isEqualToString:@"1"]) {
                urlStr = [NSString stringWithFormat:@"%@%@?type=1",mainUrl_Base,@"/api/frontBase/user/howToPlay"];
            }else{
                urlStr = [NSString stringWithFormat:@"%@%@?type=2",mainUrl_Base,@"/api/frontBase/user/howToPlay"];
            }
            EQViewController *vc = [[EQViewController alloc]init];
            vc.url = urlStr;
            vc.navTitle = @"玩法说明";
            [self.navigationController pushViewController: vc animated:YES];
        }else if (indexPath.row == 3) {
            CWGroupQRCodeVC *vc = [[CWGroupQRCodeVC alloc] init];
            NSString *name = _homeListModel.name;
            if ([MyTool JudgeIsEmpty:name]) {
                name = self.titleName;
            }
            vc.roomName = name;
            NSString *number = _homeListModel.roomNumber;
            if ([MyTool JudgeIsEmpty:number]) {
                number = _homeListModel.id;
            }
            vc.roomNumber = number;
            if (![MyTool JudgeIsEmpty:_homeListModel.roomUrl]) {
                vc.roomAvatar = main_ImageURLWithDetail(_homeListModel.roomUrl);
            } else if (![MyTool JudgeIsEmpty:_homeListModel.roomImg]) {
                vc.roomAvatar = main_ImageURLWithDetail(_homeListModel.roomImg);
            }
            vc.roomChatId = self.chatroomId;
            vc.roomType = [_homeListModel.type integerValue];
            [self.navigationController pushViewController:vc animated:YES];
        }else if (indexPath.row == 4){
            RoomNoticeVC *changingController = [[RoomNoticeVC alloc] init];
            changingController.homeListModel = _homeListModel;
            changingController.chatroomId = self.chatroomId;
            changingController.titleName = self.titleName;
            changingController.roomName = self.roomMasterName;
            changingController.roomType = self.roomType;
            changingController.addTime = self.addTime;
            changingController.LabelString = self.notices;
            changingController.roomHead = self.roomHead;
            changingController.roomMasterName = self.roomMasterNickName;
            [self.navigationController pushViewController:changingController animated:YES];
        }else if (indexPath.row == 5){
            NSString *welfare = [self.homeListModel.isWelfare isEqualToString:@"1"] ? @"开启" : @"关闭";
            NSString *welfareType = self.homeListModel.welfareType.length > 0 ? self.homeListModel.welfareType : @"无";
            NSString *punish = self.homeListModel.punishType.length > 0 ? self.homeListModel.punishType : @"无";
            NSString *amount = self.homeListModel.amount.length > 0 ? self.homeListModel.amount : @"0";
            NSString *odds = self.homeListModel.odds.length > 0 ? self.homeListModel.odds : @"0";
            NSString *msg = [NSString stringWithFormat:@"福利：%@\n福利类型：%@\n红包金额：%@\n赔率：%@\n惩罚：%@", welfare, welfareType, amount, odds, punish];
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"房间设置" message:msg preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:alert animated:YES completion:nil];
        }else if (indexPath.row == 6){
            // exit handled by ExitCell
        }
    }
}


-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    return [[UIView alloc]initWithFrame:CGRectZero];
}
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0;
}

#pragma mark - 退出或者解散的方法
-(void)exitRoom{

    __weak typeof(self) weakself = self;
    //退出房间
    if (![self canDissolveRoom]) {
              [self showHudInView:self.view hint:@"正在退出房间"];
//        [MyAPI AppDelCustomerWithRoomId:self.chatroomId  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//            [weakself hideHud];
//            NSDictionary *dic = (NSDictionary *)json;
//            NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//            NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//            NSLog(@"---------%@",dic);
//            if (retmodel.retSuccess) {
//                   [weakself.navigationController popToRootViewControllerAnimated:NO];
//            }else{
//                [weakself hideHud];
//                [MBProgressHUD showError:retmodel.retMsg];
//            }
//        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//            [weakself hideHud];
//            [MBProgressHUD showError:@"退出失败，请稍后重试"];
//        }];
        [MyAPI AppDelCustomerWithRoomId:self.chatroomId  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [weakself.navigationController popToRootViewControllerAnimated:NO];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"退出房间失败"];
        }];
    }else{
        [self showHudInView:self.view hint:@"正在解散群租"];
        //解散群租
        [MyAPI AppDelAllCustomerWithRoomId:self.chatroomId  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [weakself hideHud];
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [weakself.navigationController popToRootViewControllerAnimated:NO];
            }else{
                [weakself hideHud];
                [MBProgressHUD showError:retmodel.retMsg];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakself hideHud];
            [MBProgressHUD showError:@"退出失败，请稍后重试"];
        }];
    }
}

#pragma mark - 改变房间消息是否可以推送
-(void)changeHomeMsgIsEnablePush:(NSString *)status{
    [self showHudInView:self.view hint:nil];
    WS(weakSelf)
    [MyAPI AppChangeHomeMsgIsEnablePushWithHuanxinGroupId:_homeListModel.huanxinGroupId withStatus:status WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
  
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        
        if (retmodel.retSuccess) {
            
            
      

            
            
//            if ( [weakSelf.homeListModel.msgStatus isEqualToString:@"0"]) {
//                weakSelf.homeListModel.msgStatus = @"1";
//            }else{
//                weakSelf.homeListModel.msgStatus = @"0";
//            }
            
            
            [MyTool saveHomeMsg:weakSelf.homeListModel AndHomeId:weakSelf.homeListModel.huanxinGroupId];
            
            //保存存在本地的屏蔽群消息的信息
//            if ([weakSelf.homeListModel.msgStatus isEqualToString:@"0"]) {
//                NSMutableArray *homeIdArr = [NSMutableArray arrayWithArray:[MyTool getAddHomeMessageIsEnable]];
//                NSString *homeId = weakSelf.homeListModel.huanxinGroupId;
//                [homeIdArr addObject:homeId];
//
//                [MyTool saveAddHomeMessageIsEnableData:homeIdArr];
//            }else{
//
//                NSMutableArray *homeIdArr = [NSMutableArray arrayWithArray:[MyTool getAddHomeMessageIsEnable]];
//
//
//                int index = 0;
//                for (int i = 0; i<homeIdArr.count; i++) {
//                    NSString *homeId = homeIdArr[i];
//                    if ([weakSelf.homeListModel.huanxinGroupId isEqualToString:homeId]) {
//                        index = i;
//                        break;
//                    }
//                }
//                [homeIdArr removeObjectAtIndex:index];
//                [MyTool saveAddHomeMessageIsEnableData:homeIdArr];
//            }
            NSMutableArray *homeIdArr = [NSMutableArray arrayWithArray:[MyTool getAddHomeMessageIsEnable]];
            
            
            int index = 0;
            for (int i = 0; i<homeIdArr.count; i++) {
                NSString *homeId = homeIdArr[i];
                if ([weakSelf.homeListModel.huanxinGroupId isEqualToString:homeId]) {
                    index = i;
                    break;
                }
            }
            [homeIdArr removeObjectAtIndex:index];
            [MyTool saveAddHomeMessageIsEnableData:homeIdArr];
            
            if (_pushSwitch.isOn == _group.isPushNotificationEnabled) {
                [weakSelf enablePush:!_pushSwitch.isOn];
            }
            [weakSelf hideHud];
        }else{
            [weakSelf hideHud];
            [MBProgressHUD showError:retmodel.retMsg];
            
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [weakSelf hideHud];
        [MBProgressHUD showError:@"退出失败，请稍后重试"];
    }];
}


#pragma mark - UM分享页面
-(void)showShareView{
    
    
    _shareModel = [ZCZShareModel new];
    _shareModel.title = @"爱信红包";
    _shareModel.desc = [NSString stringWithFormat:@"房间:%@,房间号:%@,欢迎加入!",_homeListModel.name,_homeListModel.roomNumber.length > 0 ? _homeListModel.roomNumber : _homeListModel.id];
    _shareModel.thumbs = nil;
    
    //客户要求必须是域名
    _shareModel.shareUrl = [NSString stringWithFormat:@"http://www.koio4.cn/weiliao/api/frontBase/userShare/scheme?roomId=%@",_homeListModel.id];
    
    
    [UMSocialUIManager setPreDefinePlatforms:@[@(UMSocialPlatformType_WechatSession),@(UMSocialPlatformType_WechatTimeLine)]];
    
    
    [UMSocialUIManager showShareMenuViewInWindowWithPlatformSelectionBlock:^(UMSocialPlatformType platformType, NSDictionary *userInfo) {
        
        
        NSLog(@"%@",userInfo);
        
        
        [self shareWebPageToPlatformType:platformType];
        
    }];
    
}

- (void)shareWebPageToPlatformType:(UMSocialPlatformType)platformType
{
    if (_shareModel) {
        //创建分享消息对象
        UMSocialMessageObject *messageObject = [UMSocialMessageObject messageObject];
        
        
        NSString* thumbURL =  _shareModel.thumbs;
        
        if (![thumbURL containsString:@"http"]) {
            thumbURL = main_ImageURLWithDetail(thumbURL);
        }
        UIImage *shareImage = nil;
        if ([MyTool isNULL:_shareModel.thumbs]) {
            shareImage = [UIImage imageNamed:@"icon"];
        }else{
            shareImage = [UIImage imageWithData:[NSData dataWithContentsOfURL:[NSURL URLWithString:thumbURL]]];
        }
        
        UMShareWebpageObject *shareObject = [UMShareWebpageObject shareObjectWithTitle:_shareModel.title descr:_shareModel.desc thumImage:shareImage];
        //设置网页地址
        shareObject.webpageUrl = _shareModel.shareUrl;
        
        //分享消息对象设置分享内容对象
        messageObject.shareObject = shareObject;
        
        //调用分享接口
        [[UMSocialManager defaultManager] shareToPlatform:platformType messageObject:messageObject currentViewController:self completion:^(id data, NSError *error) {
            if (error) {
                UMSocialLogInfo(@"************Share fail with error %@*********",error);
            }else{
                if ([data isKindOfClass:[UMSocialShareResponse class]]) {
                    UMSocialShareResponse *resp = data;
                    //分享结果消息
                    UMSocialLogInfo(@"response message is %@",resp.message);
                    //第三方原始返回的数据
                    UMSocialLogInfo(@"response originalResponse data is %@",resp.originalResponse);
                    
                }else{
                    UMSocialLogInfo(@"response data is %@",data);
                }
            }
            //                [self showPrompt:error.domain];
        }];
        
    }
    
    //    }
}


@end

@implementation RoomPlatformNoticeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"平台公告";
    self.view.backgroundColor = [UIColor whiteColor];
    self.dataSource = [NSMutableArray array];

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.tableFooterView = [[UIView alloc] init];
    [self.view addSubview:self.tableView];

    [self loadData];
}

- (void)loadData {
    __weak typeof(self) weakSelf = self;
    [MyAPI AppGetRoomNoticesWithRoomId:self.roomId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess) {
            NSArray *list = [ret.retData isKindOfClass:[NSArray class]] ? ret.retData : @[];
            [weakSelf.dataSource removeAllObjects];
            [weakSelf.dataSource addObjectsFromArray:list];
            [weakSelf.tableView reloadData];
        } else {
            [SVProgressHUD showInfoWithStatus:ret.retMsg];
        }
    } WithFailure:^(NSError *error) {
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 80.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PlatformNoticeCell"];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"PlatformNoticeCell"];
    }
    NSDictionary *dict = self.dataSource[indexPath.row];
    cell.textLabel.text = dict[@"noticeTitle"] ?: @"公告";
    cell.textLabel.font = [MyTool FONT:16];
    cell.detailTextLabel.text = dict[@"noticeContent"] ?: @"";
    cell.detailTextLabel.font = [MyTool FONT:13];
    cell.detailTextLabel.textColor = [UIColor grayColor];
    cell.detailTextLabel.numberOfLines = 2;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *dict = self.dataSource[indexPath.row];
    RoomNoticeDetailViewController *vc = [[RoomNoticeDetailViewController alloc] init];
    vc.noticeTitle = dict[@"noticeTitle"] ?: @"公告";
    vc.noticeContent = dict[@"noticeContent"] ?: @"";
    [self.navigationController pushViewController:vc animated:YES];
}

@end

@implementation RoomNoticeDetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.noticeTitle.length > 0 ? self.noticeTitle : @"公告";
    self.view.backgroundColor = [UIColor whiteColor];

    UITextView *textView = [[UITextView alloc] initWithFrame:self.view.bounds];
    textView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    textView.editable = NO;
    textView.selectable = YES;
    textView.textContainerInset = UIEdgeInsetsMake(16.0, 16.0, 16.0, 16.0);
    textView.font = [MyTool FONT:15];
    textView.textColor = [UIColor colorWithWhite:0.2 alpha:1.0];

    NSData *data = [self.noticeContent dataUsingEncoding:NSUTF8StringEncoding];
    if (data.length > 0) {
        NSAttributedString *attr = [[NSAttributedString alloc] initWithData:data options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType, NSCharacterEncodingDocumentAttribute: @(NSUTF8StringEncoding)} documentAttributes:nil error:nil];
        if (attr.length > 0) {
            textView.attributedText = attr;
        } else {
            textView.text = self.noticeContent;
        }
    }
    [self.view addSubview:textView];
}

@end

@implementation RoomGroupInfoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"群资料";
    self.view.backgroundColor = [UIColor whiteColor];
    self.roomImg = self.homeListModel.roomImg.length > 0 ? self.homeListModel.roomImg : self.homeListModel.roomUrl;

    self.scrollView = [[UIScrollView alloc] init];
    [self.view addSubview:self.scrollView];
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];

    UIView *contentView = [[UIView alloc] init];
    [self.scrollView addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.scrollView);
        make.width.equalTo(self.scrollView);
    }];

    self.avatarView = [[UIImageView alloc] init];
    self.avatarView.layer.cornerRadius = 40;
    self.avatarView.layer.masksToBounds = YES;
    self.avatarView.backgroundColor = DH_UIColorFromRGB(0xF2F2F2);
    if (self.roomImg.length > 0) {
        [self.avatarView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.roomImg)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    } else {
        self.avatarView.image = [UIImage imageNamed:@"defaoutUser"];
    }
    [contentView addSubview:self.avatarView];
    [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(30);
        make.centerX.equalTo(contentView);
        make.width.height.mas_equalTo(80);
    }];

    UIButton *changeAvatarButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [changeAvatarButton setTitle:@"更换头像" forState:UIControlStateNormal];
    [changeAvatarButton setTitleColor:DH_UIColorFromRGB(0xFE575D) forState:UIControlStateNormal];
    changeAvatarButton.titleLabel.font = [MyTool FONT:14];
    [changeAvatarButton addTarget:self action:@selector(changeAvatarAction) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:changeAvatarButton];
    [changeAvatarButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarView.mas_bottom).offset(10);
        make.centerX.equalTo(contentView);
        make.height.mas_equalTo(32);
    }];

    self.nameField = [[UITextField alloc] init];
    self.nameField.borderStyle = UITextBorderStyleRoundedRect;
    self.nameField.placeholder = @"群名称";
    self.nameField.font = [MyTool FONT:16];
    self.nameField.text = self.homeListModel.name;
    [contentView addSubview:self.nameField];
    [self.nameField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(changeAvatarButton.mas_bottom).offset(20);
        make.left.equalTo(contentView).offset(20);
        make.right.equalTo(contentView).offset(-20);
        make.height.mas_equalTo(44);
    }];

    self.noticeView = [[UITextView alloc] init];
    self.noticeView.font = [MyTool FONT:15];
    self.noticeView.layer.cornerRadius = 5;
    self.noticeView.layer.borderWidth = 0.5;
    self.noticeView.layer.borderColor = DH_UIColorFromRGB(0xDCDCDC).CGColor;
    self.noticeView.textContainerInset = UIEdgeInsetsMake(8, 8, 8, 8);
    self.noticeView.text = self.homeListModel.notice ?: @"";
    [contentView addSubview:self.noticeView];
    [self.noticeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameField.mas_bottom).offset(20);
        make.left.equalTo(contentView).offset(20);
        make.right.equalTo(contentView).offset(-20);
        make.height.mas_equalTo(160);
    }];

    UIButton *saveButton = [UIButton buttonWithType:UIButtonTypeCustom];
    saveButton.backgroundColor = DH_UIColorFromRGB(0xFE575D);
    saveButton.layer.cornerRadius = 8;
    saveButton.layer.masksToBounds = YES;
    [saveButton setTitle:@"保存" forState:UIControlStateNormal];
    [saveButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    saveButton.titleLabel.font = [MyTool FONT:17];
    [saveButton addTarget:self action:@selector(saveAction) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:saveButton];
    [saveButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.noticeView.mas_bottom).offset(24);
        make.left.equalTo(contentView).offset(20);
        make.right.equalTo(contentView).offset(-20);
        make.height.mas_equalTo(44);
        make.bottom.equalTo(contentView).offset(-30);
    }];
}

- (void)changeAvatarAction {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.delegate = self;
    picker.allowsEditing = YES;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info {
    UIImage *image = info[UIImagePickerControllerEditedImage];
    if (image == nil) {
        image = info[UIImagePickerControllerOriginalImage];
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
    if (image) {
        [self uploadAvatarImage:image];
    }
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)uploadAvatarImage:(UIImage *)image {
    NSData *data = UIImageJPEGRepresentation(image, 0.5);
    [SVProgressHUD show];
    __weak typeof(self) weakSelf = self;
    [MyBaseAPI POST_RAW_FILE:@"user/uploadAvatar" Param:nil ConstructingBodyWithBlock:^(id<AFMultipartFormData> formData) {
        if (data.length > 0) {
            [formData appendPartWithFileData:data name:@"file" fileName:@"room_avatar.png" mimeType:@"image/png"];
        }
    } Success:^(NSURLSessionDataTask *task, id responseObject) {
        [SVProgressHUD dismiss];
        DHResultModel *ret = [DHResultModel dh_setModelByData:responseObject];
        if (ret.retSuccess) {
            weakSelf.roomImg = [NSString stringWithFormat:@"%@", ret.retData];
            weakSelf.avatarView.image = image;
            [weakSelf showHint:@"头像已上传，点击保存生效"];
        } else {
            [SVProgressHUD showInfoWithStatus:ret.retMsg];
        }
    } Failure:^(NSURLSessionDataTask *task, NSError *error) {
        [SVProgressHUD dismiss];
        [SVProgressHUD showErrorWithStatus:@"上传失败"];
    }];
}

- (void)saveAction {
    if (self.nameField.text.length == 0) {
        [MBProgressHUD showError:@"请输入群名称"];
        return;
    }
    [SVProgressHUD show];
    __weak typeof(self) weakSelf = self;
    [MyAPI AppUpdateRoomInfoWithName:self.nameField.text withNotice:self.noticeView.text withRoomImg:self.roomImg withHuanxinGroupId:self.homeListModel.huanxinGroupId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [SVProgressHUD dismiss];
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess) {
            weakSelf.homeListModel.name = weakSelf.nameField.text;
            weakSelf.homeListModel.notice = weakSelf.noticeView.text;
            if (weakSelf.roomImg.length > 0) {
                weakSelf.homeListModel.roomImg = weakSelf.roomImg;
            }
            [MyTool saveHomeMsg:weakSelf.homeListModel AndHomeId:weakSelf.homeListModel.huanxinGroupId];
            [weakSelf showHint:@"保存成功"];
            [weakSelf.navigationController popViewControllerAnimated:YES];
        } else {
            [MBProgressHUD showError:ret.retMsg];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [SVProgressHUD dismiss];
        [MBProgressHUD showError:@"连接超时"];
    }];
}

@end

@implementation RoomNoticeCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

        self.titleLabel = [[UILabel alloc] init];
        self.titleLabel.text = @"房间公告";
        self.titleLabel.font = [MyTool FONT:16];
        self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self.contentView addSubview:self.titleLabel];

        self.detailLabel = [[UILabel alloc] init];
        self.detailLabel.text = @"点击编辑";
        self.detailLabel.font = [MyTool FONT:14];
        self.detailLabel.textColor = [UIColor grayColor];
        self.detailLabel.textAlignment = NSTextAlignmentRight;
        self.detailLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self.contentView addSubview:self.detailLabel];

        self.noticeLabel = [[UILabel alloc] init];
        self.noticeLabel.font = [MyTool FONT:14];
        self.noticeLabel.textColor = [UIColor colorWithRed:0.35 green:0.35 blue:0.35 alpha:1.0];
        self.noticeLabel.numberOfLines = 0;
        self.noticeLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self.contentView addSubview:self.noticeLabel];

        self.line = [[UIView alloc] init];
        self.line.backgroundColor = [UIColor colorWithRed:239/255.0 green:239/255.0 blue:239/255.0 alpha:1.0];
        self.line.translatesAutoresizingMaskIntoConstraints = NO;
        [self.contentView addSubview:self.line];

        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(14);
            make.left.equalTo(self.contentView).offset(15);
            make.right.lessThanOrEqualTo(self.detailLabel.mas_left).offset(-8);
        }];
        [self.detailLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.titleLabel);
            make.right.equalTo(self.contentView).offset(-30);
        }];
        [self.noticeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLabel.mas_bottom).offset(6);
            make.left.equalTo(self.contentView).offset(15);
            make.right.equalTo(self.contentView).offset(-15);
            make.bottom.equalTo(self.contentView).offset(-12);
        }];
        [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.contentView).offset(15);
            make.right.equalTo(self.contentView);
            make.bottom.equalTo(self.contentView);
            make.height.mas_equalTo(1);
        }];
    }
    return self;
}

@end
