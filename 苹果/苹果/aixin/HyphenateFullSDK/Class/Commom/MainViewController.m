/************************************************************
  *  * Hyphenate CONFIDENTIAL 
  * __________________ 
  * Copyright (C) 2016 Hyphenate Inc. All rights reserved. 
  *  
  * NOTICE: All information contained herein is, and remains 
  * the property of Hyphenate Inc.
  * Dissemination of this information or reproduction of this material 
  * is strictly forbidden unless prior written permission is obtained
  * from Hyphenate Inc.
  */

#import "MainViewController.h"
#import "ApplyViewController.h"
#import "ChatViewController.h"
#import "UserProfileManager.h"
#import "ConversationListController.h"
#import "ChatDemoHelper.h"
#import "AdressBookVC.h"
#import "ZCZRoomViewController.h"
#import "MineViewController.h"
#import "SeachViewController.h"
#import "ZCZListViewController.h"
#import "ZCZServiceCenterController.h"
#import "ZCZHomeSearchController.h"
#import "MyAPI.h"
#import "EMCDDeviceManager+ProximitySensor.h"
#import "AppDelegate.h"
#import "ZCZLoginViewController.h"
#import "CWHomeViewController.h"
#import "CWTXLViewController.h"
#import "CWGameViewController.h"
#import "CWMineViewController.h"
#import "AddFriendViewController.h"
#import "JMDropMenu.h"
#import "CWGZViewController.h"
#import "SweepViewController.h"

//两次提示的默认间隔
static const CGFloat kDefaultPlaySoundInterval = 3.0;
static NSString *kMessageType = @"MessageType";
static NSString *kConversationChatter = @"ConversationChatter";
static NSString *kGroupName = @"GroupName";

#if DEMO_CALL == 1
@interface MainViewController () <EMCallManagerDelegate,EMChatManagerDelegate>
#else
@interface MainViewController () <JMDropMenuDelegate>
#endif
{   ConversationListController *_roomVC;
    CWTXLViewController *_chatListVC;
//    NSInteger _chatListVCUnreadCount;
    CWGZViewController *_contactsVC;
    NSInteger _contactsVCUnreadCount;
    CWMineViewController *_mineVC;
//      NSInteger _mineVCUnreadCount;
    UIBarButtonItem *_listItem;
    UIBarButtonItem *_searchItem;
    UIBarButtonItem *_addFriendItem;
    
    UIView* _bgView;
}

@property (strong, nonatomic) NSDate *lastPlaySoundDate;
@property (nonatomic,assign)BOOL isOn;
@property (nonatomic,assign)BOOL isOneOn;
@property (nonatomic,strong)UISegmentedControl *segmented;
@property (nonatomic,strong)NSArray *contactsSource;
@end

@implementation MainViewController
-(NSArray *)contactsSource{
    if (_contactsSource == nil) {
        _contactsSource = [NSArray array];
    }
    return  _contactsSource;
}
- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        self.isOn = YES;
    }
    return self;
}

-(void)setRightImte{
    NSString *check = [MyTool GetInfoWith:@"check"];
    if ([check isEqualToString:@"1"]) {
        UIButton *addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 44, 44)];
        [addButton setImage:[UIImage imageNamed:@"img_searchs2"] forState:UIControlStateNormal];
        [addButton addTarget:self action:@selector(searchVCAction) forControlEvents:UIControlEventTouchUpInside];
        _searchItem = [[UIBarButtonItem alloc] initWithCustomView:addButton];
        self.navigationItem.rightBarButtonItem = _searchItem;
        self.navigationItem.titleView = self.segmented;
    }
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    //判断客户是否更新
//    [self VersonUpdate];
    //分段器
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(notiHomeBackAction:) name:mainNoti_Home_back object:nil];
    //（监听透传消息）
     [[EMCDDeviceManager sharedInstance] enableProximitySensor];//个人建议在 viewwillAppear 中添加
}

#pragma mark - 分段器
-(void)notiHomeBackAction:(NSNotification *)noti{
   
    NSLog(@"%@",noti.object);
    NSString *objectValue = (NSString *)noti.object;
    if ([objectValue isEqualToString:@"0"]) {
        _segmented.selectedSegmentIndex = 0;
    }else{
        _segmented.selectedSegmentIndex = 1;
    }
}

-   (void)getGGData
{
    [MyAPI AppPlatformNoticeListDataWithPage:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            if (retmodel.retData) {
                DHObjectListModel * obj = retmodel.retData;
                NSDictionary* dict=[obj.list firstObject];
                if (![dict isKindOfClass:[NSDictionary class]]) {
                    return;
                }
                NSString * noticeContent = dict[@"noticeContent"];
                if (![noticeContent isKindOfClass:[NSString class]] || noticeContent.length == 0) {
                    return;
                }
                NSString * noticeId = [NSString stringWithFormat:@"%@",dict[@"noticeId"]];
                NSString * oldNoticeId = [[NSUserDefaults standardUserDefaults] objectForKey:@"defaultContent"];
                if (oldNoticeId && oldNoticeId.length > 0) {
                    if (![oldNoticeId isEqualToString:noticeId]) {
                        [[NSUserDefaults standardUserDefaults] setObject:noticeId forKey:@"defaultContent"];
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        [self createBGView:dict[@"noticeTitle"] with:dict[@"noticeContent"]];
                    }
                }else{
                    [[NSUserDefaults standardUserDefaults] setObject:noticeId forKey:@"defaultContent"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    [self createBGView:dict[@"noticeTitle"] with:dict[@"noticeContent"]];
                }
            }
        }
    } WithFailure:nil];
}

-   (void)createBGView:(NSString*)noticeTitle with:(NSString *)noticeContent
{
    if (![noticeContent isKindOfClass:[NSString class]] || noticeContent.length == 0) {
        return;
    }
    _bgView=[[UIView alloc] initWithFrame:CGRectMake(0, 0, MainScreenSize_WIDTH, MainScreenSize_HEIGHT)];
    _bgView.backgroundColor=[UIColor clearColor];
    _bgView.userInteractionEnabled=YES;
    [self.view addSubview:_bgView];
    
    UIView* vv=[[UIView alloc] initWithFrame:CGRectMake(0, 0, MainScreenSize_WIDTH, MainScreenSize_HEIGHT)];
    vv.backgroundColor=[UIColor blackColor];
    vv.alpha=0.3;
    [_bgView addSubview:vv];
    
    UIView* ggView=[[UIView alloc] initWithFrame:CGRectMake(60, MainScreenSize_HEIGHT/2-100-NavigationBar_HEIGHT, MainScreenSize_WIDTH-120, 200)];
    ggView.backgroundColor=[UIColor whiteColor];
    ggView.layer.cornerRadius=10.0f;
    ggView.layer.masksToBounds=YES;
    [_bgView addSubview:ggView];
    
    UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(0, 0, MainScreenSize_WIDTH-120, 50)];
    label.backgroundColor=[UIColor redColor];
    label.textAlignment=NSTextAlignmentCenter;
    label.text=@"通知";
    label.textColor=[UIColor whiteColor];
    [ggView addSubview:label];
    
    UIButton* cancelBtn=[UIButton buttonWithType:UIButtonTypeCustom];
    cancelBtn.frame=CGRectMake(ggView.frame.size.width-40, 10, 30, 30);
    [cancelBtn setImage:[UIImage imageNamed:@"img_close"] forState:UIControlStateNormal];
    [cancelBtn addTarget:self action:@selector(canelAct:) forControlEvents:UIControlEventTouchUpInside];
    [ggView addSubview:cancelBtn];
    
    UILabel* nameLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    nameLabel.text=noticeContent;
    nameLabel.numberOfLines=0;
    nameLabel.font=[MyTool FONT:15];
    nameLabel.textColor=[UIColor darkGrayColor];
    NSMutableParagraphStyle  *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    // 行间距设置为30
    [paragraphStyle  setLineSpacing:2];
    NSMutableAttributedString  *setString = [[NSMutableAttributedString alloc] initWithString:nameLabel.text];
    [setString  addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [nameLabel.text length])];
    // 设置Label要显示的text
    [nameLabel  setAttributedText:setString];
    NSDictionary *dic = @{NSFontAttributeName:nameLabel.font, NSParagraphStyleAttributeName:paragraphStyle, NSKernAttributeName:@1.5f};
    CGSize size = [nameLabel.text boundingRectWithSize:CGSizeMake(MainScreenSize_WIDTH-150, MainScreenSize_HEIGHT) options:NSStringDrawingUsesLineFragmentOrigin attributes:dic context:nil].size;
    nameLabel.frame = CGRectMake(15, 60, size.width, size.height);
    [ggView addSubview:nameLabel];
    
    ggView.frame=CGRectMake(60, MainScreenSize_HEIGHT/2-size.height/2-25-NavigationBar_HEIGHT, MainScreenSize_WIDTH-120, size.height+70);
}

-   (void)canelAct:(UIButton*)btn
{
    [UIView animateWithDuration:0.3 animations:^{
        
        _bgView.hidden=YES;
    }];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    [self setNavBar];
    [self setupBarButtonItemTheme];
    [self setTabBar];
    
//    _chatListVCUnreadCount = 0;
    _contactsVCUnreadCount = 0;
//    _mineVCUnreadCount = 0;
    
    [UITabBar appearance].tintColor = [UIColor colorWithRed:228.0/255.0 green:60.0/255 blue:87/255.0 alpha:1.0];
    //if 使tabBarController中管理的viewControllers都符合 UIRectEdgeNone
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        [self setEdgesForExtendedLayout: UIRectEdgeNone];
    }
    
    self.title=@"爱信";
    //获取未读消息数，此时并没有把self注册为SDK的delegate，读取出的未读数是上次退出程序时的
//    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(getPlatformUnReadNum) name:@"setupUntreatedApplyCount" object:nil];
//    //平台未读审核数
//    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(getAchieveUnAduitNum) name:@"setupAchieveUnAduitCount" object:nil];
//     //未读消息数
//    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(setupUnreadMessageCount) name:@"setupUnreadMessageCount" object:nil];
    [self setupSubviews];
    self.selectedIndex = 0;
    
    [self setupUnreadMessageCount];
//    [self getPlatformUnReadNum];
//    [self getAchieveUnAduitNum];
//    [ChatDemoHelper shareHelper].contactViewVC = _chatListVC;
    [ChatDemoHelper shareHelper].conversationListVC = _roomVC;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(On) name:@"On" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(Off) name:@"Off" object:nil];
    __weak typeof(self) weakself  =self;
    dispatch_queue_t queue = dispatch_queue_create("isFriend1", DISPATCH_QUEUE_CONCURRENT);
    dispatch_async(queue, ^{
        EMError *error = nil;
        weakself.contactsSource = [[EMClient sharedClient].contactManager getContactsFromServerWithError:&error];
        [weakself loaDate3];
    });
//    [self getAllDicData];
    
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(UMShare_backMethod:) name:@"UMShare_back" object:nil];
    
    
    [self getPlatformUnReadNum];
    
    //刷新用户数据的通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(raloadUserModel) name:mainNoti_RaloadUserModel_Main object:nil];
    //分享页面回来，跳往搜索页
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(mainNoti_Share_gotoSearchVCWithNoti:) name:mainNoti_Share_gotoSearchVC object:nil];

    [self reloadHeadNumData];

//    [EMCDDeviceManager sharedInstance].delegate = self;
//    [[EMClient sharedClient].chatManager addDelegate:self delegateQueue:nil];
//    [[EMClient sharedClient].roomManager addDelegate:self delegateQueue:nil];
    
    [self raloadUserModel];
    
    [self raloadAllHomeMessageIsEnablePush];
    
    [self getGGData];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(TiaoZhuan:) name:@"TiaoZhuan" object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateLogin:) name:@"updateMessage" object:nil];
    
    UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
    rightBtn.image=[UIImage imageNamed:@"zhankai"];
    rightBtn.target = self;
    rightBtn.action = @selector(zhankai);
    self.navigationItem.rightBarButtonItem = rightBtn;
    
    [self getCommonData];
}


-(void)setNavBar{
    UIColor *navBackgroundColor = DH_UIColorFromRGB(0x363636);
    NSDictionary *navTitleAttributes = [NSDictionary dictionaryWithObjectsAndKeys:[UIColor whiteColor],NSForegroundColorAttributeName,[MyTool FONT:18],NSFontAttributeName, nil];
    UINavigationBar *appearanceBar = [UINavigationBar appearance];
    if (@available(iOS 13.0, *)) {
        UINavigationBarAppearance *navigationBarAppearance = [[UINavigationBarAppearance alloc] init];
        [navigationBarAppearance configureWithOpaqueBackground];
        navigationBarAppearance.backgroundColor = navBackgroundColor;
        navigationBarAppearance.shadowColor = [UIColor clearColor];
        navigationBarAppearance.titleTextAttributes = navTitleAttributes;
        appearanceBar.standardAppearance = navigationBarAppearance;
        appearanceBar.compactAppearance = navigationBarAppearance;
        appearanceBar.scrollEdgeAppearance = navigationBarAppearance;
        if (@available(iOS 15.0, *)) {
            appearanceBar.compactScrollEdgeAppearance = navigationBarAppearance;
        }
        if (self.navigationController.navigationBar) {
            UINavigationBar *currentBar = self.navigationController.navigationBar;
            currentBar.standardAppearance = navigationBarAppearance;
            currentBar.compactAppearance = navigationBarAppearance;
            currentBar.scrollEdgeAppearance = navigationBarAppearance;
            if (@available(iOS 15.0, *)) {
                currentBar.compactScrollEdgeAppearance = navigationBarAppearance;
            }
        }
    } else {
        appearanceBar.barTintColor = navBackgroundColor;
        appearanceBar.titleTextAttributes = navTitleAttributes;
        appearanceBar.shadowImage = [UIImage new];
    }
    appearanceBar.tintColor = [UIColor whiteColor];
    [appearanceBar setTranslucent:NO];
    appearanceBar.barStyle = UIBarStyleBlack;
}

/**
 *  设置UIBarButtonItem的主题
 */
-(void)setupBarButtonItemTheme {
    //通过设置 appearance对象，能够修改整个项目中所有UIBarButtonItem的样式
    UIBarButtonItem *appearance = [UIBarButtonItem appearance];
    
    //设置文字的属性
    //1.设置普通状态下文字的属性
    NSMutableDictionary *textAttrs = [NSMutableDictionary dictionary];
    //设置字体
    textAttrs[NSFontAttributeName] = [MyTool FONT:16];
    
    //设置颜色为橙色
    textAttrs[NSForegroundColorAttributeName] = [UIColor whiteColor];
    [appearance setTitleTextAttributes:textAttrs forState:UIControlStateNormal];
    
    //2.设置高亮状态下文字的属性
    NSMutableDictionary *hightextAttrs = [NSMutableDictionary dictionaryWithDictionary:textAttrs];
    //设置颜色为红色
    hightextAttrs[NSForegroundColorAttributeName] = [UIColor whiteColor];
    [appearance setTitleTextAttributes:hightextAttrs forState:UIControlStateHighlighted];
    
    //3.设置不可用状态下文字的属性
    NSMutableDictionary *disabletextAttrs = [NSMutableDictionary dictionaryWithDictionary:textAttrs];
    disabletextAttrs[NSForegroundColorAttributeName] = [UIColor whiteColor];
    [appearance setTitleTextAttributes:disabletextAttrs forState:UIControlStateDisabled];
}

-(void)setTabBar{
    //TabBar
    [UITabBar appearance].barTintColor = [UIColor whiteColor];//设置背景色
    [UITabBar appearance].tintColor = DH_Color_UIColorFromRGB(0x05B804);//设置Tabbar选中的颜色
    [UITabBar appearance].backgroundColor = [UIColor whiteColor];
    [UITabBar appearance].shadowImage = [self imageWithColor:DH_UIColorFromRGB(0xF2F2F2) size:CGSizeMake(SCREEN_WIDTH, 0.5)];
    if (@available(iOS 13.0, *)) {
        UITabBarAppearance *tabAppearance = [[UITabBarAppearance alloc] init];
        [tabAppearance configureWithOpaqueBackground];
        tabAppearance.backgroundColor = [UIColor whiteColor];
        tabAppearance.shadowColor = DH_UIColorFromRGB(0xF2F2F2);
        UITabBarItemAppearance *itemAppearance = [[UITabBarItemAppearance alloc] init];
        itemAppearance.normal.titleTextAttributes = @{NSForegroundColorAttributeName: DH_Color_UIColorFromRGB(0x9C9C9C), NSFontAttributeName: [MyTool FONT:10]};
        itemAppearance.selected.titleTextAttributes = @{NSForegroundColorAttributeName: DH_Color_UIColorFromRGB(0x05B804), NSFontAttributeName: [MyTool FONT:10]};
        tabAppearance.stackedLayoutAppearance = itemAppearance;
        tabAppearance.inlineLayoutAppearance = itemAppearance;
        tabAppearance.compactInlineLayoutAppearance = itemAppearance;
        [UITabBar appearance].standardAppearance = tabAppearance;
        [UITabBar appearance].scrollEdgeAppearance = tabAppearance;
    }
    [[UITabBarItem appearance] setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:DH_Color_UIColorFromRGB(0x9C9C9C),NSForegroundColorAttributeName,[MyTool FONT:10],NSFontAttributeName, nil] forState:0];//6E777E DCE0E3
    [[UITabBarItem appearance] setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:DH_Color_UIColorFromRGB(0x05B804),NSForegroundColorAttributeName,[MyTool FONT:10],NSFontAttributeName, nil] forState:UIControlStateSelected];
    //    if (DH_IOSVersion >= 10.0) {
    //        [UITabBar appearance].unselectedItemTintColor = [UIColor blueColor];//设置Tabbar不选中的颜色
    //        [[UITabBarItem appearance] setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:[MyTool FONT:12],NSFontAttributeName, nil] forState:0];
    //        [[UITabBarItem appearance] setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:[MyTool FONT:12],NSFontAttributeName, nil] forState:UIControlStateSelected];
    //    }else{
    //        [[UITabBarItem appearance] setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:[UIColor blueColor],NSForegroundColorAttributeName,[MyTool FONT:12],NSFontAttributeName, nil] forState:0];
    //        [[UITabBarItem appearance] setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:[UIColor redColor],NSForegroundColorAttributeName,[MyTool FONT:12],NSFontAttributeName, nil] forState:UIControlStateSelected];
    //    }
    
    self.delegate = self;
}

-(UIImage *)imageWithColor:(UIColor *)color size:(CGSize)size {
    if (!color || size.width <= 0 || size.height <= 0) return nil;
    CGRect rect = CGRectMake(0.0f, 0.0f, size.width, size.height);
    UIGraphicsBeginImageContextWithOptions(rect.size, NO, 0);
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(context, color.CGColor);
    CGContextFillRect(context, rect);
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}


- (void)updateLogin:(NSNotification*)noti{
    self.selectedIndex=1;
    
    [self tabBar:self.tabBar didSelectItem:self.tabBar.items[1]];
}

-   (void)TiaoZhuan:(NSNotification*)noti
{
    self.selectedIndex = 2;
    //self.tabBar.selectedItem = 1;
    [self tabBar:self.tabBar didSelectItem:self.tabBar.items[2]];
}

#pragma mark - 透传消息传来了
- (void)messagesDidReceive:(NSArray *)aMessages
{
    [self didReceiveMessages:aMessages];
}

- (void)didReceiveMessages:(NSArray *)aMessages{
    
    //唯一的透传，刷新申请代理的刷新
    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupAchieveUnAduitCount" object:nil];
}

#pragma mark - 透传消息传来了
- (void)didReceiveCmdMessages:(NSArray *)aCmdMessages
{
 //唯一的透传，刷新申请代理的刷新
    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupAchieveUnAduitCount" object:nil];
}

#pragma mark - 分享页面回来，跳往搜索页
-(void)mainNoti_Share_gotoSearchVCWithNoti:(NSNotification *)noti{
    
    NSLog(@"%@",noti.object);
    
    NSString *backStr = [NSString stringWithFormat:@"%@",noti.object];
    NSArray *array = [backStr componentsSeparatedByString:@"="];
    [self.navigationController popToRootViewControllerAnimated:NO];
    ZCZHomeSearchController *vc = [ZCZHomeSearchController new];
    vc.shareRoomId = array[1];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - 刷新头部数据
-(void)reloadHeadNumData{
    return;
    WS(weakSelf)
    [MyAPI AppSystemWordInfoWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSDictionary *objDic = [NSDictionary dictionaryWithDictionary:retmodel.retData];
            NSString *sendMsgTime = [NSString stringWithFormat:@"%@",[objDic objectForKey:@"sendMsgTime"]];
            NSArray *list = [NSArray arrayWithObject:[objDic objectForKey:@"list"]];
            NSString *length = [NSString stringWithFormat:@"%@",[objDic objectForKey:@"length"]];
            [MyTool saveSystemWordWithTime:sendMsgTime];
            [MyTool saveSystemWordWithWordArr:list[0]];
            [MyTool saveSystemWordWithLength:length];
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

#pragma mark - 获取所有未读群
-(void)raloadAllHomeMessageIsEnablePush{
    return;
    WS(weakSelf)
    [MyAPI AppGetAllHomeMessageIsEnablePushDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSString *allHomeMessageStr = [NSString stringWithFormat:@"%@",retmodel.retData];
            
            NSArray *arr = nil;
            
            if ([MyTool isNULL:allHomeMessageStr]) {
                arr = [NSArray new];
            }else{
                arr = [allHomeMessageStr componentsSeparatedByString:@","];
            }
            
            [MyTool saveAddHomeMessageIsEnableData:[NSMutableArray arrayWithArray:arr]];
            
        }else{
            
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        NSLog(@"%@",[error description]);
    }];
}

#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
            
            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
            peopleModel.avatarUrl = dAppManager.currentUser.avatarUrl;
            peopleModel.userid = dAppManager.currentUser.userid;
            peopleModel.nickname = dAppManager.currentUser.nickName;
            peopleModel.phone = [MyTool isNULL:dAppManager.currentUser.phone]?@"客服":dAppManager.currentUser.phone;
            peopleModel.proxy = dAppManager.currentUser.proxy;
            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
            
            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel object:nil userInfo:nil];
            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel_wallet object:nil userInfo:nil];
        }else{
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                EMError *error = [[EMClient sharedClient] logout:YES];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [weakSelf hideHud];
                    if (error != nil) {
                        [weakSelf showHint:error.errorDescription];
                    }
                    else{
                        [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
                        AppDelegate *appDele = [UIApplication sharedApplication].delegate;
                        appDele.window.rootViewController = [[UINavigationController alloc]initWithRootViewController:[ZCZLoginViewController new]];
                        
                        [MyTool SetInfoWith:@"username" AndValue:nil];
                        [MyTool SetInfoWith:@"phone" AndValue:nil];
                        [MyTool SetInfoWith:@"password" AndValue:nil];
                        [MyTool SetInfoWith:@"userid" AndValue:nil];
                        [MyTool removeUserModel];
                    }
                });
            });
        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
}


-(void)getCommonData{
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/common/getConfig",mainUrl_Base] Param:nil Result:^(id obj, id  _Nullable responseObject) {
        DHResultModel * retmodel = [DHCommonModel dh_setModelByData:responseObject];
        
        if (retmodel.retSuccess) {
            dAppManager.commonModel = retmodel.retData;
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
}

#pragma mark - 获取平台未读消息数
-(void)getPlatformUnReadNum{
    return;
    WS(weakSelf)
    [MyAPI AppPlatformNoticeListDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        if ([result isEqualToString:@"0"]){
            NSString *num = [NSString stringWithFormat:@"%@",retmodel.retData];
            [MyTool savePlatformNoticeUnReadNumWithNum:num];
//            [weakSelf setupUntreatedApplyCount];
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

#pragma mark - 获取平台未审核数
-(void)getAchieveUnAduitNum{
    return;
       WS(weakSelf)
    [MyAPI AppAchieveUnAduitWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSString *num = [NSString stringWithFormat:@"%@",retmodel.retData];
            [MyTool saveAchieveUnAduitNumWithNum:num];
//            [weakSelf setupAchieveUnAduitCount];
        }else{
            [weakSelf hideHud];
            [MBProgressHUD showError:message toView:self.view];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showError:@"获取失败"];
        NSLog(@"--------%@",error);
    }];
 
}

#pragma mark - 友盟分享---回调通知
-(void)UMShare_backMethod:(NSNotification *)notifi{
    NSLog(@"%@",notifi.userInfo);
    
    //"platformId=wechat" = "url.host";"platformId=wechat" = "url.host";
    //"response_from_qq" = "url.host";
    
//  1微信好友，2微信朋友圈，3QQ好友，4QQ空间

    
    NSString *status = notifi.object;
    
    if ([status isEqualToString:@"1"]) {
        NSDictionary *backDic = [NSDictionary dictionaryWithDictionary:notifi.userInfo];
        NSString *backStr = [NSString stringWithFormat:@"%@",[backDic objectForKey:@"url.host"]];
        NSString *type = @"";
        if ([backStr containsString:@"wechat"]) {
            type = @"1";
        }else{
             type = @"3";
        }
      
        [MyAPI  AppShareSuccessAfterActionWithType:type SuccessBlock:^(NSURLSessionDataTask *data, id json)  {
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [MBProgressHUD showSuccess:retmodel.retMsg];
            } else {
                [MBProgressHUD showError:retmodel.retMsg];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            
            [MBProgressHUD showSuccess:@"请求失败,请稍后重试" toView:self.view];
        }];
    }else{
        [MBProgressHUD showError:@"分享失败"];
    }
    
}



#pragma mark - 获取所有字典数据
-(void)getAllDicData{
    return;
    [MyAPI  AppGetAllDicDataSuccessBlock:^(NSURLSessionDataTask *data, id json)  {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
        
            
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        
        [MBProgressHUD showSuccess:@"请求失败,请稍后重试" toView:self.view];
        
    }];

}

#pragma mark - 顶部进入排行榜页面方法
- (void)enterListVCAction
{
    ZCZListViewController *addController = [[ZCZListViewController alloc] init];
    [self.navigationController pushViewController:addController animated:YES];
    
}

#pragma mark - 顶部进入搜索页面方法
- (void)searchVCAction
{
    SeachViewController *addController = [[SeachViewController alloc] init];
    [self.navigationController pushViewController:addController animated:YES];
    
}

-(void)loaDate3{
    return;
    NSMutableArray * nickNameArray= [NSMutableArray array];
    for (int i =0; i<self.contactsSource.count; i++) {
        NSString *userSection = [self.contactsSource objectAtIndex:(i)];
        [nickNameArray addObject:userSection];
    }
    
    NSString *data2 = [MyTool arrayToJson:nickNameArray];
    [MyAPI AppgetNickNamesWithNames:data2 WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSLog(@"==%@",dic);
        
        NSDictionary *dic1 = [MyTool DictionaryWithJsonString: dic[@"data"]];
        
        for (int i=0; i<nickNameArray.count; i++) {
            [MyTool SetInfoWith:[NSString stringWithFormat:@"%@nickName",nickNameArray[i]] AndValue:dic1[nickNameArray[i]][@"nickName"]];
            [MyTool SetInfoWith:[NSString stringWithFormat:@"%@head",nickNameArray[i]] AndValue:dic1[nickNameArray[i]][@"head"]];
        }
        
       
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        
    }];
    
}
//分段器点击事件
-(void)segMentedClick:(UISegmentedControl *)segmentedControl{
    NSLog(@"value:%ld",segmentedControl.selectedSegmentIndex);
    [[NSNotificationCenter defaultCenter]postNotificationName:mainNoti_Home_goto object:nil userInfo:@{@"value":[NSString stringWithFormat:@"%ld",(long)segmentedControl.selectedSegmentIndex]}];
}


-(void)On{
    
    self.isOn = YES;
}
-(void)Off{
     
    self.isOn = NO;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

- (void)mySet
{
    
}

- (void)zhankai
{
    [JMDropMenu showDropMenuFrame:CGRectMake(SCREEN_WIDTH-130, SCREEN_NavigationBarHeight, 120, 200) ArrowOffset:90 TitleArr:@[@"创建群聊",@"加入群聊",@"添加朋友",@"扫一扫"] ImageArr:@[@"qunliao",@"sousuo",@"tongxunlu",@"saoyisao"] Type:JMDropMenuTypeWeChat LayoutType:JMDropMenuLayoutTypeNormal RowHeight:50 Delegate:self];
}

-   (void)didSelectRowAtIndex:(NSInteger)index Title:(NSString *)title Image:(NSString *)image
{
    if (index==0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"创建群聊" message:@"请联系客服" preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    }
    else if (index==1)
    {
        SeachViewController *addController = [[SeachViewController alloc] init];
        [self.navigationController pushViewController:addController animated:YES];
    }
    else if (index==2)
    {
        [self.navigationController pushViewController:[AddFriendViewController new] animated:YES];
    }
    else
    {
        [self.navigationController pushViewController:[SweepViewController new] animated:YES];
    }
}

#pragma mark - UITabBarDelegate
- (void)tabBar:(UITabBar *)tabBar didSelectItem:(UITabBarItem *)item{
    if (item.tag == 0) {
        self.title = @"爱信";
//        self.navigationItem.rightBarButtonItem = nil;// [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"tianjia16"] style:UIBarButtonItemStyleDone target:self action:@selector(liaottianAddMethod)];
        self.navigationItem.leftBarButtonItem = nil;
        UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
        rightBtn.image=[UIImage imageNamed:@"zhankai"];
        rightBtn.target = self;
        rightBtn.action = @selector(zhankai);
        self.navigationItem.rightBarButtonItem = rightBtn;
    }else if (item.tag == 1){
        self.title = @"通讯录";
//        self.navigationItem.rightBarButtonItem = nil;
        UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
        rightBtn.image=[UIImage imageNamed:@"tongxunlu"];
        rightBtn.target = self;
        rightBtn.action = @selector(liaottianAddMethod);
        self.navigationItem.rightBarButtonItem = rightBtn;
        self.navigationItem.leftBarButtonItem = nil;
    }else if (item.tag == 2){
        self.title = @"发现";
        self.navigationItem.leftBarButtonItem = nil;
        self.navigationItem.rightBarButtonItem = nil;
    }else if (item.tag == 3){
        self.title = @"我的";
        self.navigationItem.rightBarButtonItem = nil;
        self.navigationItem.leftBarButtonItem = nil;
    }
}
//聊天添加
-(void)liaottianAddMethod{
    [self.navigationController pushViewController:[AddFriendViewController new] animated:YES];
}
//通讯录添加
-(void)tongxunluAddMethod{
    ChatViewController * chat = [[ChatViewController alloc]initWithConversationChatter:@"129-aixin" conversationType:EMConversationTypeChat];
    chat.titleName = @"129-aixin";
    [self.navigationController pushViewController:chat animated:YES];
}
//#pragma mark - 进入通讯录页面
//-(void)enterAddressListAction{
//    AdressBookVC *vc = [[AdressBookVC alloc] initWithNibName:nil bundle:nil];
//    [self.navigationController pushViewController:vc animated:YES];
//}

#pragma mark - private

- (void)setupSubviews
{
    //房间
    _roomVC = [[ConversationListController alloc] initWithNibName:nil bundle:nil];
    _roomVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"爱信"
                                                       image:[[UIImage imageNamed:@"liaotian"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                               selectedImage:[[UIImage imageNamed:@"liaotian_sel"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    _roomVC.tabBarItem.tag = 0;
    _roomVC.tabBarItem.accessibilityIdentifier = @"room";
    
    
    //消息
    _chatListVC = [[CWTXLViewController alloc] initWithNibName:nil bundle:nil];
    //    [_chatListVC networkChanged:_connectionState];
    _chatListVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"通讯录"
                                                           image:[[UIImage imageNamed:@"tongxunl"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                                   selectedImage:[[UIImage imageNamed:@"tongxunl_sel"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    _chatListVC.tabBarItem.tag = 1;
    _chatListVC.tabBarItem.accessibilityIdentifier = @"conversation";
    
    //服务中心
    _contactsVC = [[CWGZViewController alloc] initWithNibName:nil bundle:nil];
    _contactsVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"发现"
                                                           image:[[UIImage imageNamed:@"game"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                                   selectedImage:[[UIImage imageNamed:@"game_sel"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    _contactsVC.tabBarItem.tag = 2;
    _contactsVC.tabBarItem.accessibilityIdentifier = @"contact";
    
    //我的
    _mineVC = [[CWMineViewController alloc] init];
    _mineVC.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"我的"
                                                       image:[[UIImage imageNamed:@"wode"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]
                                               selectedImage:[[UIImage imageNamed:@"wode_sel"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    _mineVC.tabBarItem.tag = 3;
    _mineVC.tabBarItem.accessibilityIdentifier = @"setting";
    
    self.viewControllers = @[_roomVC, _chatListVC, _contactsVC, _mineVC];
}


#pragma mark - 消息未读消息数
-(void)setupUnreadMessageCount
{
    NSArray *conversations =  [[EMClient sharedClient].chatManager getAllConversations];
    NSInteger unreadCount = 0;
    for (EMConversation *conversation in conversations) {
        
        EaseConversationModel *model = nil;
 
        model = [[EaseConversationModel alloc] initWithConversation:conversation];

        id<IConversationModel> newModel = model;
        NSLog(@"%@",newModel.title);
        
        if (![newModel.title isEqualToString:HX_redMsg_admin]) {
            unreadCount += conversation.unreadMessagesCount;
            
        }
    }
        

    if (_roomVC) {
        if (unreadCount > 0) {
            _roomVC.tabBarItem.badgeValue = [NSString stringWithFormat:@"%i",(int)unreadCount];
        }else{
            _roomVC.tabBarItem.badgeValue = nil;
        }
    }

    _contactsVCUnreadCount = unreadCount;
    
    //app图标显示的未读消息数
    [self APPIconShowUnReadNum];
}

#pragma mark - 服务中心未读消息数
- (void)setupUntreatedApplyCount
{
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
    
    if (_contactsVC) {
        NSString *platNum = [MyTool getPlatformNoticeUnReadNum];
        if ([MyTool isNULL:platNum] || [platNum integerValue] == 0) {
            
        }else{
            unreadCount += [platNum integerValue];
        }
        
//        if (unreadCount > 0) {
//            _contactsVC.tabBarItem.badgeValue = [NSString stringWithFormat:@"%i",(int)unreadCount];
//        }else{
//            _contactsVC.tabBarItem.badgeValue = nil;
//        }
//        [_contactsVC.tableView reloadData];
    }
    
//    _contactsVCUnreadCount = unreadCount;
    //app图标显示的未读消息数
    [self APPIconShowUnReadNum];
}

#pragma mark - 获取平台未审核数
- (void)setupAchieveUnAduitCount
{
    NSInteger unreadCount = 0;
    if (_mineVC) {
        NSString *platNum = [MyTool getAchieveUnAduitNum];
        if ([MyTool isNULL:platNum] || [platNum integerValue] == 0) {
            
        }else{
            unreadCount += [platNum integerValue];
        }
        
        if (unreadCount > 0) {
            _mineVC.tabBarItem.badgeValue = [NSString stringWithFormat:@"%i",(int)unreadCount];
        }else{
            _mineVC.tabBarItem.badgeValue = nil;
        }
    }
//    _mineVCUnreadCount = unreadCount;
    //app图标显示的未读消息数
    [self APPIconShowUnReadNum];
}


#pragma mark - app图标显示的未读消息数
-(void)APPIconShowUnReadNum{
    UIApplication *application = [UIApplication sharedApplication];
    [application setApplicationIconBadgeNumber:_contactsVCUnreadCount] ;
}

- (void)networkChanged:(EMConnectionState)connectionState
{
    _connectionState = connectionState;
//    [_chatListVC networkChanged:connectionState];
}

- (void)playSoundAndVibration:(BOOL)CTR{
    BOOL ison = YES;
    
    NSString *ctr = [MyTool GetInfoWith:@"switch"];
    if ([ctr isEqualToString: @"off"]) {
        ison = NO;
    }else{
        ison = YES;
    }
    
    if (self.isOn == YES && ison == YES) {
    NSTimeInterval timeInterval = [[NSDate date]
                                   timeIntervalSinceDate:self.lastPlaySoundDate];
    if (timeInterval < kDefaultPlaySoundInterval) {
        //如果距离上次响铃和震动时间太短, 则跳过响铃
        NSLog(@"skip ringing & vibration %@, %@", [NSDate date], self.lastPlaySoundDate);
        return;
    }
    
    //保存最后一次响铃时间
    self.lastPlaySoundDate = [NSDate date];
    
    // 收到消息时，播放音频
    [[EMCDDeviceManager sharedInstance] playNewMessageSound];
    // 收到消息时，震动
    [[EMCDDeviceManager sharedInstance] playVibration];
    }else{
        NSLog(@"你执行改声音了吗");
        return;
    }
        
}

- (void)showNotificationWithMessage:(EMMessage *)message
{
    EMPushOptions *options = [[EMClient sharedClient] pushOptions];
    NSString *alertBody = nil;
    if (options.displayStyle == EMPushDisplayStyleMessageSummary) {
        EMMessageBody *messageBody = message.body;
        NSString *messageStr = nil;
        switch (messageBody.type) {
            case EMMessageBodyTypeText:
            {
                messageStr = ((EMTextMessageBody *)messageBody).text;
            }
                break;
            case EMMessageBodyTypeImage:
            {
                messageStr = NSLocalizedString(@"message.image", @"Image");
            }
                break;
            case EMMessageBodyTypeLocation:
            {
                messageStr = NSLocalizedString(@"message.location", @"Location");
            }
                break;
            case EMMessageBodyTypeVoice:
            {
                messageStr = NSLocalizedString(@"message.voice", @"Voice");
            }
                break;
            case EMMessageBodyTypeVideo:{
                messageStr = NSLocalizedString(@"message.video", @"Video");
            }
                break;
            default:
                break;
        }

        do {
            NSString *title = [[UserProfileManager sharedInstance] getNickNameWithUsername:message.from];
            if (message.chatType == EMChatTypeGroupChat) {
                NSDictionary *ext = message.ext;
                if (ext && ext[kGroupMessageAtList]) {
                    id target = ext[kGroupMessageAtList];
                    if ([target isKindOfClass:[NSString class]]) {
                        if ([kGroupMessageAtAll compare:target options:NSCaseInsensitiveSearch] == NSOrderedSame) {
                            alertBody = [NSString stringWithFormat:@"%@%@", title, NSLocalizedString(@"group.atPushTitle", @" @ me in the group")];
                            break;
                        }
                    }
                    else if ([target isKindOfClass:[NSArray class]]) {
                        NSArray *atTargets = (NSArray*)target;
                        if ([atTargets containsObject:[EMClient sharedClient].currentUsername]) {
                            alertBody = [NSString stringWithFormat:@"%@%@", title, NSLocalizedString(@"group.atPushTitle", @" @ me in the group")];
                            break;
                        }
                    }
                }
                NSArray *groupArray = [[EMClient sharedClient].groupManager getJoinedGroups];
                for (EMGroup *group in groupArray) {
                    if ([group.groupId isEqualToString:message.conversationId]) {
                        title = [NSString stringWithFormat:@"%@(%@)", message.from, group.subject];
                        break;
                    }
                }
            }
            else if (message.chatType == EMChatTypeChatRoom)
            {
                NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
                NSString *key = [NSString stringWithFormat:@"OnceJoinedChatrooms_%@", [[EMClient sharedClient] currentUsername]];
                NSMutableDictionary *chatrooms = [NSMutableDictionary dictionaryWithDictionary:[ud objectForKey:key]];
                NSString *chatroomName = [chatrooms objectForKey:message.conversationId];
                if (chatroomName)
                {
                    title = [NSString stringWithFormat:@"%@(%@)", message.from, chatroomName];
                }
            }

            alertBody = [NSString stringWithFormat:@"%@:%@", title, messageStr];
        } while (0);
    }
    else{
        alertBody = NSLocalizedString(@"receiveMessage", @"you have a new message");
    }

    NSTimeInterval timeInterval = [[NSDate date] timeIntervalSinceDate:self.lastPlaySoundDate];
    BOOL playSound = NO;
    if (!self.lastPlaySoundDate || timeInterval >= kDefaultPlaySoundInterval) {
        self.lastPlaySoundDate = [NSDate date];
        playSound = YES;
    }

    NSMutableDictionary *userInfo = [NSMutableDictionary dictionary];
    [userInfo setObject:[NSNumber numberWithInt:message.chatType] forKey:kMessageType];
    [userInfo setObject:message.conversationId forKey:kConversationChatter];

    //发送本地推送
    if (NSClassFromString(@"UNUserNotificationCenter")) {
        UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:0.01 repeats:NO];
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        if (playSound) {
            content.sound = [UNNotificationSound defaultSound];
        }
        content.body =alertBody;
        content.userInfo = userInfo;
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:message.messageId content:content trigger:trigger];
        [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:nil];
    }
    else {
        UILocalNotification *notification = [[UILocalNotification alloc] init];
        notification.fireDate = [NSDate date]; //触发通知的时间
        notification.alertBody = alertBody;
        notification.alertAction = NSLocalizedString(@"open", @"Open");
        notification.timeZone = [NSTimeZone defaultTimeZone];
        if (playSound) {
            notification.soundName = UILocalNotificationDefaultSoundName;
        }
        notification.userInfo = userInfo;
        
        //发送通知
        [[UIApplication sharedApplication] scheduleLocalNotification:notification];
    }
}

#pragma mark - 自动登录回调

- (void)willAutoReconnect{
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSNumber *showreconnect = [ud objectForKey:@"identifier_showreconnect_enable"];
    if (showreconnect && [showreconnect boolValue]) {
        [self hideHud];
        [self showHint:NSLocalizedString(@"reconnection.ongoing", @"reconnecting...")];
    }
}

- (void)didAutoReconnectFinishedWithError:(NSError *)error{
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSNumber *showreconnect = [ud objectForKey:@"identifier_showreconnect_enable"];
    if (showreconnect && [showreconnect boolValue]) {
        [self hideHud];
        if (error) {
            [self showHint:NSLocalizedString(@"reconnection.fail", @"reconnection failure, later will continue to reconnection")];
        }else{
            [self showHint:NSLocalizedString(@"reconnection.success", @"reconnection successful！")];
        }
    }
}

#pragma mark - public

- (void)jumpToChatList
{
    if ([self.navigationController.topViewController isKindOfClass:[ChatViewController class]]) {
//        ChatViewController *chatController = (ChatViewController *)self.navigationController.topViewController;
//        [chatController hideImagePicker];
    }
    else if(_chatListVC)
    {
        [self.navigationController popToViewController:self animated:NO];
        [self setSelectedViewController:_chatListVC];
    }
}

- (EMConversationType)conversationTypeFromMessageType:(EMChatType)type
{
    EMConversationType conversatinType = EMConversationTypeChat;
    switch (type) {
        case EMChatTypeChat:
            conversatinType = EMConversationTypeChat;
            break;
        case EMChatTypeGroupChat:
            conversatinType = EMConversationTypeGroupChat;
            break;
        case EMChatTypeChatRoom:
            conversatinType = EMConversationTypeChatRoom;
            break;
        default:
            break;
    }
    return conversatinType;
}

- (void)didReceiveLocalNotification:(UILocalNotification *)notification
{
    NSDictionary *userInfo = notification.userInfo;
    if (userInfo)
    {
        if ([self.navigationController.topViewController isKindOfClass:[ChatViewController class]]) {
//            ChatViewController *chatController = (ChatViewController *)self.navigationController.topViewController;
//            [chatController hideImagePicker];
        }
        
        NSArray *viewControllers = self.navigationController.viewControllers;
        [viewControllers enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(id obj, NSUInteger idx, BOOL *stop){
            if (obj != self)
            {
                if (![obj isKindOfClass:[ChatViewController class]])
                {
                    [self.navigationController popViewControllerAnimated:NO];
                }
                else
                {
                    NSString *conversationChatter = userInfo[kConversationChatter];
                    ChatViewController *chatViewController = (ChatViewController *)obj;
                    if (![chatViewController.conversation.conversationId isEqualToString:conversationChatter])
                    {
                        [self.navigationController popViewControllerAnimated:NO];
                        EMChatType messageType = [userInfo[kMessageType] intValue];
#ifdef REDPACKET_AVALABLE
                        chatViewController = [[RedPacketChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#else
                        chatViewController = [[ChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#endif
                        [self.navigationController pushViewController:chatViewController animated:NO];
                    }
                    *stop= YES;
                }
            }
            else
            {
                ChatViewController *chatViewController = nil;
                NSString *conversationChatter = userInfo[kConversationChatter];
                EMChatType messageType = [userInfo[kMessageType] intValue];
#ifdef REDPACKET_AVALABLE
                chatViewController = [[RedPacketChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#else
                chatViewController = [[ChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#endif
                [self.navigationController pushViewController:chatViewController animated:NO];
            }
        }];
    }
    else if (_chatListVC)
    {
        [self.navigationController popToViewController:self animated:NO];
        [self setSelectedViewController:_chatListVC];
    }
}

- (void)didReceiveUserNotification:(UNNotification *)notification
{
    NSDictionary *userInfo = notification.request.content.userInfo;
    if (userInfo)
    {
        if ([self.navigationController.topViewController isKindOfClass:[ChatViewController class]]) {
            //            ChatViewController *chatController = (ChatViewController *)self.navigationController.topViewController;
            //            [chatController hideImagePicker];
        }

        NSArray *viewControllers = self.navigationController.viewControllers;
        [viewControllers enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(id obj, NSUInteger idx, BOOL *stop){
            if (obj != self)
            {
                if (![obj isKindOfClass:[ChatViewController class]])
                {
                    [self.navigationController popViewControllerAnimated:NO];
                }
                else
                {
                    NSString *conversationChatter = userInfo[kConversationChatter];
                    ChatViewController *chatViewController = (ChatViewController *)obj;
                    if (![chatViewController.conversation.conversationId isEqualToString:conversationChatter])
                    {
                        [self.navigationController popViewControllerAnimated:NO];
                        EMChatType messageType = [userInfo[kMessageType] intValue];
#ifdef REDPACKET_AVALABLE
                        chatViewController = [[RedPacketChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#else
                        chatViewController = [[ChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#endif
                        [self.navigationController pushViewController:chatViewController animated:NO];
                    }
                    *stop= YES;
                }
            }
            else
            {
                ChatViewController *chatViewController = nil;
                NSString *conversationChatter = userInfo[kConversationChatter];
                EMChatType messageType = [userInfo[kMessageType] intValue];
#ifdef REDPACKET_AVALABLE
                chatViewController = [[RedPacketChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#else
                chatViewController = [[ChatViewController alloc] initWithConversationChatter:conversationChatter conversationType:[self conversationTypeFromMessageType:messageType]];
#endif
                [self.navigationController pushViewController:chatViewController animated:NO];
            }
        }];
    }
    else if (_chatListVC)
    {
        [self.navigationController popToViewController:self animated:NO];
        [self setSelectedViewController:_chatListVC];
    }
}

@end
