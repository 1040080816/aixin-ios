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

#import "EaseMessageViewController.h"
#import "RoomViewController.h"
#import <Foundation/Foundation.h>
#import <Photos/Photos.h>
#import <AssetsLibrary/AssetsLibrary.h>
#import "NSDate+Category.h"
#import "EaseUsersListViewController.h"
#import "EaseMessageReadManager.h"
#import "EaseEmotionManager.h"
#import "EaseEmoji.h"
#import "EaseEmotionEscape.h"
#import "EaseCustomMessageCell.h"
#import "UIImage+EMGIF.h"
#import "EaseLocalDefine.h"
#import "EaseSDKHelper.h"
#import "RebRedPackageTableViewCell.h"
#import "FaRedPackageCell.h"
#import "ShouRedPackageCell.h"
#import "AddManCell.h"
#import "UIImageView+EMWebCache.h"
#import "TranforMoneyCell.h"
#import "TranforMoneyCell2.h"
#import "NIMaTableViewCell.h"
#import <AudioToolbox/AudioToolbox.h>
#import "LpPlaySound.h"
#import "ChatDemoHelper.h"
#import "OverdueTableViewCell.h"
#import "ZCZHXNormalCell.h"
#import "ZCZSystemNoticeCell.h"
#import "ZCZWithdrawalsNoticeCell.h"
#import "ZCZRegisterSendMoneyCell.h"
#import "ZCZMianWebViewController.h"
#import "ZCZAlipayCertificationController.h"
#import "CWFabaoViewController.h"
#import "DHZJJLVC.h"
#import "ZCZSystemWordModel.h"

#define KHintAdjustY    50
#define IOS_VERSION [[UIDevice currentDevice] systemVersion]>=9.0

@implementation EaseAtTarget
- (instancetype)initWithUserId:(NSString*)userId andNickname:(NSString*)nickname
{
    if (self = [super init]) {
        _userId = [userId copy];
        _nickname = [nickname copy];
    }
    return self;
}
@end

@interface EaseMessageViewController ()<EaseMessageCellDelegate,IconDelegate,RadRedPackageDelegate>
{
    UIMenuItem *_copyMenuItem;
    UIMenuItem *_deleteMenuItem;
    UILongPressGestureRecognizer *_lpgr;
    NSMutableArray *_atTargets;
    
    dispatch_queue_t _messageQueue;
}

@property (strong, nonatomic) id<IMessageModel> playingVoiceModel;
@property (nonatomic) BOOL isKicked;
@property (nonatomic) BOOL isPlayingAudio;
@property (nonatomic, strong) NSMutableArray *atTargets;
@property (nonatomic,assign)BOOL isDis;
@property (nonatomic,copy) NSString *cwLastForegroundMessageId;
@property (nonatomic, strong) NSMutableArray *arr1;
@property (nonatomic, strong) NSArray *arr2;

@property (nonatomic,copy)NSString *roomMasterName;
@property (nonatomic,copy)NSString *chatUserName;

@property (nonatomic,strong) NSArray <ZCZSystemWordModel *> *systemWordArr;
@property (nonatomic,weak) NSTimer *againTimer;
@property (nonatomic,assign) BOOL isAgainInput;

//输入框获取/失去焦点的时候状态栏变成白色背景，暂时没有找到处理方法，先在navbar中加一个红色view
@property (nonatomic,strong) UIView * navbarAddView;
@end

@implementation EaseMessageViewController

@synthesize conversation = _conversation;
@synthesize deleteConversationIfNull = _deleteConversationIfNull;
@synthesize messageCountOfPage = _messageCountOfPage;
@synthesize timeCellHeight = _timeCellHeight;
@synthesize messageTimeIntervalTag = _messageTimeIntervalTag;

- (instancetype)initWithConversationChatter:(NSString *)conversationChatter
                           conversationType:(EMConversationType)conversationType
{
    if ([conversationChatter length] == 0) {
        return nil;
    }
    
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _conversation = [[EMClient sharedClient].chatManager getConversation:conversationChatter type:conversationType createIfNotExist:YES];
        _messageCountOfPage = 50;
        _timeCellHeight = 30;
        _deleteConversationIfNull = YES;
        _scrollToBottomWhenAppear = YES;
        _messsagesSource = [NSMutableArray array];
        [_conversation markAllMessagesAsRead:nil];
        
        _roomId = self.conversation.conversationId;
    }
    return self;
}
- (instancetype)initWithConversationChatter:(NSString *)conversationChatter
                           conversationType:(EMConversationType)conversationType
                                   roomType:(NSInteger)roomType
{
    if ([conversationChatter length] == 0) {
        return nil;
    }
    
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _conversation = [[EMClient sharedClient].chatManager getConversation:conversationChatter type:conversationType createIfNotExist:YES];
        _messageCountOfPage = 50;
        _timeCellHeight = 30;
        _deleteConversationIfNull = YES;
        _scrollToBottomWhenAppear = YES;
        _messsagesSource = [NSMutableArray array];
        [_conversation markAllMessagesAsRead:nil];
        
        _roomId = self.conversation.conversationId;
        _roomType = [NSString stringWithFormat:@"%d",roomType];
    }
    return self;
}
-(void)getRoomMasterValue:(NSNotification *)not{
    NSString *roommasterName = not.userInfo[@"value"];
    NSString *roomType = not.userInfo[@"value1"];
   
    self.roomType = roomType;
    self.roomMasterName = roommasterName;
   
    
}
-(void)kefu:(NSNotification *)not{
    NSString *username = not.userInfo[@"username"];
    
    self.chatUserName = username;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _systemWordArr = [ZCZSystemWordModel mj_objectArrayWithKeyValuesArray:[MyTool getSystemWordWithWordArr]];
    
    if (self.conversation.type == EMConversationTypeChatRoom) {
        self.tableView.frame = CGRectMake(0, topViewHeight, self.view.frame.size.width, self.view.frame.size.height-46-SCREEN_TabBarFootHeight-topViewHeight);
    }else{
        self.tableView.frame = CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height-46-SCREEN_TabBarFootHeight);
    }

    _isAgainInput = YES;

    [self getOnlyStrWithParentCode:@"WELFARE" AndItemCode:nil AndStatus:0];
    
    self.userModel = [MyTool getUserModel];
    
    self.isDis = NO;
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(getRoomMasterValue:) name:@"roomMaster" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(kefu:) name:@"kefu" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(turnMoney:) name:@"turn" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(cw_contentSizeCategoryDidChange:) name:UIContentSizeCategoryDidChangeNotification object:nil];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor colorWithRed:248 / 255.0 green:248 / 255.0 blue:248 / 255.0 alpha:1.0];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.tableView registerNib:[UINib nibWithNibName:@"RebRedPackageTableViewCell" bundle:nil] forCellReuseIdentifier:@"RebRedPackageTableViewCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"FaRedPackageCell" bundle:nil] forCellReuseIdentifier:@"FaRedPackageCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"ShouRedPackageCell" bundle:nil] forCellReuseIdentifier:@"ShouRedPackageCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"AddManCell" bundle:nil] forCellReuseIdentifier:@"AddManCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"TranforMoneyCell" bundle:nil] forCellReuseIdentifier:@"TranforMoneyCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"TranforMoneyCell2" bundle:nil] forCellReuseIdentifier:@"TranforMoneyCell2"];
    [self.tableView registerNib:[UINib nibWithNibName:@"NIMaTableViewCell" bundle:nil] forCellReuseIdentifier:@"nima"];
    [self.tableView registerNib:[UINib nibWithNibName:@"OverdueTableViewCell" bundle:nil] forCellReuseIdentifier:@"overdue"];
    [self.tableView registerNib:[UINib nibWithNibName:@"ZCZRegisterSendMoneyCell" bundle:nil] forCellReuseIdentifier:@"ZCZRegisterSendMoneyCell"];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(hideImagePicker) name:@"hideImagePicker" object:nil];
    
    NSLog(@"%@",self.conversation.conversationId);
    NSLog(@"%@",self.conversation);
    NSLog(@"%@",self.conversation.ext);
    
    //Initialization
    CGFloat chatbarHeight = [EaseChatToolbar defaultHeight];
    self.peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:self.conversation.conversationId]];
    
    EMChatToolbarType barType = 0;
    EMChatToolbarSubType barSubType = 0;
    barType = self.conversation.type == EMConversationTypeChat ? EMChatToolbarTypeChat : EMChatToolbarTypeGroup;
    if (self.conversation.type == EMConversationTypeChat) {
        barType = EMChatToolbarTypeChat;
        barSubType = EMChatToolbarSubTypeChat_Kefu;
    }else{
        barType = EMChatToolbarTypeGroup;
        if ([self.roomType isEqualToString:@"2"]) {
            barSubType = EMChatToolbarSubTypeGroup_DuoLei;
        }else if ([self.roomType isEqualToString:@"1"]) {
            barSubType = EMChatToolbarSubTypeGroup_DanLei;
        }
    }
    self.chatToolbar = [[EaseChatToolbar alloc] initWithFrame:CGRectMake(0, self.view.frame.size.height - chatbarHeight, self.view.frame.size.width, chatbarHeight) type:barType roomType:barSubType conversationId:self.conversation.conversationId];
    self.chatToolbar.autoresizingMask = UIViewAutoresizingFlexibleTopMargin;
    
    //Initializa the gesture recognizer
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(keyBoardHidden:)];
    [self.view addGestureRecognizer:tap];
    
    _lpgr = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    _lpgr.minimumPressDuration = 0.5;
    [self.tableView addGestureRecognizer:_lpgr];
    
    _messageQueue = dispatch_queue_create("hyphenate.com", NULL);
    
    //Register the delegate


    if (self.conversation.type == EMConversationTypeChatRoom)
    {
        [self joinChatroom:self.conversation.conversationId];
    }
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(didBecomeActive)
                                                 name:UIApplicationDidBecomeActiveNotification
                                               object:nil];
    
    [[EMClient sharedClient].chatManager removeDelegate:self];
    [[EMClient sharedClient].roomManager removeDelegate:self];
    [EMCDDeviceManager sharedInstance].delegate = self;
    [[EMClient sharedClient].chatManager addDelegate:self delegateQueue:nil];
    [[EMClient sharedClient].roomManager addDelegate:self delegateQueue:nil];
    
    [[EaseBaseMessageCell appearance] setSendBubbleBackgroundImage:[[UIImage imageNamed:@"EaseUIResource.bundle/chat_sender_bg"] stretchableImageWithLeftCapWidth:5 topCapHeight:35]];
    [[EaseBaseMessageCell appearance] setRecvBubbleBackgroundImage:[[UIImage imageNamed:@"EaseUIResource.bundle/chat_receiver_bg"] stretchableImageWithLeftCapWidth:35 topCapHeight:35]];
    
    [[EaseBaseMessageCell appearance] setSendMessageVoiceAnimationImages:@[[UIImage imageNamed:@"EaseUIResource.bundle/chat_sender_audio_playing_full"], [UIImage imageNamed:@"EaseUIResource.bundle/chat_sender_audio_playing_000"], [UIImage imageNamed:@"EaseUIResource.bundle/chat_sender_audio_playing_001"], [UIImage imageNamed:@"EaseUIResource.bundle/chat_sender_audio_playing_002"], [UIImage imageNamed:@"EaseUIResource.bundle/chat_sender_audio_playing_003"]]];
    [[EaseBaseMessageCell appearance] setRecvMessageVoiceAnimationImages:@[[UIImage imageNamed:@"EaseUIResource.bundle/chat_receiver_audio_playing_full"],[UIImage imageNamed:@"EaseUIResource.bundle/chat_receiver_audio_playing000"], [UIImage imageNamed:@"EaseUIResource.bundle/chat_receiver_audio_playing001"], [UIImage imageNamed:@"EaseUIResource.bundle/chat_receiver_audio_playing002"], [UIImage imageNamed:@"EaseUIResource.bundle/chat_receiver_audio_playing003"]]];
    
    [[EaseBaseMessageCell appearance] setAvatarSize:40.f];
    [[EaseBaseMessageCell appearance] setAvatarCornerRadius:20.f];
    
    [[EaseChatBarMoreView appearance] setMoreViewBackgroundColor:[UIColor colorWithRed:240 / 255.0 green:242 / 255.0 blue:247 / 255.0 alpha:1.0]];
    
    NSLog(@"txrefresh5");
    [self tableViewDidTriggerHeaderRefresh];
    [self setupEmotion];
    
}

#pragma mark - 查询特定的数据(0:福利)
-(NSString *)getOnlyStrWithParentCode:(NSString *)parentCode AndItemCode:(NSString *)itemCode AndStatus:(NSInteger)status{
    self.welfareArr = [[NSMutableArray alloc]init];
    WS(weakSelf)
//    [MyAPI AppGetOnlyOneDicWithParentCode:parentCode WithItemCode:itemCode DataSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//        [weakSelf hideHud];
//        NSDictionary *dic = (NSDictionary *)json;
//        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//        NSLog(@"---------%@",dic);
//        
//        if ([result isEqualToString:@"0"]){
//            NSArray * welfareArray = [ZCZWelfareModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
//            NSMutableDictionary * mu = [[NSMutableDictionary alloc]init];
//            for (ZCZWelfareModel * welfareModel in welfareArray) {
//                [mu setObject:welfareModel forKey:welfareModel.itemCode];
//            }
//            weakSelf.welfareArr = mu;
//            [weakSelf.tableView reloadData];
//        }else{
//            [MBProgressHUD showError:message];
//        }
//    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//        [MBProgressHUD showSuccess:@"请求失败,请稍后重试"];
//        [weakSelf hideHud];
//    }];
    return nil;
}


/*!
 @method
 @brief 设置表情
 @discussion 加载默认表情，如果子类实现了dataSource的自定义表情回调，同时会加载自定义表情
 @result
 */
- (void)setupEmotion
{
    if ([self.dataSource respondsToSelector:@selector(emotionFormessageViewController:)]) {
        NSArray* emotionManagers = [self.dataSource emotionFormessageViewController:self];
        [self.faceView setEmotionManagers:emotionManagers];
        
    } else {
        NSMutableArray *names = [NSMutableArray array];
        for (int i=1; i<=141; i++) {
            NSString *str = [NSString stringWithFormat:@"f%3d",i];
            if(i<=9){
                str = [NSString stringWithFormat:@"f00%d",i];
            }else if(i<=99){
                str = [NSString stringWithFormat:@"f0%d",i];
            }
            
            [names addObject:str];
        }
        self.arr1 = names;
        NSArray *Name = @[@"[):]",
                           @"[:D]",
                           @"[;)]",
                           @"[:-o]",
                           @"[:p]",
                           @"[(H)]",
                           @"[:@]",
                           @"[:s]",
                           @"[:$]",
                           @"[:(]",
                           @"[:'(]",
                           @"[:|]",
                           @"[(a)]",
                           @"[8o|]",
                           @"[8-|]",
                           @"[+o(]",
                           @"[<o)]",
                           @"[|-)]",
                           @"[*-)]",
                           @"[:-#]",
                           @"[:-*]",
                           @"[^o)]",
                           @"[8-)]",
                           @"[(|)]",
                           @"[(u)]",
                           @"[(S)]",
                           @"[(*)]",
                           @"[(#)]",
                           @"[(R)]",
                           @"[({)]",
                           @"[(})]",
                           @"[(k)]",
                           @"[(F)]",
                           @"[(W)]",
                           @"[(D)]",
                           @"[:):]",
                           @"[::D]",
                           @"[:;)]",
                           @"[::-o]",
                           @"[::p]",
                           @"[)::(]",
                           @"[:):D:]",
                           @"[:);):]",
                           @"[:):-o:]",
                           @"[:):p:]",
                           @"[:)(H):]",
                           @"[:):@:]",
                           @"[:):s:]",
                           @"[:):$:]",
                           @"[::)):$:]",
                           @"[)::]",
                           @"[:D:]",
                           @"[;):]",
                           @"[:-o:]",
                           @"[:p:]",
                           @"[(H):]",
                           @"[:@:]",
                           @"[:s:]",
                           @"[:$:]",
                           @"[:(::(:]",
                           @"[:(::'(:]",
                           @"[:(::|:]",
                           @"[:(:(a):]",
                           @"[:(:8o|:]",
                           @"[:(:8-|:]",
                           @"[:(:+o(:]",
                           @"[:(:<o):]",
                           @"[:(:|-):]",
                           @"[:(:*-):]",
                           @"[:(:]",
                           @"[:'(:]",
                           @"[:|:]",
                           @"[(a):]",
                           @"[8o|:]",
                           @"[8-|:]",
                           @"[+o(:]",
                           @"[<o):]",
                           @"[|-):]",
                           @"[*-):]",
                           @"[:-#:]",
                           @"[:-*::]",
                           @"[^o)::]",
                           @"[8-)::]",
                           @"[(|)::]",
                           @"[(u)::]",
                           @"[(S)::]",
                           @"[(*)::]",
                           @"[(#)::]",
                           @"[(R)::]",
                           @"[({)::]",
                           @"[(})::]",
                           @"[(k)::]",
                           @"[(F)::]",
                           @"[(W)::]",
                           @"[(D)::]",
                           @"[:):::]",
                           @"[::D::]",
                           @"[:;)::]",
                           @"[::-o::]",
                           @"[::p::]",
                           @"[):::]",
                           @"[:D::]",
                           @"[;)::]",
                           @"[:-o::]",
                           @"[:p::]",
                           @"[(H)::]",
                           @"[:@::]",
                           @"[:s::]",
                           @"[:$::]",
                           @"[:(::]",
                           @"[:'(::]",
                           @"[:|::]",
                           @"[(a)::]",
                           @"[8o|::]",
                           @"[8-|::]",
                           @"[+o(::]",
                           @"[<o)::]",
                           @"[|-)::]",
                           @"[*-)::]",
                           @"[:-#::]",
                           @"[)::):]",
                           @"[:D:):]",
                           @"[;):):]",
                           @"[:-o:):]",
                           @"[:p:):]",
                           @"[(H):):]",
                           @"[:@:):]",
                           @"[:s:):]",
                           @"[:$:):]",
                           @"[:(:):]",
                           @"[:'(:):]",
                           @"[:|:):]",
                           @"[(a):):]",
                           @"[8o|:):]",
                           @"[8-|:):]",
                           @"[+o(:):]",
                           @"[<o):):]",
                           @"[|-):):]",
                           @"[*-):):]",
                           @"[:-#:):]",
                           @"[:-#:)::]"];
        self.arr2 = Name;
        NSMutableArray *emotions = [NSMutableArray array];
         int index = 0;
        for (NSString *name in names) {
           
            EaseEmotion *emotion = [[EaseEmotion alloc] initWithName:@"" emotionId:Name[index] emotionThumbnail:name emotionOriginal:name emotionOriginalURL:@"" emotionType:EMEmotionPng];
            [emotions addObject:emotion];
             index++;
        }
        EaseEmotion *emotion = [emotions objectAtIndex:0];
        EaseEmotionManager *manager= [[EaseEmotionManager alloc] initWithType:EMEmotionPng emotionRow:3 emotionCol:7 emotions:emotions tagImage:[UIImage imageNamed:emotion.emotionId]];
        [self.faceView setEmotionManagers:@[manager]];
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)dealloc
{
    
    NSLog(@"======dealloc");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    [[EMCDDeviceManager sharedInstance] stopPlaying];
    [EMCDDeviceManager sharedInstance].delegate = nil;
    
    if (_imagePicker){
        [_imagePicker dismissViewControllerAnimated:NO completion:nil];
        _imagePicker = nil;
    }
}

- (void)cw_contentSizeCategoryDidChange:(NSNotification *)notification
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.tableView reloadData];
    });
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
//    if (!self.navbarAddView) {
//        self.navbarAddView = [[UIView alloc]initWithFrame:CGRectMake(0, -SCREEN_StatuBarHeight, kScreen_Width, SCREEN_StatuBarHeight)];
//        self.navbarAddView.backgroundColor = [UIColor redColor];
//    }
//    [self.navigationController.navigationBar addSubview:self.navbarAddView];
    
    
    self.isViewDidAppear = YES;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
          [[EaseSDKHelper shareHelper] setIsShowingimagePicker:NO];
    });
     
    
    if (self.scrollToBottomWhenAppear) {
        [self _scrollViewToBottom:NO];
    }
//    self.scrollToBottomWhenAppear = YES;
    
    
}


- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    
    self.isViewDidAppear = NO;
    [[EMCDDeviceManager sharedInstance] disableProximitySensor];
}
-(void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    [self.navbarAddView removeFromSuperview];
}

#pragma mark - chatroom

- (void)saveChatroom:(EMChatroom *)chatroom
{
    NSString *chatroomName = chatroom.subject ? chatroom.subject : @"";
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *key = [NSString stringWithFormat:@"OnceJoinedChatrooms_%@", [[EMClient sharedClient] currentUsername]];
    NSMutableDictionary *chatRooms = [NSMutableDictionary dictionaryWithDictionary:[ud objectForKey:key]];
    if (![chatRooms objectForKey:chatroom.chatroomId])
    {
        [chatRooms setObject:chatroomName forKey:chatroom.chatroomId];
        [ud setObject:chatRooms forKey:key];
        [ud synchronize];
    }
}

/*!
 @method
 @brief 加入聊天室
 @discussion
 @result
 */
- (void)joinChatroom:(NSString *)chatroomId
{
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        EMError *error = nil;
        EMChatroom *chatroom = [[EMClient sharedClient].roomManager joinChatroom:chatroomId error:&error];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf) {
                EaseMessageViewController *strongSelf = weakSelf;
                [strongSelf hideHud];
                if (error != nil) {
                } else {
                    strongSelf.isJoinedChatroom = YES;
                    [strongSelf saveChatroom:chatroom];
                }
            }  else {
                if (!error || (error.code == EMErrorChatroomAlreadyJoined)) {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                        EMError *leaveError;
                        [[EMClient sharedClient].roomManager leaveChatroom:chatroomId error:&leaveError];
                        [[EMClient sharedClient].chatManager deleteConversation:chatroomId isDeleteMessages:YES completion:nil];
                    });
                }
            }
        });
    });
}

#pragma mark - EMChatManagerChatroomDelegate

- (void)didReceiveUserJoinedChatroom:(EMChatroom *)aChatroom
                            username:(NSString *)aUsername
{
    CGRect frame = self.chatToolbar.frame;
   
//    [self showHint:[NSString stringWithFormat:NSEaseLocalizedString(@"chatroom.join", @"\'%@\'join chatroom\'%@\'"), aUsername, aChatroom.chatroomId] yOffset:-frame.size.height + KHintAdjustY];
}

- (void)didReceiveUserLeavedChatroom:(EMChatroom *)aChatroom
                            username:(NSString *)aUsername
{
    CGRect frame = self.chatToolbar.frame;
//    [self showHint:[NSString stringWithFormat:NSEaseLocalizedString(@"chatroom.leave", @"\'%@\'leave chatroom\'%@\'"), aUsername, aChatroom.chatroomId] yOffset:-frame.size.height + KHintAdjustY];
}

- (void)didReceiveKickedFromChatroom:(EMChatroom *)aChatroom
                              reason:(EMChatroomBeKickedReason)aReason
{
    if ([_conversation.conversationId isEqualToString:aChatroom.chatroomId])
    {
        _isKicked = YES;
        CGRect frame = self.chatToolbar.frame;
//        [self showHint:[NSString stringWithFormat:NSEaseLocalizedString(@"chatroom.remove", @"be removed from chatroom\'%@\'"), aChatroom.chatroomId] yOffset:-frame.size.height + KHintAdjustY];
        [self.navigationController popToRootViewControllerAnimated:YES];
    }
}

#pragma mark - getter

- (UIImagePickerController *)imagePicker
{
    if (_imagePicker == nil) {
        _imagePicker = [[UIImagePickerController alloc] init];
        _imagePicker.modalPresentationStyle= UIModalPresentationOverFullScreen;
        _imagePicker.delegate = self;
    }
    
    return _imagePicker;
}

- (NSMutableArray*)atTargets
{
    if (!_atTargets) {
        _atTargets = [NSMutableArray array];
    }
    return _atTargets;
}

#pragma mark - setter

- (void)setIsViewDidAppear:(BOOL)isViewDidAppear
{
    _isViewDidAppear =isViewDidAppear;
    if (_isViewDidAppear)
    {
        NSMutableArray *unreadMessages = [NSMutableArray array];
        for (EMMessage *message in self.messsagesSource)
        {
            if ([self shouldSendHasReadAckForMessage:message read:NO])
            {
                [unreadMessages addObject:message];
            }
        }
        if ([unreadMessages count])
        {
            [self _sendHasReadResponseForMessages:unreadMessages isRead:YES];
        }
        
        [_conversation markAllMessagesAsRead:nil];
    }
}

- (void)setChatToolbar:(EaseChatToolbar *)chatToolbar
{
    //[_chatToolbar removeFromSuperview];
    
    
//    if (self.conversation.type==EMConversationTypeGroupChat) {
//        CGFloat chatbarHeight=[EaseChatToolbar defaultHeight];
//
//        UIView* downView=[[UIView alloc] initWithFrame:CGRectMake(0, SCREEN_HEIGHT - chatbarHeight-SCREEN_NavigationBarHeight-20, SCREEN_WIDTH, chatbarHeight+20)];
//        downView.backgroundColor=[UIColor whiteColor];
//        [self.view addSubview:downView];
//
//        NSArray* array=[NSArray arrayWithObjects:@"一键发包",@"余额",nil];
//        for (int i=0; i<2; i++) {
//            UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
//            if (i==0) {
//                btn.frame=CGRectMake(15, 3, SCREEN_WIDTH*0.7-30, 40);
//                btn.backgroundColor=DH_Color_UIColorFromRGB(0xf54f2d);
//                [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
//            }
//            else
//            {
//                btn.frame=CGRectMake(SCREEN_WIDTH*0.7, 3, SCREEN_WIDTH*0.3-15, 40);
//                btn.backgroundColor=[UIColor whiteColor];
//                [btn setTitleColor:DH_Color_UIColorFromRGB(0xf54f2d) forState:UIControlStateNormal];
//                btn.layer.borderColor=DH_Color_UIColorFromRGB(0xf54f2d).CGColor;
//                btn.layer.borderWidth=1.0f;
//            }
//            btn.layer.cornerRadius=5.0f;
//            btn.layer.masksToBounds=YES;
//            btn.tag=500+i;
//            btn.titleLabel.font=[MyTool FONT:15];
//            [btn setTitle:array[i] forState:UIControlStateNormal];
//            [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
//            [downView addSubview:btn];
//        }
//        [self.view bringSubviewToFront:downView];
//    }
//    else
//    {
//        _chatToolbar = chatToolbar;
//        if (_chatToolbar) {
//            [self.view addSubview:_chatToolbar];
//        }
//    }
    
    _chatToolbar = chatToolbar;
    if (_chatToolbar) {
        [self.view addSubview:_chatToolbar];
    }
    
    CGRect tableFrame = self.tableView.frame;
    if (self.conversation.type == EMConversationTypeChatRoom) {
        tableFrame.origin.y = topViewHeight;
        tableFrame.size.height = self.view.frame.size.height - 46-topViewHeight-SCREEN_TabBarFootHeight;
    }else{
        tableFrame.size.height = self.view.frame.size.height - 46-SCREEN_TabBarFootHeight;
    }
    self.tableView.frame = tableFrame;
    if ([chatToolbar isKindOfClass:[EaseChatToolbar class]]) {
        [(EaseChatToolbar *)self.chatToolbar setDelegate:self];
        self.chatBarMoreView = (EaseChatBarMoreView*)[(EaseChatToolbar *)self.chatToolbar moreView];
        NSString *roomType = self.roomType;
        NSString *roomMasterName = self.roomMasterName;
        self.chatBarMoreView.chatUserName = self.chatUserName;
        self.chatBarMoreView.roomMasterName = self.roomMasterName;
        self.faceView = (EaseFaceView*)[(EaseChatToolbar *)self.chatToolbar faceView];
        self.recordView = (EaseRecordView*)[(EaseChatToolbar *)self.chatToolbar recordView];
    }
}

-   (void)btnAct:(UIButton*)btn
{
    ZCZHomeListModel *homeListModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:_conversation.conversationId]];
    
    if (btn.tag==500) {
        if ([homeListModel.type isEqualToString:@"3"]) {
            [MBProgressHUD showError:@"无法进行此操作"];
        }
        else
        {
            CWFabaoViewController* cf=[[CWFabaoViewController alloc] init];
            cf.huanxinGroupId=homeListModel.huanxinGroupId;
//            cf.moneyMax=homeListModel.moneyMax;
//            cf.moneyMin=homeListModel.moneyMin;
            cf.odd=[NSString stringWithFormat:@"%.1f",[homeListModel.odds floatValue]];
            cf.amount=[NSString stringWithFormat:@"%@",homeListModel.amount];
            [self.navigationController pushViewController:cf animated:YES];
        }
    }
    else
    {
        UIAlertController *alretView = [UIAlertController alertControllerWithTitle:@"提示" message:[NSString stringWithFormat:@"余额： %.2f元",[self.userModel.funMoney floatValue]] preferredStyle:UIAlertControllerStyleAlert];
        [alretView addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alretView animated:YES completion:nil];
    }
}

- (void)setDataSource:(id<EaseMessageViewControllerDataSource>)dataSource
{
    _dataSource = dataSource;
    
    [self setupEmotion];
}

- (void)setDelegate:(id<EaseMessageViewControllerDelegate>)delegate
{
    _delegate = delegate;
}

#pragma mark - private helper

/*!
 @method
 @brief tableView滑动到底部
 @discussion 
 @result
 */
- (void)_scrollViewToBottom:(BOOL)animated
{
    
    if (self.tableView.contentSize.height > self.tableView.frame.size.height)
    {
        if (self.conversation.type == EMConversationTypeChatRoom) {
            CGPoint offset = CGPointMake(0, self.tableView.contentSize.height - self.tableView.frame.size.height);
            [self.tableView setContentOffset:offset animated:animated];
        }else{
            CGPoint offset = CGPointMake(0, self.tableView.contentSize.height - self.tableView.frame.size.height);
            [self.tableView setContentOffset:offset animated:animated];
        }
    }
}

/*!
 @method
 @brief 当前设备是否可以录音
 @discussion
 @result
 */
- (BOOL)_canRecord
{
    __block BOOL bCanRecord = YES;
    if ([[[UIDevice currentDevice] systemVersion] compare:@"7.0"] != NSOrderedAscending)
    {
        AVAudioSession *audioSession = [AVAudioSession sharedInstance];
        if ([audioSession respondsToSelector:@selector(requestRecordPermission:)]) {
            [audioSession performSelector:@selector(requestRecordPermission:) withObject:^(BOOL granted) {
                bCanRecord = granted;
            }];
        }
    }
    
    return bCanRecord;
}

- (void)showMenuViewController:(UIView *)showInView
                   andIndexPath:(NSIndexPath *)indexPath
                    messageType:(EMMessageBodyType)messageType
{
    if (_menuController == nil) {
        _menuController = [UIMenuController sharedMenuController];
    }
    
    if (_deleteMenuItem == nil) {
        _deleteMenuItem = [[UIMenuItem alloc] initWithTitle:NSEaseLocalizedString(@"delete", @"Delete") action:@selector(deleteMenuAction:)];
    }
    
    if (_copyMenuItem == nil) {
        _copyMenuItem = [[UIMenuItem alloc] initWithTitle:NSEaseLocalizedString(@"copy", @"Copy") action:@selector(copyMenuAction:)];
    }
    
    if (messageType == EMMessageBodyTypeText) {
        [_menuController setMenuItems:@[_copyMenuItem, _deleteMenuItem]];
    } else {
        [_menuController setMenuItems:@[_deleteMenuItem]];
    }
    [_menuController setTargetRect:showInView.frame inView:showInView.superview];
    [_menuController setMenuVisible:YES animated:YES];
}

- (void)_stopAudioPlayingWithChangeCategory:(BOOL)isChange
{
    //停止音频播放及播放动画
    [[EMCDDeviceManager sharedInstance] stopPlaying];
    [[EMCDDeviceManager sharedInstance] disableProximitySensor];
    [EMCDDeviceManager sharedInstance].delegate = nil;
    
    //    MessageModel *playingModel = [self.EaseMessageReadManager stopMessageAudioModel];
    //    NSIndexPath *indexPath = nil;
    //    if (playingModel) {
    //        indexPath = [NSIndexPath indexPathForRow:[self.dataSource indexOfObject:playingModel] inSection:0];
    //    }
    //
    //    if (indexPath) {
    //        dispatch_async(dispatch_get_main_queue(), ^{
    //            [self.tableView beginUpdates];
    //            [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
    //            [self.tableView endUpdates];
    //        });
    //    }
}

/*!
 @method
 @brief mov格式视频转换为MP4格式
 @discussion
 @param movUrl   mov视频路径
 @result  MP4格式视频路径
 */
- (NSURL *)_convert2Mp4:(NSURL *)movUrl
{
    NSURL *mp4Url = nil;
    AVURLAsset *avAsset = [AVURLAsset URLAssetWithURL:movUrl options:nil];
    NSArray *compatiblePresets = [AVAssetExportSession exportPresetsCompatibleWithAsset:avAsset];
    
    if ([compatiblePresets containsObject:AVAssetExportPresetHighestQuality]) {
        AVAssetExportSession *exportSession = [[AVAssetExportSession alloc]initWithAsset:avAsset
                                                                              presetName:AVAssetExportPresetHighestQuality];
        NSString *mp4Path = [NSString stringWithFormat:@"%@/%d%d.mp4", [EMCDDeviceManager dataPath], (int)[[NSDate date] timeIntervalSince1970], arc4random() % 100000];
        mp4Url = [NSURL fileURLWithPath:mp4Path];
        exportSession.outputURL = mp4Url;
        exportSession.shouldOptimizeForNetworkUse = YES;
        exportSession.outputFileType = AVFileTypeMPEG4;
        dispatch_semaphore_t wait = dispatch_semaphore_create(0l);
        [exportSession exportAsynchronouslyWithCompletionHandler:^{
            switch ([exportSession status]) {
                case AVAssetExportSessionStatusFailed: {
                    NSLog(@"failed, error:%@.", exportSession.error);
                } break;
                case AVAssetExportSessionStatusCancelled: {
                    NSLog(@"cancelled.");
                } break;
                case AVAssetExportSessionStatusCompleted: {
                    NSLog(@"completed.");
                } break;
                default: {
                    NSLog(@"others.");
                } break;
            }
            dispatch_semaphore_signal(wait);
        }];
        long timeout = dispatch_semaphore_wait(wait, DISPATCH_TIME_FOREVER);
        if (timeout) {
            NSLog(@"timeout.");
        }
        if (wait) {
            //dispatch_release(wait);
            wait = nil;
        }
    }
    
    return mp4Url;
}

/*!
 @method
 @brief 通过当前会话类型，返回消息聊天类型
 @discussion
 @result
 */
- (EMChatType)_messageTypeFromConversationType
{
    EMChatType type = EMChatTypeChat;
    switch (self.conversation.type) {
        case EMConversationTypeChat:
            type = EMChatTypeChat;
            break;
        case EMConversationTypeGroupChat:
            type = EMChatTypeGroupChat;
            break;
        case EMConversationTypeChatRoom:
            type = EMChatTypeChatRoom;
            break;
        default:
            break;
    }
    return type;
}

/*!
 @method
 @brief 下载消息附件
 @discussion
 @param message  待下载附件的消息
 @result
 */
- (void)_downloadMessageAttachments:(EMMessage *)message
{
    __weak typeof(self) weakSelf = self;
    void (^completion)(EMMessage *aMessage, EMError *error) = ^(EMMessage *aMessage, EMError *error) {
        if (!error)
        {
            [weakSelf _reloadTableViewDataWithMessage:message];
        }
        else
        {
            [weakSelf showHint:NSEaseLocalizedString(@"message.thumImageFail", @"thumbnail for failure!")];
        }
    };
    
    EMMessageBody *messageBody = message.body;
    if ([messageBody type] == EMMessageBodyTypeImage) {
        EMImageMessageBody *imageBody = (EMImageMessageBody *)messageBody;
        if (imageBody.thumbnailDownloadStatus > EMDownloadStatusSuccessed)
        {
            //download the message thumbnail
            [[[EMClient sharedClient] chatManager] downloadMessageThumbnail:message progress:nil completion:completion];
        }
    }
    else if ([messageBody type] == EMMessageBodyTypeVideo)
    {
        EMVideoMessageBody *videoBody = (EMVideoMessageBody *)messageBody;
        if (videoBody.thumbnailDownloadStatus > EMDownloadStatusSuccessed)
        {
            //download the message thumbnail
            [[[EMClient sharedClient] chatManager] downloadMessageThumbnail:message progress:nil completion:completion];
        }
    }
    else if ([messageBody type] == EMMessageBodyTypeVoice)
    {
        EMVoiceMessageBody *voiceBody = (EMVoiceMessageBody*)messageBody;
        if (voiceBody.downloadStatus > EMDownloadStatusSuccessed)
        {
            //download the message attachment
            [[EMClient sharedClient].chatManager downloadMessageAttachment:message progress:nil completion:^(EMMessage *message, EMError *error) {
                if (!error) {
                    [weakSelf _reloadTableViewDataWithMessage:message];
                }
                else {
                    [weakSelf showHint:NSEaseLocalizedString(@"message.voiceFail", @"voice for failure!")];
                }
            }];
        }
    }
}

/*!
 @method
 @brief 传入消息是否需要发动已读回执
 @discussion
 @param message  待判断的消息
 @param read     消息是否已读
 @result
 */
- (BOOL)shouldSendHasReadAckForMessage:(EMMessage *)message
                                   read:(BOOL)read
{
    NSString *account = [[EMClient sharedClient] currentUsername];
    if (message.chatType != EMChatTypeChat || message.isReadAcked || [account isEqualToString:message.from] || ([UIApplication sharedApplication].applicationState == UIApplicationStateBackground) || !self.isViewDidAppear)
    {
        return NO;
    }
    
    EMMessageBody *body = message.body;
    if (((body.type == EMMessageBodyTypeVideo) ||
         (body.type == EMMessageBodyTypeVoice) ||
         (body.type == EMMessageBodyTypeImage)) &&
        !read)
    {
        return NO;
    }
    else
    {
        return YES;
    }
}

/*!
 @method
 @brief 为传入的消息发送已读回执
 @discussion
 @param messages  待发送已读回执的消息数组
 @param isRead    是否已读
 @result
 */
- (void)_sendHasReadResponseForMessages:(NSArray*)messages
                                 isRead:(BOOL)isRead
{
    NSMutableArray *unreadMessages = [NSMutableArray array];
    for (NSInteger i = 0; i < [messages count]; i++)
    {
        EMMessage *message = messages[i];
        BOOL isSend = YES;
        if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:shouldSendHasReadAckForMessage:read:)]) {
            isSend = [_dataSource messageViewController:self
                         shouldSendHasReadAckForMessage:message read:isRead];
        }
        else{
            isSend = [self shouldSendHasReadAckForMessage:message
                                                      read:isRead];
        }
        
        if (isSend)
        {
            [unreadMessages addObject:message];
        }
    }
    
    if ([unreadMessages count])
    {
        for (EMMessage *message in unreadMessages)
        {
            [[EMClient sharedClient].chatManager sendMessageReadAck:message completion:nil];
        }
    }
}

- (BOOL)_shouldMarkMessageAsRead
{
    BOOL isMark = YES;
    if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewControllerShouldMarkMessagesAsRead:)]) {
        isMark = [_dataSource messageViewControllerShouldMarkMessagesAsRead:self];
    }
    else{
        if (([UIApplication sharedApplication].applicationState == UIApplicationStateBackground) || !self.isViewDidAppear)
        {
            isMark = NO;
        }
    }
    
    return isMark;
}

/*!
 @method
 @brief 位置消息被点击选择
 @discussion
 @param model 消息model
 @result
 */
- (void)_locationMessageCellSelected:(id<IMessageModel>)model
{
    _scrollToBottomWhenAppear = NO;
    
    EaseLocationViewController *locationController = [[EaseLocationViewController alloc] initWithLocation:CLLocationCoordinate2DMake(model.latitude, model.longitude)];
    [self.navigationController pushViewController:locationController animated:YES];
}

/*!
 @method
 @brief 视频消息被点击选择
 @discussion
 @param model 消息model
 @result
 */
- (void)_videoMessageCellSelected:(id<IMessageModel>)model
{
    _scrollToBottomWhenAppear = NO;
    
    EMVideoMessageBody *videoBody = (EMVideoMessageBody*)model.message.body;
    
    NSString *localPath = [model.fileLocalPath length] > 0 ? model.fileLocalPath : videoBody.localPath;
    if ([localPath length] == 0) {
        [self showHint:NSEaseLocalizedString(@"message.videoFail", @"video for failure!")];
        return;
    }
    
    dispatch_block_t block = ^{
        //send the acknowledgement
        [self _sendHasReadResponseForMessages:@[model.message]
                                       isRead:YES];
        
        NSURL *videoURL = [NSURL fileURLWithPath:localPath];
        MPMoviePlayerViewController *moviePlayerController = [[MPMoviePlayerViewController alloc] initWithContentURL:videoURL];
        [moviePlayerController.moviePlayer prepareToPlay];
        moviePlayerController.moviePlayer.movieSourceType = MPMovieSourceTypeFile;
        [self presentMoviePlayerViewControllerAnimated:moviePlayerController];
    };
    
    __weak typeof(self) weakSelf = self;
    void (^completion)(EMMessage *aMessage, EMError *error) = ^(EMMessage *aMessage, EMError *error) {
        if (!error)
        {
            [weakSelf _reloadTableViewDataWithMessage:aMessage];
        }
        else
        {
            [weakSelf showHint:NSEaseLocalizedString(@"message.thumImageFail", @"thumbnail for failure!")];
        }
    };
    
    if (videoBody.thumbnailDownloadStatus == EMDownloadStatusFailed || ![[NSFileManager defaultManager] fileExistsAtPath:videoBody.thumbnailLocalPath]) {
        [self showHint:@"begin downloading thumbnail image, click later"];
        [[EMClient sharedClient].chatManager downloadMessageThumbnail:model.message progress:nil completion:completion];
        return;
    }
    
    if (videoBody.downloadStatus == EMDownloadStatusSuccessed && [[NSFileManager defaultManager] fileExistsAtPath:localPath])
    {
        block();
        return;
    }
    
    [self showHudInView:self.view hint:NSEaseLocalizedString(@"message.downloadingVideo", @"downloading video...")];
    [[EMClient sharedClient].chatManager downloadMessageAttachment:model.message progress:nil completion:^(EMMessage *message, EMError *error) {
        [weakSelf hideHud];
        if (!error) {
            block();
        }else{
            [weakSelf showHint:NSEaseLocalizedString(@"message.videoFail", @"video for failure!")];
        }
    }];
}

/*!
 @method
 @brief 图片消息被点击选择
 @discussion
 @param model 消息model
 @result
 */
- (void)_imageMessageCellSelected:(id<IMessageModel>)model
{
    __weak EaseMessageViewController *weakSelf = self;
    EMImageMessageBody *imageBody = (EMImageMessageBody*)[model.message body];
    if ([imageBody type] == EMMessageBodyTypeImage) {
        if (imageBody.thumbnailDownloadStatus == EMDownloadStatusSuccessed) {
            if (imageBody.downloadStatus == EMDownloadStatusSuccessed)
            {
                //send the acknowledgement
                [weakSelf _sendHasReadResponseForMessages:@[model.message] isRead:YES];
                NSString *localPath = model.message == nil ? model.fileLocalPath : [imageBody localPath];
                if (localPath && localPath.length > 0) {
                    UIImage *image = [UIImage imageWithContentsOfFile:localPath];
                    
                    if (image)
                    {
                        [[EaseMessageReadManager defaultManager] showBrowserWithImages:@[image]];
                    }
                    else
                    {
                        NSLog(@"Read %@ failed!", localPath);
                    }
                    return;
                }
            }
            [weakSelf showHudInView:weakSelf.view hint:NSEaseLocalizedString(@"message.downloadingImage", @"downloading a image...")];
            [[EMClient sharedClient].chatManager downloadMessageAttachment:model.message progress:nil completion:^(EMMessage *message, EMError *error) {
                [weakSelf hideHud];
                if (!error) {
                    //send the acknowledgement
                    [weakSelf _sendHasReadResponseForMessages:@[model.message] isRead:YES];
                    NSString *localPath = message == nil ? model.fileLocalPath : [(EMImageMessageBody*)message.body localPath];
                    if (localPath && localPath.length > 0) {
                        UIImage *image = [UIImage imageWithContentsOfFile:localPath];
                        //                                weakSelf.isScrollToBottom = NO;
                        if (image)
                        {
                            [[EaseMessageReadManager defaultManager] showBrowserWithImages:@[image]];
                        }
                        else
                        {
                            NSLog(@"Read %@ failed!", localPath);
                        }
                        return ;
                    }
                }
                [weakSelf showHint:NSEaseLocalizedString(@"message.imageFail", @"image for failure!")];
            }];
        }else{
            //get the message thumbnail
            [[EMClient sharedClient].chatManager downloadMessageThumbnail:model.message progress:nil completion:^(EMMessage *message, EMError *error) {
                if (!error) {
                    [weakSelf _reloadTableViewDataWithMessage:model.message];
                }else{
                    [weakSelf showHint:NSEaseLocalizedString(@"message.thumImageFail", @"thumbnail for failure!")];
                }
            }];
        }
    }
}

/*!
 @method
 @brief 语音消息被点击选择
 @discussion
 @param model 消息model
 @result
 */
- (void)_audioMessageCellSelected:(id<IMessageModel>)model
{
    _scrollToBottomWhenAppear = NO;
    EMVoiceMessageBody *body = (EMVoiceMessageBody*)model.message.body;
    EMDownloadStatus downloadStatus = [body downloadStatus];
    if (downloadStatus == EMDownloadStatusDownloading) {
        [self showHint:NSEaseLocalizedString(@"message.downloadingAudio", @"downloading voice, click later")];
        return;
    }
    else if (downloadStatus == EMDownloadStatusFailed)
    {
        [self showHint:NSEaseLocalizedString(@"message.downloadingAudio", @"downloading voice, click later")];
        [[EMClient sharedClient].chatManager downloadMessageAttachment:model.message progress:nil completion:nil];
        return;
    }
    
    // play the audio
    if (model.bodyType == EMMessageBodyTypeVoice) {
        //send the acknowledgement
        [self _sendHasReadResponseForMessages:@[model.message] isRead:YES];
        __weak EaseMessageViewController *weakSelf = self;
        BOOL isPrepare = [[EaseMessageReadManager defaultManager] prepareMessageAudioModel:model updateViewCompletion:^(EaseMessageModel *prevAudioModel, EaseMessageModel *currentAudioModel) {
            if (prevAudioModel || currentAudioModel) {
                [weakSelf.tableView reloadData];
            }
        }];
        
        if (isPrepare) {
            _isPlayingAudio = YES;
            __weak EaseMessageViewController *weakSelf = self;
            [[EMCDDeviceManager sharedInstance] enableProximitySensor];
            [[EMCDDeviceManager sharedInstance] asyncPlayingWithPath:model.fileLocalPath completion:^(NSError *error) {
                [[EaseMessageReadManager defaultManager] stopMessageAudioModel];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [weakSelf.tableView reloadData];
                    weakSelf.isPlayingAudio = NO;
                    [[EMCDDeviceManager sharedInstance] disableProximitySensor];
                });
            }];
        }
        else{
            _isPlayingAudio = NO;
        }
    }
}

#pragma mark - pivate data

/*!
 @method
 @brief 加载历史消息
 @discussion
 @param messageId 参考消息的ID
 @param count     获取条数
 @param isAppend  是否在dataArray直接添加
 @result
 */
- (void)_loadMessagesBefore:(NSString*)messageId
                      count:(NSInteger)count
                     append:(BOOL)isAppend
{
    __weak typeof(self) weakSelf = self;
    void (^refresh)(NSArray *messages) = ^(NSArray *messages) {
        dispatch_async(_messageQueue, ^{
            //Format the message
            NSArray *formattedMessages = [weakSelf formatMessages:messages];
            
            //Refresh the page
            dispatch_async(dispatch_get_main_queue(), ^{
                EaseMessageViewController *strongSelf = weakSelf;
                if (strongSelf) {
                    NSInteger scrollToIndex = 0;
                    if (isAppend) {
                        [strongSelf.messsagesSource insertObjects:messages atIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [messages count])]];
                        
                        //Combine the message
                        id object = [strongSelf.dataArray firstObject];
                        if ([object isKindOfClass:[NSString class]]) {
                            NSString *timestamp = object;
                            [formattedMessages enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(id model, NSUInteger idx, BOOL *stop) {
                                if ([model isKindOfClass:[NSString class]] && [timestamp isEqualToString:model]) {
                                    [strongSelf.dataArray removeObjectAtIndex:0];
                                    *stop = YES;
                                }
                            }];
                        }
                        scrollToIndex = [strongSelf.dataArray count];
                        [strongSelf.dataArray insertObjects:formattedMessages atIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, [formattedMessages count])]];
                    }
                    else {
                        [strongSelf.messsagesSource removeAllObjects];
                        [strongSelf.messsagesSource addObjectsFromArray:messages];
                        
                        [strongSelf.dataArray removeAllObjects];
                        [strongSelf.dataArray addObjectsFromArray:formattedMessages];
                    }
                    
                    EMMessage *latest = [strongSelf.messsagesSource lastObject];
                    strongSelf.messageTimeIntervalTag = latest.timestamp;
                    
                    [strongSelf.tableView reloadData];
                    
                    [strongSelf.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:[self.dataArray count] - scrollToIndex - 1 inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:NO];
                }
            });
            
            //re-download all messages that are not successfully downloaded
            for (EMMessage *message in messages)
            {
                [weakSelf _downloadMessageAttachments:message];
            }
            
            //send the read acknoledgement
            [weakSelf _sendHasReadResponseForMessages:messages
                                               isRead:NO];
        });
    };
    
    [self.conversation loadMessagesStartFromId:messageId count:(int)count searchDirection:EMMessageSearchDirectionUp completion:^(NSArray *aMessages, EMError *aError) {
        if (!aError && [aMessages count]) {
            refresh(aMessages);
        }
    }];
}

#pragma mark - GestureRecognizer

-(void)keyBoardHidden:(UITapGestureRecognizer *)tapRecognizer
{
    
    if (tapRecognizer.state == UIGestureRecognizerStateEnded) {
        [self.chatToolbar endEditing:YES];
        if (self.conversation.type == EMConversationTypeChatRoom) {
             self.tableView.frame = CGRectMake(0, topViewHeight, self.view.width, self.view.height-46-topViewHeight-SCREEN_TabBarFootHeight);
        }else{
        self.tableView.frame = CGRectMake(0, 0, self.view.width, self.view.height-46-SCREEN_TabBarFootHeight);
        }
    }
}

- (void)handleLongPress:(UILongPressGestureRecognizer *)recognizer
{
    if (recognizer.state == UIGestureRecognizerStateBegan && [self.dataArray count] > 0 )
    {
        CGPoint location = [recognizer locationInView:self.tableView];
        NSIndexPath * indexPath = [self.tableView indexPathForRowAtPoint:location];
        BOOL canLongPress = NO;
        if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:canLongPressRowAtIndexPath:)]) {
            canLongPress = [_dataSource messageViewController:self
                                   canLongPressRowAtIndexPath:indexPath];
        }
        
        if (!canLongPress) {
            return;
        }
        
        if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:didLongPressRowAtIndexPath:)]) {
            [_dataSource messageViewController:self
                    didLongPressRowAtIndexPath:indexPath];
        }
        else{
            id object = [self.dataArray objectAtIndex:indexPath.row];
            if (![object isKindOfClass:[NSString class]]) {
                EaseMessageCell *cell = (EaseMessageCell *)[self.tableView cellForRowAtIndexPath:indexPath];
                [cell becomeFirstResponder];
                _menuIndexPath = indexPath;
                [self showMenuViewController:cell.bubbleView andIndexPath:indexPath messageType:cell.model.bodyType];
            }
        }
    }
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    return [self.dataArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    id object = [self.dataArray objectAtIndex:indexPath.row];
    //time cell
    if ([object isKindOfClass:[NSString class]]) {
        NSString *TimeCellIdentifier = [EaseMessageTimeCell cellIdentifier];
        EaseMessageTimeCell *timeCell = (EaseMessageTimeCell *)[tableView dequeueReusableCellWithIdentifier:TimeCellIdentifier];
        
        if (timeCell == nil) {
            timeCell = [[EaseMessageTimeCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:TimeCellIdentifier];
            timeCell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        timeCell.title = object;
        return timeCell;
    }
    else{
        
        id<IMessageModel> model = object;
        
        //        NSLog(@"model%d",model.bodyType);
        //
        NSLog(@"model.message.ext = %@",model.message.ext);
        //红包类型
        NSString * msgType = [model.message.ext objectForKey:@"msgType"];
        
        if ([msgType isEqualToString:HX_redMsg_admin]) {
            static NSString *reuseIdentifier = @"cell";
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuseIdentifier];
            if (!cell)
            {
                cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:reuseIdentifier];
            }
            return cell;
        }
        
        //判断是否发声音
        if (_delegate && [_delegate respondsToSelector:@selector(messageViewController:cellForMessageModel:)]) {
            UITableViewCell *cell = [_delegate messageViewController:tableView cellForMessageModel:model];
            if (cell) {
                if ([cell isKindOfClass:[EaseMessageCell class]]) {
                    EaseMessageCell *emcell= (EaseMessageCell*)cell;
                    if (emcell.delegate == nil) {
                        emcell.delegate = self;
                    }
                    NSLog(@"我发送了表情");
                }
                
                return cell;
            }
        }
        //自定义表情
        if (_dataSource && [_dataSource respondsToSelector:@selector(isSelfEmotionMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isSelfEmotionMessageFormessageViewController:self messageModel:model];
            if (flag) {
                NSString *CellIdentifier = [EaseCustomMessageCell cellIdentifierWithModel:model];
                //send cell
                EaseCustomMessageCell *sendCell = (EaseCustomMessageCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
                
                // Configure the cell...
                if (sendCell == nil) {
                    sendCell.backgroundColor = [UIColor redColor];
                    sendCell = [[EaseCustomMessageCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier model:model];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                [sendCell CustEmBubbleView1:model];
                sendCell.model = model;
                ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[model.nickname stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
                sendCell.delegate = self;
                if(model.isSender){
                    //头像
                    [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                    sendCell.nameLabel.text =  peopleModel.nickname;
                    
                }else{
                    //头像
                    [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                    
                    sendCell.nameLabel.text =  peopleModel.nickname;
                }
                
                //字符串切割
                NSString *str1 = ((EMTextMessageBody *)model.message.body).text;
                
                NSString *didReceiveText = [EaseConvertToCommonEmoticonsHelper
                                            convertToSystemEmoticons:str1];
                sendCell.bubbleView.textLabel.attributedText =  [self emotionStrWithString:didReceiveText];
                return sendCell;
            }
        }
        //大表情
        if (_dataSource && [_dataSource respondsToSelector:@selector(isEmotionMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isEmotionMessageFormessageViewController:self messageModel:model];
            if (flag) {
                NSString *CellIdentifier = [EaseCustomMessageCell cellIdentifierWithModel:model];
                //send cell
                EaseCustomMessageCell *sendCell = (EaseCustomMessageCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
                
                // Configure the cell...
                if (sendCell == nil) {
                    sendCell.backgroundColor = [UIColor redColor];
                    sendCell = [[EaseCustomMessageCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier model:model];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                
                if (_dataSource && [_dataSource respondsToSelector:@selector(emotionURLFormessageViewController:messageModel:)]) {
                    EaseEmotion *emotion = [_dataSource emotionURLFormessageViewController:self messageModel:model];
                    if (emotion) {
                        model.image = [UIImage sd_animatedGIFNamed:emotion.emotionOriginal];
                        model.fileURLPath = emotion.emotionOriginalURL;
                    }
                }
                sendCell.model = model;
                ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[model.nickname stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
                
                sendCell.delegate = self;
                if(model.isSender){
                    [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.headImg] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                    
                    sendCell.nameLabel.text = peopleModel.nickname;
                }else{
                    [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.headImg] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                    
                    sendCell.nameLabel.text = peopleModel.nickname;
                }
                return sendCell;
            }
        }
#pragma mark 别人发出的红包
        //群惩罚红包。HX_redMsg
        if (_dataSource && [_dataSource respondsToSelector:@selector(isSenderRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isSenderRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                ShouRedPackageCell *sendCell = (ShouRedPackageCell *)[tableView dequeueReusableCellWithIdentifier:@"ShouRedPackageCell"];
                if (sendCell == nil) {
                    sendCell = [[ShouRedPackageCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ShouRedPackageCell"];
                }
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                [sendCell fuzhi:model WithIndexPath:indexPath];
                
                //                amount = 2;
                //                avatarurl = "/uploadFile/avatar/[2017-12-05-09-57-32]_0.8802187206865741.png";
                //                id = 44;
                //                money = "10.00";
                //                msgType = redpacket;
                //                nickname = "\U4f1a\U54586067";
                //                odds = "1.0";
                //                redPacketType = 1;
                //                redpacketid = 1381;
                //                remark = "\U606d\U559c\U53d1\U8d22";
                //                thunderPoint = 0;
                
                sendCell.delegate = self;
                
                ZCZHXRedMsgModel *redModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:model.message.ext];
                
                if (![MyTool isObjectNULL:redModel.isclick]) {
                    
                    [sendCell cw_setRedPacketOpened:YES];
                    
                }else{
                    [sendCell cw_setRedPacketOpened:NO];
                }
                
                [sendCell.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(redModel.headImg)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                sendCell.nameLabel.text = redModel.nickname;
                
                //                if ([redModel.odds isEqualToString:@"0"] || [MyTool isNULL:redModel.odds]) {
                //                    sendCell.cellContentLb.text = redModel.remark;
                //                    sendCell.cellPromptLb.text = [NSString stringWithFormat:@"%@        %@",@"爱信",@"24小时有效"];
                //                }else{
                //                    sendCell.cellPromptLb.text = @"爱信";
                //                    if ([redModel.redPacketType isEqualToString:homeType_DZ]) {
                //                        sendCell.cellContentLb.text = @"恭喜发财,大吉大利";
                //                    }else if([redModel.redPacketType isEqualToString:homeType_CL]){
                //                        sendCell.cellContentLb.text = [NSString stringWithFormat:@"%@/雷%@",redModel.money,redModel.thunderPoint];
                //                    }
                //                }
                sendCell.cellPromptLb.text = @"爱信红包";
                if ([redModel.redPacketType isEqualToString:homeType_DZ]) {
                    sendCell.cellContentLb.text = @"恭喜发财,大吉大利";
                }else{
                    sendCell.cellContentLb.text = [NSString stringWithFormat:@"%@ - %@",redModel.money,[redModel.thunderPoint stringByReplacingOccurrencesOfString:@"," withString:@""]];
                }
                return sendCell;
                
            }
        }
        
        //群不惩罚红包.HX_redMsg_basiccrowdcbag
        if (_dataSource && [_dataSource respondsToSelector:@selector(isNoPushSenderRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isNoPushSenderRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                ShouRedPackageCell *sendCell = (ShouRedPackageCell *)[tableView dequeueReusableCellWithIdentifier:@"ShouRedPackageCell"];
                if (sendCell == nil) {
                    sendCell = [[ShouRedPackageCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ShouRedPackageCell"];
                }
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                
                [sendCell fuzhi:model WithIndexPath:indexPath];
                sendCell.delegate = self;
                
                NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,model.message.ext[@"sendHead"]]];
                sendCell.cellContentLb.text = model.message.ext[@"bagInfo"][@"sendWord"];
                [sendCell.iconImage sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                sendCell.nameLabel.text = model.message.ext[@"nickName"];
                
                return sendCell;
                
            }
        }
        //个人对个人红包
        if (_dataSource && [_dataSource respondsToSelector:@selector(isNoPushOneToOneSenderRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isNoPushOneToOneSenderRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                ShouRedPackageCell *sendCell = (ShouRedPackageCell *)[tableView dequeueReusableCellWithIdentifier:@"ShouRedPackageCell"];
                
                if (sendCell == nil) {
                    sendCell = [[ShouRedPackageCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ShouRedPackageCell"];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                [sendCell fuzhi:model WithIndexPath:indexPath];
                sendCell.delegate = self;
                
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                
                if([MyTool JudgeIsEmpty: model.message.ext[@"messageinfo"]]){
                    sendCell.cellContentLb.text = @"恭喜发财，大吉大利";
                }else{
                    sendCell.cellContentLb.text = model.message.ext[@"messageinfo"];
                }
                
                
                NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,model.message.ext[@"head"]]];
                [sendCell.iconImage sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                
                sendCell.nameLabel.text =  [MyTool JudgeIsEmpty:model.message.ext[@"nickname"]] ? model.message.ext[@"username"]: model.message.ext[@"nickname"];
                
                
                return sendCell;
                
            }
        }
#pragma mark - 我发出红包
        //群惩罚红包
        if (_dataSource && [_dataSource respondsToSelector:@selector(isRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                FaRedPackageCell *sendCell = (FaRedPackageCell *)[tableView dequeueReusableCellWithIdentifier:@"FaRedPackageCell"];
                if (sendCell == nil) {
                    sendCell = [[FaRedPackageCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"FaRedPackageCell"];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                [sendCell fuzhi:model WithIndexPath:indexPath];
                sendCell.delegate = self;
                
                ZCZHXRedMsgModel *redModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:model.message.ext];
                
                if (![MyTool isObjectNULL:redModel.isclick]) {
                    
                    [sendCell cw_setRedPacketOpened:YES];
                    
                }else{
                    [sendCell cw_setRedPacketOpened:NO];
                }
                
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                [sendCell.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(redModel.headImg)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                
                sendCell.nameLabel.text = redModel.nickname;
                
                //                if ([redModel.odds isEqualToString:@"0"]|| [MyTool isNULL:redModel.odds]) {
                //                    sendCell.cellContentLb.text = redModel.remark;
                //                    sendCell.cellPromptLb.text = [NSString stringWithFormat:@"%@        %@",@"爱信",@"24小时有效"];
                //                }else{
                //                    sendCell.cellPromptLb.text = @"爱信";
                //                    if ([redModel.redPacketType isEqualToString:homeType_DZ]) {
                //                        sendCell.cellContentLb.text = @"恭喜发财,大吉大利";
                //                    }else if([redModel.redPacketType isEqualToString:homeType_CL]){
                //                        sendCell.cellContentLb.text = [NSString stringWithFormat:@"%@/雷%@",redModel.money,redModel.thunderPoint];;
                //                    }
                //                }
                sendCell.cellPromptLb.text = @"恭 喜 发 财";
                if ([redModel.redPacketType isEqualToString:homeType_DZ]) {
                    sendCell.cellContentLb.text = @"恭喜发财,大吉大利";
                }else{
                    sendCell.cellContentLb.text = [NSString stringWithFormat:@"%@ - %@",redModel.money,[redModel.thunderPoint stringByReplacingOccurrencesOfString:@"," withString:@""]];
                }
                return sendCell;
            }
        }
        //群不惩罚红包
        if (_dataSource && [_dataSource respondsToSelector:@selector(isNoPushRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isNoPushRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                FaRedPackageCell *sendCell = (FaRedPackageCell *)[tableView dequeueReusableCellWithIdentifier:@"FaRedPackageCell"];
                
                if (sendCell == nil) {
                    sendCell = [[FaRedPackageCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"FaRedPackageCell"];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                //                 NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,model.message.ext[@"sendHead"]]];
                
                NSString *username = [MyTool GetInfoWith:@"username"];
                NSString *nickname = [MyTool GetInfoWith:@"nickname"];
                NSString *head = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@head",username]];
                NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,head]];
                [sendCell.iconImage sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                sendCell.nameLabel.text = nickname == nil ? username: nickname;
                
                sendCell.delegate = self;
                NSString *ctr = [MyTool GetInfoWith:@"switch"];
                sendCell.cellContentLb.text = model.message.ext[@"bagInfo"][@"sendWord"];
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                sendCell.nameLabel.text = model.message.ext[@"nickName"];
                [sendCell fuzhi:model WithIndexPath:indexPath];
                
                return sendCell;
                
            }
        }
        //个人对个人红包
        if (_dataSource && [_dataSource respondsToSelector:@selector(isNoPushOneToOneRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isNoPushOneToOneRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                FaRedPackageCell *sendCell = (FaRedPackageCell *)[tableView dequeueReusableCellWithIdentifier:@"FaRedPackageCell"];
                
                if (sendCell == nil) {
                    sendCell = [[FaRedPackageCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"FaRedPackageCell"];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                NSString *username = [MyTool GetInfoWith:@"username"];
                NSString *head = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@head",username]];
                NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,head]];
                [sendCell.iconImage sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                sendCell.delegate = self;
                NSString *nickname = [MyTool GetInfoWith:@"nickname"];
                sendCell.nameLabel.text = nickname == nil ? username: nickname;
                if([MyTool JudgeIsEmpty: model.message.ext[@"messageinfo"]]){
                    sendCell.cellContentLb.text = @"恭喜发财，大吉大利";
                }else{
                    sendCell.cellContentLb.text = model.message.ext[@"messageinfo"];
                }
                
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                [sendCell fuzhi:model WithIndexPath:indexPath];
                
                return sendCell;
                
            }
        }
        
        ZCZHomeHXModel *redMsgModel = [ZCZHomeHXModel mj_objectWithKeyValues:model.message.ext];
        
#pragma mark - 红包提示消息（抢包、奖励等）
        if ([msgType isEqualToString:HX_redMsg_rab] || [msgType isEqualToString:HX_redMsg_welfare] || [msgType isEqualToString:HX_redMsg_punishment]) {
            
            if (_dataSource && [_dataSource respondsToSelector:@selector(isGetRedPackageMessageFormessageViewController:messageModel:)]) {
                BOOL flag = [_dataSource isGetRedPackageMessageFormessageViewController:self messageModel:model];
                if (flag) {
                    RebRedPackageTableViewCell *sendCell = (RebRedPackageTableViewCell *)[tableView dequeueReusableCellWithIdentifier:@"RebRedPackageTableViewCell"];
                    if (sendCell == nil) {
                        sendCell = [[RebRedPackageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RebRedPackageTableViewCell"];
                    }
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                    [sendCell.bgView.layer setCornerRadius:5];
                    [sendCell.bgView.layer setMasksToBounds:YES];
                    NSLog(@"%@  %@",self.userModel.nickName,redMsgModel.nickname);
                    
                    __weak typeof(self) weakSelf = self;
                    __block RebRedPackageTableViewCell * weakCell = sendCell;
                    __block ZCZHomeHXModel * weakRedModel = redMsgModel;
                    __block id<IMessageModel> weakmodel = model;
                    __block NSMutableAttributedString * weakstr;
                    dispatch_async(dispatch_get_global_queue(0, 0), ^{
                        // 处理耗时操作的代码块...
                        if ([weakRedModel.msgType isEqualToString:HX_redMsg_rab]) {
                            if ([weakSelf.userModel.nickName isEqualToString:weakRedModel.sendnickname]){
                                if ([weakSelf.userModel.nickName isEqualToString:weakRedModel.nickname]) {
                                    weakstr = [[NSMutableAttributedString alloc] initWithString:@"你领取了自己的红包"];
                                    [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(0, 1)];
                                    [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(4, 2)];
                                }else{
                                    weakstr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@领取了你的红包",weakRedModel.nickname]]   ;
                                    [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(0, weakRedModel.nickname.length)];
                                    [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(weakRedModel.nickname.length+3, 1)];
                                    
                                    [[NSNotificationCenter defaultCenter] postNotificationName:@"updateMoney" object:nil];
                                }
                            }else{
                                weakstr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"你领取了%@的红包",weakRedModel.sendnickname]]   ;
                                [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(4, weakRedModel.sendnickname.length)];
                                [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(0, 1)];
                            }
                        } else if([redMsgModel.msgType isEqualToString:HX_redMsg_welfare]){
                            
                            NSString *redUserName = nil;
                            if ([weakRedModel.id isEqualToString:weakSelf.userModel.userid]) {
                                redUserName = @"你";
                            }else{
                                if ([MyTool isNULL:weakRedModel.nickname]) {
                                    redUserName =  weakRedModel.name;
                                }else{
                                    redUserName =  weakRedModel.nickname;
                                }
                            }
                            NSString * redTypeName = @"";
                            NSLog(@"====weakSelf.welfareArr:%@，%d",weakSelf.welfareArr,[weakSelf.welfareArr count]);
                            if ([weakSelf.welfareArr count] > 0 && [weakSelf.welfareArr.allKeys containsObject:weakRedModel.welfareType]) {
                                ZCZWelfareModel * welfareModel = [weakSelf.welfareArr objectForKey:weakRedModel.welfareType];
                                redTypeName = welfareModel.itemName;
                            }
                            
                            weakstr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"恭喜%@获得福利包%@,奖励%@%@",redUserName,redTypeName,weakRedModel.welfare,moneyStr_normal]];
                            
                            if (![MyTool isNULL:redUserName]) {
                                [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(2, redUserName.length)];
                            }
                            
                            NSRange range2= [[weakstr string]rangeOfString:redTypeName];
                            [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:range2];
                            
                            NSRange range3= [[weakstr string]rangeOfString:weakRedModel.welfare];
                            [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:range3];
                        }else{
                            ZCZHomeListModel *homeListModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:weakSelf.conversation.conversationId]];
                            //受到惩罚提示
                            NSString *punishStr = nil;
                            
                            if ([homeListModel.type isEqualToString:homeType_CL]) {
                                punishStr = @"不幸中雷";
                            }else{
                                punishStr = @"手气最佳";
                            }
                            NSString * nick = weakmodel.message.ext[@"nick"];
                            weakstr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@%@",nick,punishStr]];
                            [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:NSMakeRange(0, nick.length)];
                            [weakstr addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:NSMakeRange(nick.length, punishStr.length)];
                        }
                        //通知主线程刷新
                        dispatch_async(dispatch_get_main_queue(), ^{
                            //回调或者说是通知主线程刷新，
                            if ([weakRedModel.msgType isEqualToString:HX_redMsg_rab]) {
                                [weakCell.cellIV setImage:[UIImage imageNamed:@"发红包页面"]];
                            }else if([redMsgModel.msgType isEqualToString:HX_redMsg_welfare]){
                                [weakCell.cellIV setImage:[UIImage imageNamed:@"img_BenefitsPackage"]];
                            }else if ([redMsgModel.msgType isEqualToString:HX_redMsg_punishment]) {
                                [weakCell.cellIV setImage:[UIImage imageNamed:@"发红包页面"]];
                            }
                            //回调或者说是通知主线程刷新，
                            weakCell.redLabel.attributedText = weakstr;
                        });
                        
                    });
                    [sendCell fuzhi:model];
                    return sendCell;
                }
            }
        }
        
        
        if (_dataSource && [_dataSource respondsToSelector:@selector(isNoPushOneToOneRabRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isNoPushOneToOneRabRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                NSLog(@"我要抢红包了");
                RebRedPackageTableViewCell *sendCell = (RebRedPackageTableViewCell *)[tableView dequeueReusableCellWithIdentifier:@"RebRedPackageTableViewCell"];
                if (sendCell == nil) {
                    sendCell = [[RebRedPackageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RebRedPackageTableViewCell"];
                }
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                [sendCell.bgView.layer setCornerRadius:5];
                [sendCell.bgView.layer setMasksToBounds:YES];
                NSString *username = [MyTool GetInfoWith:@"nickname"];
                if ([username isEqualToString:model.message.ext[@"names"]]){
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@领取了你的红包",model.message.ext[@"nickname"]]];
                    
                    NSRange range1= [[str string]rangeOfString:@"红包"];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:range1];
                    
                    sendCell.redLabel.attributedText=str;
                    
                }else{
                    
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"你领取了%@的红包",model.message.ext[@"nickname"]]];
                    
                    NSRange range1= [[str string]rangeOfString:@"红包"];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:range1];
                    sendCell.redLabel.attributedText=str;
                    
                }
                [sendCell fuzhi:model];
                
                return sendCell;
            }
        }
        
        //抢完了
        if (_dataSource && [_dataSource respondsToSelector:@selector(isNoGetRedPackageMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isNoGetRedPackageMessageFormessageViewController:self messageModel:model];
            if (flag) {
                RebRedPackageTableViewCell *sendCell = (RebRedPackageTableViewCell *)[tableView dequeueReusableCellWithIdentifier:@"RebRedPackageTableViewCell"];
                if (sendCell == nil) {
                    sendCell = [[RebRedPackageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RebRedPackageTableViewCell"];
                }
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                [sendCell.bgView.layer setCornerRadius:5];
                [sendCell.bgView.layer setMasksToBounds:YES];
                [sendCell fuzhi:model];
                
                [sendCell.cellIV setImage:[UIImage imageNamed:@"发红包页面"]];
                
                if ([msgType isEqualToString:HX_redMsg_rabend]){
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"红包被抢完"]];
                    
                    NSRange range1= [[str string]rangeOfString:@"红包"];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:range1];
                    NSRange range2= [[str string]rangeOfString:@"被抢完"];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:range2];
                    sendCell.redLabel.attributedText=str;
                    [sendCell fuzhi:model];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }else if([msgType isEqualToString:HX_redMsg_returngo]){
                    
                    
                    //                    describe = "\U7fa4\U4e3b\U514d\U6b7b\Uff0c\U7ea2\U5305\U9000\U56de";
                    //                    msgType = returngo;
                    //                    redpacketid = 1553;
                    //                    sendid = 43;
                    
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:model.message.ext[@"describe"]]];
                    NSRange range1= [[str string]rangeOfString:model.message.ext[@"describe"]];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:range1];
                    //                    NSRange range2= [[str string]rangeOfString:@"退回"];
                    //                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor orangeColor] range:range2];
                    sendCell.redLabel.attributedText=str;
                    [sendCell fuzhi:model];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                return sendCell;
            }
        }
        
        
        if ([redMsgModel.msgType isEqualToString:HX_redMsg_addroom]) {
            RebRedPackageTableViewCell *sendCell = (RebRedPackageTableViewCell *)[tableView dequeueReusableCellWithIdentifier:@"RebRedPackageTableViewCell"];
            if (sendCell == nil) {
                sendCell = [[RebRedPackageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RebRedPackageTableViewCell"];
            }
            sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
            [sendCell.bgView.layer setCornerRadius:5];
            [sendCell.bgView.layer setMasksToBounds:YES];
            [sendCell fuzhi:model];
            
            [sendCell.cellIV setHidden:YES];
            sendCell.redLabel.text=@"创建房间成功,赶快邀请好友一起抢红包吧";
            [sendCell fuzhi:model];
            sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
            
            return sendCell;
        }
        
        //某人加入房间
        if (_dataSource && [_dataSource respondsToSelector:@selector(isAddManMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isAddManMessageFormessageViewController:self messageModel:model];
            if (flag) {
                AddManCell *sendCell = (AddManCell *)[tableView dequeueReusableCellWithIdentifier:@"AddManCell"];
                if (sendCell == nil) {
                    sendCell = [[AddManCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"AddManCell"];
                }
                
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                [sendCell.bgView.layer setCornerRadius:5];
                [sendCell.bgView.layer setMasksToBounds:YES];
                [sendCell fuzhi:model];
                sendCell.label1.textColor = [UIColor orangeColor];
                
                //                id = 44;
                //                msgType = punishment;
                //                nick = "\U4f1a\U54586067";
                //                redpacketid = 479;
                //                sendid = 44;
                
                if ([msgType isEqualToString:HX_redMsg_deluser]) {
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@离开房间",model.message.ext[@"name"]]];
                    NSRange range1= [[str string]rangeOfString:@"离开房间"];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:range1];
                    sendCell.label1.attributedText=str;
                    
                }else if([msgType isEqualToString:HX_redMsg_adduser]){
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@加入房间",model.message.ext[@"name"]]];
                    NSRange range1= [[str string]rangeOfString:@"加入房间"];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:range1];
                    
                    sendCell.label1.attributedText=str;
                    
                }else if([msgType isEqualToString:HX_redMsg_rename]){
                    NSString *content = model.text;
                    sendCell.label1.textColor=[UIColor whiteColor];
                    sendCell.label1.text=content;
                }else if([msgType isEqualToString:HX_redMsg_shotuser]){//踢出房间
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@被房主踢出了房间",model.message.ext[@"name"]]];
                    NSRange range1= [[str string]rangeOfString:@"被房主踢出了房间"];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:range1];
                    
                    sendCell.label1.attributedText=str;
                }else{
                    ZCZHomeListModel *homeListModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:_conversation.conversationId]];
                    
                    //受到惩罚提示
                    NSString *punishStr = nil;
                    
                    if ([homeListModel.type isEqualToString:homeType_CL]) {
                        punishStr = @"不幸中雷";
                    }else{
//                        if ([homeListModel.punishType isEqualToString:@"-1"]) {
//                            punishStr = @"手气最差";
//                        }else{
//
//                        }
                        punishStr = @"手气最佳";
                    }
                    
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@%@",model.message.ext[@"nick"],punishStr]];
                    NSRange range1= [[str string]rangeOfString:punishStr];
                    
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:range1];
                    sendCell.label1.attributedText=str;
                }
                
                [sendCell fuzhi:model];
                return sendCell;
            }
        }
#pragma mark - 系统通知的消息
        //红包过期
        if (_dataSource && [_dataSource respondsToSelector:@selector(isOverdueMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isOverdueMessageFormessageViewController:self messageModel:model];
            if (flag) {
                OverdueTableViewCell *sendCell = (OverdueTableViewCell *)[tableView dequeueReusableCellWithIdentifier:@"overdue"];
                if (sendCell == nil) {
                    sendCell = [[OverdueTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"overdue"];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                
                ZCZHXExtModel *extModel = [ZCZHXExtModel mj_objectWithKeyValues:model.message.ext];
                sendCell.money.text = [NSString stringWithFormat:@"%.2f%@",[extModel.money floatValue],moneyStr_normal];
                sendCell.cellDetailMsgLb.text = extModel.describe;
                return sendCell;
            }
        }
        //转账1
        if (_dataSource && [_dataSource respondsToSelector:@selector(isTranforMoneyViewController:messageModel:)]) {
            BOOL flag = [_dataSource isTranforMoneyViewController:self messageModel:model];
            if (flag) {
                TranforMoneyCell *sendCell = (TranforMoneyCell *)[tableView dequeueReusableCellWithIdentifier:@"TranforMoneyCell"];
                if (sendCell == nil) {
                    sendCell = [[TranforMoneyCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"TranforMoneyCell"];
                    sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                }
                
                //                avatarurl = "/uploadFile/avatar/[2017-12-20-09-51-56]_0.9244483443914274.png";
                //                money = 55;
                //                msgType = turn;
                //                nickname = "\U4f1a\U54586068";
                
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                sendCell.label1.text=@"已收到对方转账";
                sendCell.delegate = self;
                sendCell.label2.text = [NSString stringWithFormat:@"%@%@",model.message.ext[@"money"],moneyStr_normal];

                [sendCell.iconImage sd_setImageWithURL:[NSURL URLWithString:model.message.ext[@"avatarurl"]] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                
                sendCell.nameLabel.text = model.message.ext[@"nickname"];
                
                [sendCell fuzhi:model];
                
                return sendCell;
            }
        }
        //转账2
        if (_dataSource && [_dataSource respondsToSelector:@selector(isTranforMoney1ViewController:messageModel:)]) {
            BOOL flag = [_dataSource isTranforMoney1ViewController:self messageModel:model];
            if (flag) {
                TranforMoneyCell2 *sendCell = (TranforMoneyCell2 *)[tableView dequeueReusableCellWithIdentifier:@"TranforMoneyCell2"];
                if (sendCell == nil) {
                    sendCell = [[TranforMoneyCell2 alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"TranforMoneyCell2"];
                }
                sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
                
                [sendCell.iconImage sd_setImageWithURL:[NSURL URLWithString:self.userModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                
                sendCell.nameLabel.text = self.userModel.nickName;
                sendCell.label1.text=[NSString stringWithFormat:@"%@",model.message.ext[@"MsgContent"]];
                sendCell.delegate = self;
                sendCell.label2.text = [NSString stringWithFormat:@"%@%@",model.message.ext[@"money"],moneyStr_normal];
                [sendCell fuzhi:model];
                
                return sendCell;
            }
        }
        
        if ([model.message.ext[@"msgType"] isEqualToString:HX_redMsg_recharge]||[model.message.ext[@"msgType"] isEqualToString:HX_redMsg_promotion]) {//充值样式
            
            static NSString *CellIdentifier = @"ZCZSystemNoticeCell";
            ZCZSystemNoticeCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
            if (cell == nil) {
                cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
            }
            
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            NSDictionary *rechargeDic = model.message.ext;
            
            //            id = 119;
            //            money = 100;
            //            msgType = recharge;
            //            nick = "\U6211djdhdj";
            //            time = "2018-01-11 17:31:40";
            
            if ([model.message.ext[@"msgType"] isEqualToString:HX_redMsg_promotion]) {
                cell.cellTitleLb.text = @"晋升代理通知";
                cell.cellPromptLb.text = @"扣除金额";
            }else{
                cell.cellTitleLb.text = @"充值通知";
                cell.cellPromptLb.text = @"充值金额";
            }
            cell.cellContentLb.text = [NSString stringWithFormat:@"%@%@",[rechargeDic objectForKey:@"money"],moneyStr_normal];
            cell.cellTimeLb.text = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"time"]];
            //            [cell fuzhi:model];
            return cell;
        }
        
        
        if ([redMsgModel.msgType isEqualToString:HX_redMsg_withdrawal]) {//提现样式
            
            static NSString *CellIdentifier = @"ZCZWithdrawalsNoticeCell";
            ZCZWithdrawalsNoticeCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
            if (cell == nil) {
                cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
            }
            
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            NSDictionary *rechargeDic = model.message.ext;
            
            //            description = uthuyudtf;
            //            money = "1255.00";
            //            msgType = withdrawal;
            //            proceMoney = "12.55";
            //            status = 2;
            //            tips = "\U8bf7\U6838\U5b9e\U7ed1\U5b9a\U7684\U652f\U4ed8\U5b9d\U8d26\U6237\U540d\U79f0\U662f\U5426\U6b63\U786e\Uff0c\U5982\U6709\U7591\U95ee\U8bf7\U8054\U7cfb\U5ba2\U670d\U3002";
            //            updateTime = "2018-01-26 15:23:54";
            
            //            /** 充值/审核成功 */
            //            public static final int Succeed = 1;
            //            /** 审核失败 */
            //            public static final int Fail = 2;
            //            /** 等待审核 */
            //            public static final int Audit = 3;
            
            cell.cellMoneyLb.text = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"money"]];
            
            NSString *aduitStatus = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"status"]];
            if ([aduitStatus isEqualToString:@"2"]) {
                cell.cellTitleLb_one.text = @"审核状态:";
                cell.cellContentLb_one.text = @"未通过审核";
                
                cell.cellTitleLb_two.text = @"审核时间:";
                cell.cellContentLb_two.text = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"updateTime"]];
                
                cell.cellTitleLb_three.text = @"拒绝原因";
                cell.cellContentLb_three.text = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"description"]];
                
                cell.cellTitleLb_four.text = @"温馨提示:";
                cell.cellContentLb_four.text = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"tips"]];
                
            }else if ([aduitStatus isEqualToString:@"1"]) {
                cell.cellTitleLb_one.text = @"手续费:";
                cell.cellContentLb_one.text = [NSString stringWithFormat:@"%@%@",[rechargeDic objectForKey:@"proceMoney"],moneyStr_normal];
                
                cell.cellTitleLb_two.text = @"审核状态:";
                cell.cellContentLb_two.text = @"通过审核";
                
                cell.cellTitleLb_three.text = @"审核时间";
                cell.cellContentLb_three.text = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"updateTime"]];
                
                cell.cellTitleLb_four.text = @"温馨提示:";
                cell.cellContentLb_four.text = [NSString stringWithFormat:@"%@",[rechargeDic objectForKey:@"tips"]];
            }else if ([aduitStatus isEqualToString:@"3"]) {
                
            }
            return cell;
        }
        
        if ([msgType isEqualToString:HX_redMsg_registerMoney]) {
            ZCZRegisterSendMoneyCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ZCZRegisterSendMoneyCell" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[ZCZRegisterSendMoneyCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ZCZRegisterSendMoneyCell"];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
        
#pragma mark - 环信消息
        NSString *CellIdentifier = [EaseMessageCell cellIdentifierWithModel:model];
        EaseBaseMessageCell *sendCell = (EaseBaseMessageCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (sendCell == nil) {
            sendCell = [[EaseBaseMessageCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier model:model];
            sendCell.selectionStyle = UITableViewCellSelectionStyleNone;
            sendCell.delegate = self;
        }
        
        sendCell.model = model;
        
        ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[model.nickname stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
        
        if(model.isSender){
            if ([peopleModel.proxy isEqualToString:@"11"]) {
                //头像
                [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"icon"]];
            }else{
                //头像
                [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            }
            sendCell.nameLabel.text = peopleModel.nickname ;
        }else{
            if ([peopleModel.proxy isEqualToString:@"11"]) {
                //头像
                [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"icon"]];
            }else{
                //头像
                [sendCell.avatarView sd_setImageWithURL:[NSURL URLWithString:peopleModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            }
            sendCell.nameLabel.text = peopleModel.nickname ;
        }
        
        if ([model.nickname isEqualToString: @"001"]) {
            sendCell.nameLabel.text = @"客服1";
            sendCell.avatarView.image = [UIImage imageNamed:@"icon"];
            sendCell.avatarView.layer.cornerRadius = 10;
            sendCell.avatarView.layer.masksToBounds = YES;
        }
        if ([model.nickname isEqualToString: @"002"]) {
            sendCell.nameLabel.text = @"客服2";
            sendCell.avatarView.image = [UIImage imageNamed:@"icon"];
            sendCell.avatarView.layer.cornerRadius = 10;
            sendCell.avatarView.layer.masksToBounds = YES;
        }
        
        return sendCell;
    }
}

#pragma mark - Table view delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    id object = [self.dataArray objectAtIndex:indexPath.row];
    if ([object isKindOfClass:[NSString class]]) {
        return self.timeCellHeight;
        
        //        NSLog(@"=======heightForRowAtIndexPath:%@",object);
        //        id object1 = [self.dataArray objectAtIndex:indexPath.row+1];
        //        id<IMessageModel> model = object1;
        //        ZCZHomeHXModel *redMsgModel = [ZCZHomeHXModel mj_objectWithKeyValues:model.message.ext];
        //
        //        if ([redMsgModel.msgType isEqualToString: HX_redMsg_welfare]) {
        //            return 40;
        //        }
        //        if ([redMsgModel.msgType isEqualToString: HX_redMsg_punishment]) {
        //            return 40;
        //        }
        //        if ([redMsgModel.msgType isEqualToString: HX_redMsg_rab]) {
        //            if (![self.userModel.nickname isEqualToString:redMsgModel.nickname]&&![self.userModel.nickname isEqualToString:redMsgModel.sendnickname]) {
        //                return 0;
        //            }else{
        //               return self.timeCellHeight;
        //            }
        //        }else{
        //            return self.timeCellHeight;
        //        }
        //        return self.timeCellHeight;
    }
    else{
        id<IMessageModel> model = object;
        
        if (_dataSource && [_dataSource respondsToSelector:@selector(isEmotionMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isEmotionMessageFormessageViewController:self messageModel:model];
            if (flag) {
                return [EaseCustomMessageCell cellHeightWithModel:model];
            }
        }
        NSString * msgType = [model.message.ext objectForKey:@"msgType"];
        //发红包
        if ([msgType isEqualToString:HX_redMsg] || [msgType isEqualToString:@"basiccrowdcbag"] || [msgType isEqualToString:@"perredbag"]) {
            return [FaRedPackageCell cw_heightForWidth:tableView.frame.size.width];
        }
        //转账
        if ([msgType isEqualToString:HX_redMsg_turn]) {
            return 125;
        }
        //充值、晋升代理
        if ([msgType isEqualToString:HX_redMsg_recharge] || [msgType isEqualToString:HX_redMsg_promotion]) {
            return 160;
        }
        if ([msgType isEqualToString:HX_redMsg_registerMoney]) {
            return 70;
        }
        //红包消息--提现审核通知
        if ([msgType isEqualToString:HX_redMsg_withdrawal]) {
            return 360;
        }
        //红包消息--被退回
        if ([msgType isEqualToString:HX_redMsg_returngo]) {
            return 220;
        }
        //惩罚、加入房间、退出房间、踢人、福利包、已抢完
        if ([msgType isEqualToString:HX_redMsg_punishment] || [msgType isEqualToString:HX_redMsg_adduser] || [msgType isEqualToString:HX_redMsg_deluser] || [msgType isEqualToString:HX_redMsg_shotuser] || [msgType isEqualToString: HX_redMsg_welfare] || [msgType isEqualToString: HX_redMsg_rabend] || [msgType isEqualToString:HX_redMsg_rename] || [msgType isEqualToString: HX_redMsg_rab]) {
            return 40;
        }
        if ([msgType isEqualToString: @"perrab"]) {
            return 40;
        }
        if ([msgType isEqualToString: HX_redMsg_admin] ) {
            return 0;
        }
        
        if (_delegate && [_delegate respondsToSelector:@selector(messageViewController:heightForMessageModel:withCellWidth:)]) {
            CGFloat height = [_delegate messageViewController:self heightForMessageModel:model withCellWidth:tableView.frame.size.width];
            if (height) {
                return height;
            }
        }
        
        if (_dataSource && [_dataSource respondsToSelector:@selector(isEmotionMessageFormessageViewController:messageModel:)]) {
            BOOL flag = [_dataSource isEmotionMessageFormessageViewController:self messageModel:model];
            if (flag) {
                return [EaseCustomMessageCell cellHeightWithModel:model];
            }
        }
        
        return [EaseBaseMessageCell cellHeightWithModel:model];
    }
}

#pragma mark - UIImagePickerControllerDelegate

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    NSString *mediaType = info[UIImagePickerControllerMediaType];
    if ([mediaType isEqualToString:(NSString *)kUTTypeMovie]) {
        
        NSURL *videoURL = info[UIImagePickerControllerMediaURL];
        // video url:
        // file:///private/var/mobile/Applications/B3CDD0B2-2F19-432B-9CFA-158700F4DE8F/tmp/capture-T0x16e39100.tmp.9R8weF/capturedvideo.mp4
        // we will convert it to mp4 format
        NSURL *mp4 = [self _convert2Mp4:videoURL];
        NSFileManager *fileman = [NSFileManager defaultManager];
        if ([fileman fileExistsAtPath:videoURL.path]) {
            NSError *error = nil;
            [fileman removeItemAtURL:videoURL error:&error];
            if (error) {
                NSLog(@"failed to remove file, error:%@.", error);
            }
        }
        NSLog(@"我调用了");
        [self sendVideoMessageWithURL:mp4];
        
    }else{
        
        NSURL *url = info[UIImagePickerControllerReferenceURL];
        if (url == nil) {
            NSString *username = [MyTool GetInfoWith:@"username"];
            NSString *nickname = [MyTool GetInfoWith:@"nickname"];
            NSString *roomtype = [MyTool GetInfoWith:@"roomType"];
            NSString *roomHead  = [MyTool GetInfoWith:@"roomHead"];
            NSString *phone  = [MyTool GetInfoWith:@"phone"];
            NSString *head = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@head",username]];
            NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"username",nickname,@"nickname",head,@"head",roomtype,@"type",roomHead,@"roomHead",phone,@"phone",nil];

            UIImage *orgImage = info[UIImagePickerControllerOriginalImage];
            [self sendImageMessage:orgImage WithExt:params];
        } else {
            if ([[UIDevice currentDevice].systemVersion doubleValue] >= 9.0f) {
                PHFetchResult *result = [PHAsset fetchAssetsWithALAssetURLs:@[url] options:nil];
                [result enumerateObjectsUsingBlock:^(PHAsset *asset , NSUInteger idx, BOOL *stop){
                    if (asset) {
                        [[PHImageManager defaultManager] requestImageDataForAsset:asset options:nil resultHandler:^(NSData *data, NSString *uti, UIImageOrientation orientation, NSDictionary *dic){
                            if (data.length > 10 * 1000 * 1000) {
                                [self showHint:NSEaseLocalizedString(@"message.smallerImage", @"The image size is too large, please choose another one")];
                                return;
                            }
                            if (data != nil) {
                                NSString *username = [MyTool GetInfoWith:@"username"];
                                NSString *nickname = [MyTool GetInfoWith:@"nickname"];
                                NSString *roomtype = [MyTool GetInfoWith:@"roomType"];
                                NSString *phone  = [MyTool GetInfoWith:@"phone"];
                                NSString *roomHead  = [MyTool GetInfoWith:@"roomHead"];
                                NSString *head = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@head",username]];
                                NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"username",nickname,@"nickname",head,@"head",roomtype,@"type",roomHead,@"roomHead",phone,@"phone",nil];


                                [self sendImageMessageWithData:data WithExt:params];
                            } else {
                                [self showHint:NSEaseLocalizedString(@"message.smallerImage", @"The image size is too large, please choose another one")];
                            }
                        }];
                    }
                }];
            } else {
                ALAssetsLibrary *alasset = [[ALAssetsLibrary alloc] init];
                [alasset assetForURL:url resultBlock:^(ALAsset *asset) {
                    if (asset) {
                        ALAssetRepresentation* assetRepresentation = [asset defaultRepresentation];
                        Byte* buffer = (Byte*)malloc((size_t)[assetRepresentation size]);
                        NSUInteger bufferSize = [assetRepresentation getBytes:buffer fromOffset:0.0 length:(NSUInteger)[assetRepresentation size] error:nil];
                        NSData* fileData = [NSData dataWithBytesNoCopy:buffer length:bufferSize freeWhenDone:YES];
                        if (fileData.length > 10 * 1000 * 1000) {
                            [self showHint:NSEaseLocalizedString(@"message.smallerImage", @"The image size is too large, please choose another one")];
                            return;
                        }
                        NSString *username = [MyTool GetInfoWith:@"username"];
                        NSString *nickname = [MyTool GetInfoWith:@"nickname"];
                        NSString *roomtype = [MyTool GetInfoWith:@"roomType"];
                        NSString *roomHead  = [MyTool GetInfoWith:@"roomHead"];
                        NSString *phone  = [MyTool GetInfoWith:@"phone"];
                        NSString *head = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@head",username]];
                        NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"username",nickname,@"nickname",head,@"head",roomtype,@"type",roomHead,@"roomHead",phone,@"phone",nil];

                        [self sendImageMessageWithData:fileData WithExt:params];
                    }
                } failureBlock:NULL];
            }
        }
    }
    
    [picker dismissViewControllerAnimated:YES completion:nil];
    
    self.isViewDidAppear = YES;
    [[EaseSDKHelper shareHelper] setIsShowingimagePicker:NO];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self.imagePicker dismissViewControllerAnimated:YES completion:nil];
    
    self.isViewDidAppear = YES;
    [[EaseSDKHelper shareHelper] setIsShowingimagePicker:NO];
}

#pragma mark - EaseMessageCellDelegate

- (void)messageCellSelected:(id<IMessageModel>)model
{
    if (_delegate && [_delegate respondsToSelector:@selector(messageViewController:didSelectMessageModel:)]) {
        BOOL flag = [_delegate messageViewController:self didSelectMessageModel:model];
        if (flag) {
            [self _sendHasReadResponseForMessages:@[model.message] isRead:YES];
            return;
        }
    }
    
    switch (model.bodyType) {
        case EMMessageBodyTypeImage:
        {
            _scrollToBottomWhenAppear = NO;
            [self _imageMessageCellSelected:model];
        }
            break;
        case EMMessageBodyTypeLocation:
        {
             [self _locationMessageCellSelected:model];
        }
            break;
        case EMMessageBodyTypeVoice:
        {
            [self _audioMessageCellSelected:model];
        }
            break;
        case EMMessageBodyTypeVideo:
        {
            [self _videoMessageCellSelected:model];

        }
            break;
        case EMMessageBodyTypeFile:
        {
            _scrollToBottomWhenAppear = NO;
            [self showHint:@"Custom implementation!"];
        }
            break;
        default:
            break;
    }
}


- (void)statusButtonSelcted:(id<IMessageModel>)model withMessageCell:(EaseMessageCell*)messageCell
{
    if ((model.messageStatus != EMMessageStatusFailed) && (model.messageStatus != EMMessageStatusPending))
    {
        return;
    }
    
    __weak typeof(self) weakself = self;
    [[[EMClient sharedClient] chatManager] resendMessage:model.message progress:nil completion:^(EMMessage *message, EMError *error) {
        if (!error) {
            [weakself _refreshAfterSentMessage:message];
        }
        else {
            [weakself.tableView reloadData];
        }
    }];
    
    [self.tableView reloadData];
}

- (void)avatarViewSelcted:(id<IMessageModel>)model
{
    if (_delegate && [_delegate respondsToSelector:@selector(messageViewController:didSelectAvatarMessageModel:)]) {
        [_delegate messageViewController:self didSelectAvatarMessageModel:model];
        
        return;
    }
    
    _scrollToBottomWhenAppear = NO;
}

#pragma mark - EMChatToolbarDelegate

- (void)chatToolbarDidChangeFrameToHeight:(CGFloat)toHeight{
    [UIView animateWithDuration:0.3 animations:^{
        CGRect rect = self.tableView.frame;
        if (self.conversation.type == EMConversationTypeChatRoom) {
            rect.origin.y = topViewHeight;
        } else {
            rect.origin.y = 0;
        }
        rect.size.height = MAX(CGRectGetMinY(self.chatToolbar.frame) - rect.origin.y, 0);
        self.tableView.frame = rect;
    }];
    [self _scrollViewToBottom:NO];
}

- (void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    if (self.chatToolbar && self.chatToolbar.superview == self.view) {
        CGFloat toolbarHeight = [EaseChatToolbar defaultHeight];
        if (self.chatToolbar.frame.size.height <= toolbarHeight + 0.5f) {
            CGFloat bottomInset = 0.0f;
            if (@available(iOS 11.0, *)) {
                bottomInset = self.view.safeAreaInsets.bottom;
            }
            CGRect frame = self.chatToolbar.frame;
            frame.origin.y = self.view.bounds.size.height - toolbarHeight - bottomInset;
            frame.size.height = toolbarHeight;
            self.chatToolbar.frame = frame;
        }
    }
}

- (void)inputTextViewWillBeginEditing:(EaseTextView *)inputTextView
{
    
    
    if (_menuController == nil) {
        _menuController = [UIMenuController sharedMenuController];
    }
    [_menuController setMenuItems:nil];
}

- (void)didSendText:(NSString *)text
{
    __block NSString * blockText = text;
    [_systemWordArr enumerateObjectsUsingBlock:^(ZCZSystemWordModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        ZCZSystemWordModel *model = [ZCZSystemWordModel mj_objectWithKeyValues:obj];
        
        if ([blockText containsString:model.banWord]) {
            blockText = [blockText  stringByReplacingOccurrencesOfString:model.banWord withString:model.replaceWord];
        }
    }];
    text = blockText;
    
    if (text && text.length > 0) {
        NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:self.userModel.avatarUrl,@"avatarurl",self.userModel.nickName,@"nickname",self.userModel.phone,@"phone",nil];
        [self sendTextMessage:text withExt:params];
        [self.atTargets removeAllObjects];
    }
}
- (BOOL)didInputAtInLocation:(NSUInteger)location
{
    
    if ([self.delegate respondsToSelector:@selector(messageViewController:selectAtTarget:)] && self.conversation.type == EMConversationTypeChatRoom) {
        location += 1;
        __weak typeof(self) weakSelf = self;
        [self.delegate messageViewController:self selectAtTarget:^(EaseAtTarget *target) {
            __strong EaseMessageViewController *strongSelf = weakSelf;
            if (strongSelf && target) {
                if ([target.userId length] || [target.nickname length]) {
                    [strongSelf.atTargets addObject:target];
                    NSString *insertStr = [NSString stringWithFormat:@"%@ ", target.nickname ? target.nickname : target.userId];
                    EaseChatToolbar *toolbar = (EaseChatToolbar*)strongSelf.chatToolbar;
                    NSMutableString *originStr = [toolbar.inputTextView.text mutableCopy];
                    NSUInteger insertLocation = location > originStr.length ? originStr.length : location;
                    [originStr insertString:insertStr atIndex:insertLocation];
                    toolbar.inputTextView.text = originStr;
                    toolbar.inputTextView.selectedRange = NSMakeRange(insertLocation + insertStr.length, 0);
                    [toolbar.inputTextView becomeFirstResponder];
                }
            }
            else if (strongSelf) {
                EaseChatToolbar *toolbar = (EaseChatToolbar*)strongSelf.chatToolbar;
                [toolbar.inputTextView becomeFirstResponder];
            }
        }];
        EaseChatToolbar *toolbar = (EaseChatToolbar*)self.chatToolbar;
        toolbar.inputTextView.text = [NSString stringWithFormat:@"%@@", toolbar.inputTextView.text];
        [toolbar.inputTextView resignFirstResponder];
        return YES;
    }
    else {
        return NO;
    }
}

- (BOOL)didDeleteCharacterFromLocation:(NSUInteger)location
{
    EaseChatToolbar *toolbar = (EaseChatToolbar*)self.chatToolbar;
    if ([toolbar.inputTextView.text length] == location + 1) {
        //delete last character
        NSString *inputText = toolbar.inputTextView.text;
        NSRange range = [inputText rangeOfString:@"@" options:NSBackwardsSearch];
        if (range.location != NSNotFound) {
            if (location - range.location > 1) {
                NSString *sub = [inputText substringWithRange:NSMakeRange(range.location + 1, location - range.location - 1)];
                for (EaseAtTarget *target in self.atTargets) {
                    if ([sub isEqualToString:target.userId] || [sub isEqualToString:target.nickname]) {
                        inputText = range.location > 0 ? [inputText substringToIndex:range.location] : @"";
                        toolbar.inputTextView.text = inputText;
                        toolbar.inputTextView.selectedRange = NSMakeRange(inputText.length, 0);
                        [self.atTargets removeObject:target];
                        return YES;
                    }
                }
            }
        }
    }
    return NO;
}

- (void)didSendText:(NSString *)text withExt:(NSDictionary*)ext
{
    if ([ext objectForKey:EASEUI_EMOTION_DEFAULT_EXT]) {
        EaseEmotion *emotion = [ext objectForKey:EASEUI_EMOTION_DEFAULT_EXT];
        if (self.dataSource && [self.dataSource respondsToSelector:@selector(emotionExtFormessageViewController:easeEmotion:)]) {
            NSDictionary *ext = [self.dataSource emotionExtFormessageViewController:self easeEmotion:emotion];
            [self sendTextMessage:emotion.emotionTitle withExt:ext];
        } else {
            [self sendTextMessage:emotion.emotionTitle withExt:@{MESSAGE_ATTR_EXPRESSION_ID:emotion.emotionId,MESSAGE_ATTR_IS_BIG_EXPRESSION:@(YES)}];
        }
        return;
    }
    if (text && text.length > 0) {
        [self sendTextMessage:text withExt:ext];
    }
}

- (void)didStartRecordingVoiceAction:(UIView *)recordView
{
    if ([self.delegate respondsToSelector:@selector(messageViewController:didSelectRecordView:withEvenType:)]) {
        [self.delegate messageViewController:self didSelectRecordView:recordView withEvenType:EaseRecordViewTypeTouchDown];
    } else {
        if ([self.recordView isKindOfClass:[EaseRecordView class]]) {
            [(EaseRecordView *)self.recordView recordButtonTouchDown];
        }
    }
    
    if ([self _canRecord]) {
        EaseRecordView *tmpView = (EaseRecordView *)recordView;
        tmpView.center = self.view.center;
        [self.view addSubview:tmpView];
        [self.view bringSubviewToFront:recordView];
        int x = arc4random() % 100000;
        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
        NSString *fileName = [NSString stringWithFormat:@"%d%d",(int)time,x];
        
        [[EMCDDeviceManager sharedInstance] asyncStartRecordingWithFileName:fileName completion:^(NSError *error)
         {
             if (error) {
                 NSLog(@"%@",NSEaseLocalizedString(@"message.startRecordFail", @"failure to start recording"));
             }
         }];
    }
}

- (void)didCancelRecordingVoiceAction:(UIView *)recordView
{
    [[EMCDDeviceManager sharedInstance] cancelCurrentRecording];
    if ([self.delegate respondsToSelector:@selector(messageViewController:didSelectRecordView:withEvenType:)]) {
        [self.delegate messageViewController:self didSelectRecordView:recordView withEvenType:EaseRecordViewTypeTouchUpOutside];
    } else {
        if ([self.recordView isKindOfClass:[EaseRecordView class]]) {
            [(EaseRecordView *)self.recordView recordButtonTouchUpOutside];
        }
        [self.recordView removeFromSuperview];
    }
}

- (void)didFinishRecoingVoiceAction:(UIView *)recordView
{
    if ([self.delegate respondsToSelector:@selector(messageViewController:didSelectRecordView:withEvenType:)]) {
        [self.delegate messageViewController:self didSelectRecordView:recordView withEvenType:EaseRecordViewTypeTouchUpInside];
    } else {
        if ([self.recordView isKindOfClass:[EaseRecordView class]]) {
            [(EaseRecordView *)self.recordView recordButtonTouchUpInside];
        }
        [self.recordView removeFromSuperview];
    }
    __weak typeof(self) weakSelf = self;
    [[EMCDDeviceManager sharedInstance] asyncStopRecordingWithCompletion:^(NSString *recordPath, NSInteger aDuration, NSError *error) {
        if (!error) {
            NSString *username = [MyTool GetInfoWith:@"username"];
            NSString *nickname = [MyTool GetInfoWith:@"nickname"];
            NSString *roomtype = [MyTool GetInfoWith:@"roomType"];
            NSString *roomHead  = [MyTool GetInfoWith:@"roomHead"];
            NSString *phone  = [MyTool GetInfoWith:@"phone"];
            NSString *head = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@head",username]];
            NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"username",nickname,@"nickname",head,@"head",roomtype,@"type",roomHead,@"roomHead",phone,@"phone",nil];

            [weakSelf sendVoiceMessageWithLocalPath:recordPath duration:aDuration  ext:params];
        }
        else {
            [self showHint:error.domain];
//            [weakSelf showHudInView:self.view hint:error.domain];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [weakSelf hideHud];
            });
        }
    }];
}

- (void)didDragInsideAction:(UIView *)recordView
{
    if ([self.delegate respondsToSelector:@selector(messageViewController:didSelectRecordView:withEvenType:)]) {
        [self.delegate messageViewController:self didSelectRecordView:recordView withEvenType:EaseRecordViewTypeDragInside];
    } else {
        if ([self.recordView isKindOfClass:[EaseRecordView class]]) {
            [(EaseRecordView *)self.recordView recordButtonDragInside];
        }
    }
}

- (void)didDragOutsideAction:(UIView *)recordView
{
    if ([self.delegate respondsToSelector:@selector(messageViewController:didSelectRecordView:withEvenType:)]) {
        [self.delegate messageViewController:self didSelectRecordView:recordView withEvenType:EaseRecordViewTypeDragOutside];
    } else {
        if ([self.recordView isKindOfClass:[EaseRecordView class]]) {
            [(EaseRecordView *)self.recordView recordButtonDragOutside];
        }
    }
}

#pragma mark - EaseChatBarMoreViewDelegate

- (void)moreView:(EaseChatBarMoreView *)moreView didItemInMoreViewAtIndex:(NSInteger)index
{
    if ([self.delegate respondsToSelector:@selector(messageViewController:didSelectMoreView:AtIndex:)]) {
        [self.delegate messageViewController:self didSelectMoreView:moreView AtIndex:index];
        return;
    }
}

- (void)moreViewPhotoAction:(EaseChatBarMoreView *)moreView
{
    // Hide the keyboard
    [self.chatToolbar endEditing:YES];
    
    if (self.conversation.type == EMConversationTypeChatRoom) {
        [self showHint:@"已禁言"];
    }
    else
    {
        self.imagePicker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        self.imagePicker.mediaTypes = @[(NSString *)kUTTypeImage];
        [self presentViewController:self.imagePicker animated:YES completion:NULL];
        
        self.isViewDidAppear = NO;
        [[EaseSDKHelper shareHelper] setIsShowingimagePicker:YES];

    }
    
    
    // Pop image picker
}

-   (void)moreViewZDAction:(EaseChatBarMoreView *)moreView
{
    [self.chatToolbar endEditing:YES];
    
    [self.navigationController pushViewController:[DHZJJLVC new] animated:YES];
}

- (void)moreViewTakePicAction:(EaseChatBarMoreView *)moreView
{
    // Hide the keyboard
    [self.chatToolbar endEditing:YES];
    
    if (self.conversation.type == EMConversationTypeChatRoom) {
        [self showHint:@"已禁言"];
    }
    else
    {
#if TARGET_IPHONE_SIMULATOR
        [self showHint:NSEaseLocalizedString(@"message.simulatorNotSupportCamera", @"simulator does not support taking picture")];
#elif TARGET_OS_IPHONE
        self.imagePicker.sourceType = UIImagePickerControllerSourceTypeCamera;
        self.imagePicker.mediaTypes = @[(NSString *)kUTTypeImage,(NSString *)kUTTypeMovie];
        [self presentViewController:self.imagePicker animated:YES completion:NULL];
        
        self.isViewDidAppear = NO;
        [[EaseSDKHelper shareHelper] setIsShowingimagePicker:YES];
#endif
    }
}

- (void)moreViewLocationAction:(EaseChatBarMoreView *)moreView
{
    // Hide the keyboard
    [self.chatToolbar endEditing:YES];
    self.hidesBottomBarWhenPushed = YES;
    EaseLocationViewController *locationController = [[EaseLocationViewController alloc] init];
    locationController.delegate = self;
    [self.navigationController pushViewController:locationController animated:YES];
    
}

- (void)moreViewAudioCallAction:(EaseChatBarMoreView *)moreView
{
    // Hide the keyboard
    [self.chatToolbar endEditing:YES];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:KNOTIFICATION_CALL object:@{@"chatter":self.conversation.conversationId, @"type":[NSNumber numberWithInt:0]}];
}

- (void)moreViewVideoCallAction:(EaseChatBarMoreView *)moreView
{
    // Hide the keyboard
    [self.chatToolbar endEditing:YES];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:KNOTIFICATION_CALL object:@{@"chatter":self.conversation.conversationId, @"type":[NSNumber numberWithInt:1]}];
}

#pragma mark - EMLocationViewDelegate

-(void)sendLocationLatitude:(double)latitude
                  longitude:(double)longitude
                 andAddress:(NSString *)address
{
    NSString *username = [MyTool GetInfoWith:@"username"];
    NSString *nickname = [MyTool GetInfoWith:@"nickname"];
    NSString *roomtype = [MyTool GetInfoWith:@"roomType"];
    NSString *roomHead  = [MyTool GetInfoWith:@"roomHead"];
    NSString *phone  = [MyTool GetInfoWith:@"phone"];
    NSString *head = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@head",username]];
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"username",nickname,@"nickname",head,@"head",roomtype,@"type",roomHead,@"roomHead",phone,@"phone",nil];


    [self sendLocationMessageLatitude:latitude longitude:longitude andAddress:address WithExt:params];
}

#pragma mark - Hyphenate

#pragma mark - EMChatManagerDelegate

- (void)messagesDidReceive:(NSArray *)aMessages
{
    [self didReceiveMessages:aMessages];
}

- (void)didReceiveMessages:(NSArray *)aMessages
{
    int i = 1;
    for (EMMessage *message in aMessages) {
        NSLog(@"==------==didReceiveMessages%d,mes:%@",i,message.ext);
        //红包退回
//        describe = "\U7fa4\U4e3b\U4e00\U4eba\U53d7\U7f5a\Uff0c\U7ea2\U5305\U9000\U56de";
//        msgType = returngo;
//        redpacketid = 470;
//        sendid = 44;
        
        //被惩罚
//        id = 44;
//        msgType = punishment;
//        nick = "\U4f1a\U54586067";
//        redpacketid = 473;
//        sendid = 44;
        
         //红包领完
//        msgType = rabend;
//        redpacketid = 472;
//        sendid = 44;
        
        
        
        
        NSDictionary *dic = [NSDictionary dictionaryWithDictionary:message.ext];
        //        avatarurl = "/uploadFile/avatar/[2017-12-05-09-57-32]_0.8802187206865741.png";
        //        nickname = "\U4f1a\U54586067";
        NSLog(@"-------dic = %@",dic);

        
        NSString *nickname = [NSString stringWithFormat:@"%@",[dic objectForKey:@"nickname"]];
        if (![MyTool isNULL:nickname]) {
            NSString *avatarurl = [NSString stringWithFormat:@"%@",[dic objectForKey:@"avatarurl"]];
            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:message.conversationId]];
            peopleModel.avatarUrl = avatarurl;
            peopleModel.nickname = nickname;
            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
        }

        NSString *msgType = [NSString stringWithFormat:@"%@",[dic objectForKey:@"msgType"]];
        
        //这两类信息不提示
        if ([msgType isEqualToString:HX_redMsg_admin] ) {
            continue;
        }
        //加入房间消息
        if ([msgType isEqualToString:HX_redMsg_adduser]) {
            //
        }
        if ([msgType isEqualToString:HX_redMsg_deluser] || [msgType isEqualToString:HX_redMsg_shotuser]) {
            //
        }
        
        i+=1;
        if ([self.conversation.conversationId isEqualToString:message.conversationId]) {
            [self addMessageToDataSource:message progress:nil];
            
            [self _sendHasReadResponseForMessages:@[message]
                                           isRead:NO];
            
            if ([self _shouldMarkMessageAsRead])
            {
                [self.conversation markMessageAsReadWithId:message.messageId error:nil];
            }
        }
    }
}

- (void)didReceiveCmdMessages:(NSArray *)aCmdMessages
{
    
    for (EMMessage *message in aCmdMessages) {
        if ([self.conversation.conversationId isEqualToString:message.conversationId]) {
//            [self showHint:NSEaseLocalizedString(@"receiveCmd", @"receive cmd message")];
            break;
        }
    }
}

- (void)didReceiveHasDeliveredAcks:(NSArray *)aMessages
{
    
    for(EMMessage *message in aMessages){
        [self _updateMessageStatus:message];
    }
}

- (void)didReceiveHasReadAcks:(NSArray *)aMessages
{
    
    for (EMMessage *message in aMessages) {
//        NSDictionary *dic = [NSDictionary dictionaryWithDictionary:message.ext];
//        NSString *nickname = [NSString stringWithFormat:@"%@",[dic objectForKey:@"nickname"]];
//        if (![MyTool isNULL:nickname]) {
//            NSString *avatarurl = [NSString stringWithFormat:@"%@",[dic objectForKey:@"avatarurl"]];
//            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:message.conversationId]];
//            peopleModel.avatarUrl = avatarurl;
//            peopleModel.nickname = nickname;
//            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.id];
//        }
        
        if (![self.conversation.conversationId isEqualToString:message.conversationId]){
            continue;
        }

        __block id<IMessageModel> model = nil;
        __block BOOL isHave = NO;
        [self.dataArray enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop)
         {
             if ([obj conformsToProtocol:@protocol(IMessageModel)])
             {
                 model = (id<IMessageModel>)obj;
                 if ([model.messageId isEqualToString:message.messageId])
                 {
                     model.message.isReadAcked = YES;
                     isHave = YES;
                     *stop = YES;
                 }
             }
         }];
        
        if(!isHave){
            return;
        }
        
        if (_delegate && [_delegate respondsToSelector:@selector(messageViewController:didReceiveHasReadAckForModel:)]) {
            [_delegate messageViewController:self didReceiveHasReadAckForModel:model];
        }
        else{
            [self.tableView reloadData];
        }
    }
}

- (void)didMessageStatusChanged:(EMMessage *)aMessage
                          error:(EMError *)aError;
{
    [self _updateMessageStatus:aMessage];
}

- (void)didMessageAttachmentsStatusChanged:(EMMessage *)message
                                     error:(EMError *)error{
    
    if (!error) {
        EMFileMessageBody *fileBody = (EMFileMessageBody*)[message body];
        if ([fileBody type] == EMMessageBodyTypeImage) {
            EMImageMessageBody *imageBody = (EMImageMessageBody *)fileBody;
            if ([imageBody thumbnailDownloadStatus] == EMDownloadStatusSuccessed)
            {
                [self _reloadTableViewDataWithMessage:message];
            }
        }else if([fileBody type] == EMMessageBodyTypeVideo){
            EMVideoMessageBody *videoBody = (EMVideoMessageBody *)fileBody;
            if ([videoBody thumbnailDownloadStatus] == EMDownloadStatusSuccessed)
            {
                [self _reloadTableViewDataWithMessage:message];
            }
        }else if([fileBody type] == EMMessageBodyTypeVoice){
            if ([fileBody downloadStatus] == EMDownloadStatusSuccessed)
            {
                [self _reloadTableViewDataWithMessage:message];
            }
        }
        
    }else{
        
    }
}

#pragma mark - EMCDDeviceManagerProximitySensorDelegate

- (void)proximitySensorChanged:(BOOL)isCloseToUser
{
    AVAudioSession *audioSession = [AVAudioSession sharedInstance];
    if (isCloseToUser)
    {
        [audioSession setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
    } else {
        [audioSession setCategory:AVAudioSessionCategoryPlayback error:nil];
        if (self.playingVoiceModel == nil) {
            [[EMCDDeviceManager sharedInstance] disableProximitySensor];
        }
    }
    [audioSession setActive:YES error:nil];
}

#pragma mark - action

- (void)copyMenuAction:(id)sender
{
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    if (self.menuIndexPath && self.menuIndexPath.row > 0) {
        id<IMessageModel> model = [self.dataArray objectAtIndex:self.menuIndexPath.row];
        pasteboard.string = model.text;
    }
    
    self.menuIndexPath = nil;
}

- (void)deleteMenuAction:(id)sender
{
    if (self.menuIndexPath && self.menuIndexPath.row > 0) {
        id<IMessageModel> model = [self.dataArray objectAtIndex:self.menuIndexPath.row];
        NSMutableIndexSet *indexs = [NSMutableIndexSet indexSetWithIndex:self.menuIndexPath.row];
        NSMutableArray *indexPaths = [NSMutableArray arrayWithObjects:self.menuIndexPath, nil];
        
        [self.conversation deleteMessageWithId:model.message.messageId error:nil];
        [self.messsagesSource removeObject:model.message];
        
        if (self.menuIndexPath.row - 1 >= 0) {
            id nextMessage = nil;
            id prevMessage = [self.dataArray objectAtIndex:(self.menuIndexPath.row - 1)];
            if (self.menuIndexPath.row + 1 < [self.dataArray count]) {
                nextMessage = [self.dataArray objectAtIndex:(self.menuIndexPath.row + 1)];
            }
            if ((!nextMessage || [nextMessage isKindOfClass:[NSString class]]) && [prevMessage isKindOfClass:[NSString class]]) {
                [indexs addIndex:self.menuIndexPath.row - 1];
                [indexPaths addObject:[NSIndexPath indexPathForRow:(self.menuIndexPath.row - 1) inSection:0]];
            }
        }
        
        [self.dataArray removeObjectsAtIndexes:indexs];
        [self.tableView beginUpdates];
        [self.tableView deleteRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationFade];
        [self.tableView endUpdates];
    }
    
    self.menuIndexPath = nil;
}

#pragma mark - public 

- (NSArray *)formatMessages:(NSArray *)messages
{
    NSMutableArray *formattedArray = [[NSMutableArray alloc] init];
    if ([messages count] == 0) {
        return formattedArray;
    }
    
    for (EMMessage *message in messages) {
        //Calculate time interval
        CGFloat interval = (self.messageTimeIntervalTag - message.timestamp) / 1000;
        NSLog(@"=======messageTimeIntervalTag:%0.f,%0.f",self.messageTimeIntervalTag,interval);
        if (self.messageTimeIntervalTag < 0 || interval > 60 || interval < -60) {
            NSDate *messageDate = [NSDate dateWithTimeIntervalInMilliSecondSince1970:(NSTimeInterval)message.timestamp];
            NSString *timeStr = @"";
            
            if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:stringForDate:)]) {
                timeStr = [_dataSource messageViewController:self stringForDate:messageDate];
            }
            else{
                timeStr = [messageDate formattedTime];
            }
            [formattedArray addObject:timeStr];
            self.messageTimeIntervalTag = message.timestamp;
        }
        
        //Construct message model
        id<IMessageModel> model = nil;
        if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:modelForMessage:)]) {
            model = [_dataSource messageViewController:self modelForMessage:message];
        }
        else{
            model = [[EaseMessageModel alloc] initWithMessage:message];
            model.avatarImage = [UIImage imageNamed:@"EaseUIResource.bundle/user"];
            model.failImageName = @"imageDownloadFail";
        }

        if (model) {
            [formattedArray addObject:model];
        }
    }
    
    return formattedArray;
}


-(void)addMessageToDataSource:(EMMessage *)message
                     progress:(id)progress
{
    
    [self.messsagesSource addObject:message];
    
    __weak EaseMessageViewController *weakSelf = self;
    dispatch_async(_messageQueue, ^{
        NSArray *messages = [weakSelf formatMessages:@[message]];
        
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf.dataArray addObjectsFromArray:messages];
            [weakSelf.tableView reloadData];
            
            //0208，杨锐说去掉
            if (weakSelf.tableView.contentSize.height - weakSelf.tableView.contentOffset.y < weakSelf.tableView.frame.size.height + 20) {
                [weakSelf.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:[weakSelf.dataArray count] - 1 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:NO];
            }
        });
    });
}

#pragma mark - public

- (void)tableViewDidTriggerHeaderRefresh
{
    self.messageTimeIntervalTag = -1;
    NSString *messageId = nil;
    if ([self.messsagesSource count] > 0) {
        messageId = [(EMMessage *)self.messsagesSource.firstObject messageId];
    }
    else {
        messageId = nil;
    }
    [self _loadMessagesBefore:messageId count:self.messageCountOfPage append:YES];
    
    [self tableViewDidFinishTriggerHeader:YES reload:YES];
}

#pragma mark - send message

- (void)_refreshAfterSentMessage:(EMMessage*)aMessage
{
    if ([self.messsagesSource count] && [EMClient sharedClient].options.sortMessageByServerTime) {
        NSString *msgId = aMessage.messageId;
        EMMessage *last = self.messsagesSource.lastObject;
        if ([last isKindOfClass:[EMMessage class]]) {
            
            __block NSUInteger index = NSNotFound;
            index = NSNotFound;
            [self.messsagesSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(EMMessage *obj, NSUInteger idx, BOOL *stop) {
                if ([obj isKindOfClass:[EMMessage class]] && [obj.messageId isEqualToString:msgId]) {
                    index = idx;
                    *stop = YES;
                }
            }];
            if (index != NSNotFound) {
                [self.messsagesSource removeObjectAtIndex:index];
                [self.messsagesSource addObject:aMessage];
                
                //格式化消息
                self.messageTimeIntervalTag = -1;
                NSArray *formattedMessages = [self formatMessages:self.messsagesSource];
                [self.dataArray removeAllObjects];
                [self.dataArray addObjectsFromArray:formattedMessages];
                [self.tableView reloadData];
                
                [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:[self.dataArray count] - 1 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:NO];
                return;
            }
        }
    }
    [self.tableView reloadData];
}

-(void)waitEnable{
//    [_chatBarMoreView setUserInteractionEnabled:YES];
//    [_chatToolbar setUserInteractionEnabled:YES];
//    [_chatBarMoreView setUserInteractionEnabled:YES];
//    [_faceView setUserInteractionEnabled:YES];
//    [_recordView setUserInteractionEnabled:YES];
    _isAgainInput = YES;
}

- (void)_sendMessage:(EMMessage *)message
{
    //在扩展消息中添加头像和昵称
    NSMutableDictionary * extParam = [NSMutableDictionary dictionaryWithDictionary:message.ext];
    
    if (self.userModel.avatarUrl==nil) {
        [extParam addEntriesFromDictionary:@{@"avatarurl":@"",@"nickname":self.userModel.nickName}];
    }
    else
    {
        [extParam addEntriesFromDictionary:@{@"avatarurl":self.userModel.avatarUrl,@"nickname":self.userModel.nickName}];
    }
    message.ext = extParam;
    
    NSLog(@"%@",message.ext);
//    MsgContent = "\U5bf9\U65b9\U5df2\U6536\U5230\U8f6c\U8d26";
//    money = 10;
//    msgType = turn;
//    nickname = "\U6c5f\U897f\U7684";
//    {
//        avatarurl = "/uploadFile/avatar/[2018-02-02-17-02-26]_0.5751161209361985.jpg";
//        nickname = "\U4e00\U5149";
//    }
    
    ZCZHXRedMsgModel *redModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:message.ext];
    if ([MyTool isNULL:redModel.msgType]||(![redModel.msgType isEqualToString:HX_redMsg_turn])) {
//        if (!_isAgainInput) {
//            dispatch_async(dispatch_get_main_queue(), ^{
//                NSString *promptStr = [NSString stringWithFormat:@"%@秒内不能连续发消息",[MyTool getSystemWordWithTime]];
//                [self showHint:promptStr];
//            });
//            return;
//        }
        _isAgainInput = NO;
    }
   
    
    NSInteger systemTime = [[MyTool getSystemWordWithTime] integerValue];
    [self performSelector:@selector(waitEnable) withObject:nil afterDelay:systemTime];


//    @property (strong, nonatomic) UIView *chatToolbar;//底部输入控件
//
//    @property(strong, nonatomic) EaseChatBarMoreView *chatBarMoreView;//底部功能控件
//    @property(strong, nonatomic) EaseFaceView *faceView;//底部表情控件
//    @property(strong, nonatomic) EaseRecordView *recordView;//底部录音控件
//        [_chatBarMoreView setUserInteractionEnabled:NO];
//    [_chatToolbar setUserInteractionEnabled:NO];
//        [_chatBarMoreView setUserInteractionEnabled:NO];
//        [_faceView setUserInteractionEnabled:NO];
//        [_recordView setUserInteractionEnabled:NO];
    
//        NSInteger systemTime = [[MyTool getSystemWordWithTime] integerValue];
//    [self performSelector:@selector(waitEnable) withObject:nil afterDelay:systemTime];
    
    if (self.conversation.type == EMConversationTypeGroupChat){
        message.chatType = EMChatTypeGroupChat;
    }
    else if (self.conversation.type == EMConversationTypeChatRoom){
        message.chatType = EMChatTypeChatRoom;
    }
    
    [self addMessageToDataSource:message progress:nil];
    
    __weak typeof(self) weakself = self;
    [[EMClient sharedClient].chatManager sendMessage:message progress:^(int progress) {
        if (weakself.dataSource && [weakself.dataSource respondsToSelector:@selector(messageViewController:updateProgress:messageModel:messageBody:)]) {
            [weakself.dataSource messageViewController:weakself updateProgress:progress messageModel:nil messageBody:message.body];
        }
    } completion:^(EMMessage *aMessage, EMError *aError) {
        if (!aError) {
            [weakself _refreshAfterSentMessage:aMessage];
        }
        else {
            [weakself.tableView reloadData];
        }
    }];
}

- (void)sendTextMessage:(NSString *)text
{
    NSDictionary *ext = nil;
    if (self.conversation.type == EMConversationTypeChatRoom) {
        NSArray *targets = [self _searchAtTargets:text];
        if ([targets count]) {
            __block BOOL atAll = NO;
            [targets enumerateObjectsUsingBlock:^(NSString *target, NSUInteger idx, BOOL *stop) {
                if ([target compare:kGroupMessageAtAll options:NSCaseInsensitiveSearch] == NSOrderedSame) {
                    atAll = YES;
                    *stop = YES;
                }
            }];
            if (atAll) {
                ext = @{kGroupMessageAtList: kGroupMessageAtAll};
            }
            else {
                ext = @{kGroupMessageAtList: targets};
            }
        }
    }
    [self sendTextMessage:text withExt:ext];
}

- (void)sendTextMessage:(NSString *)text withExt:(NSDictionary*)ext
{
    EMMessage *message = [EaseSDKHelper sendTextMessage:text
                                                   to:self.conversation.conversationId
                                          messageType:[self _messageTypeFromConversationType]
                                           messageExt:ext];
    [self _sendMessage:message];
}

- (void)sendLocationMessageLatitude:(double)latitude
                          longitude:(double)longitude
                         andAddress:(NSString *)address
                            WithExt:(NSDictionary *)param
{
    EMMessage *message = [EaseSDKHelper sendLocationMessageWithLatitude:latitude
                                                            longitude:longitude
                                                              address:address
                                                                   to:self.conversation.conversationId
                                                          messageType:[self _messageTypeFromConversationType]
                                                           messageExt:param];
    [self _sendMessage:message];
}
- (void)sendImageMessageWithData:(NSData *)imageData WithExt:(NSDictionary *)param
{
    id progress = nil;
    if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:progressDelegateForMessageBodyType:)]) {
        progress = [_dataSource messageViewController:self progressDelegateForMessageBodyType:EMMessageBodyTypeImage];
    }
    else{
        progress = self;
    }
    
    EMMessage *message = [EaseSDKHelper sendImageMessageWithImageData:imageData
                                                                   to:self.conversation.conversationId
                                                          messageType:[self _messageTypeFromConversationType]
                                                           messageExt:param];
    [self _sendMessage:message];
}

- (void)sendImageMessage:(UIImage *)image WithExt:(NSDictionary *)params
{
    id progress = nil;
    if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:progressDelegateForMessageBodyType:)]) {
        progress = [_dataSource messageViewController:self progressDelegateForMessageBodyType:EMMessageBodyTypeImage];
    }
    else{
        progress = self;
    }
    
    EMMessage *message = [EaseSDKHelper sendImageMessageWithImage:image
                                                             to:self.conversation.conversationId
                                                    messageType:[self _messageTypeFromConversationType]
                                                     messageExt:params];
    [self _sendMessage:message];
}
- (void)sendImageMessage:(UIImage *)image
{
    id progress = nil;
    if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:progressDelegateForMessageBodyType:)]) {
        progress = [_dataSource messageViewController:self progressDelegateForMessageBodyType:EMMessageBodyTypeImage];
    }
    else{
        progress = self;
    }
    
    EMMessage *message = [EaseSDKHelper sendImageMessageWithImage:image
                                                               to:self.conversation.conversationId
                                                      messageType:[self _messageTypeFromConversationType]
                                                       messageExt:nil];
    [self _sendMessage:message];
}
- (void)sendVoiceMessageWithLocalPath:(NSString *)localPath
                             duration:(NSInteger)duration
                                  ext:(NSDictionary *)parms
{
    id progress = nil;
    if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:progressDelegateForMessageBodyType:)]) {
        progress = [_dataSource messageViewController:self progressDelegateForMessageBodyType:EMMessageBodyTypeVoice];
    }
    else{
        progress = self;
    }
    
    EMMessage *message = [EaseSDKHelper sendVoiceMessageWithLocalPath:localPath
                                                           duration:duration
                                                                 to:self.conversation.conversationId
                                                        messageType:[self _messageTypeFromConversationType]
                                                         messageExt:parms];
    [self _sendMessage:message];
}

- (void)sendVideoMessageWithURL:(NSURL *)url
{
    id progress = nil;
    if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:progressDelegateForMessageBodyType:)]) {
        progress = [_dataSource messageViewController:self progressDelegateForMessageBodyType:EMMessageBodyTypeVideo];
    }
    else{
        progress = self;
    }
    
    EMMessage *message = [EaseSDKHelper sendVideoMessageWithURL:url
                                                           to:self.conversation.conversationId
                                                  messageType:[self _messageTypeFromConversationType]
                                                   messageExt:nil];
    [self _sendMessage:message];
}

#pragma mark - notifycation
- (void)didBecomeActive
{
    // 从后台切回来时，只有消息列表发生变化才重新加载，避免秒切也整表刷新
    EMMessage *lastMessage = self.messsagesSource.lastObject;
    NSString *lastMessageId = lastMessage ? lastMessage.messageId : @"";
    if (self.dataArray.count == 0 || ![lastMessageId isEqualToString:self.cwLastForegroundMessageId]) {
        self.cwLastForegroundMessageId = lastMessageId;
        self.dataArray = [[self formatMessages:self.messsagesSource] mutableCopy];
        [self.tableView reloadData];
    }
    
    if (self.isViewDidAppear)
    {
        NSMutableArray *unreadMessages = [NSMutableArray array];
        for (EMMessage *message in self.messsagesSource)
        {
            if ([self shouldSendHasReadAckForMessage:message read:NO])
            {
                [unreadMessages addObject:message];
            }
        }
        if ([unreadMessages count])
        {
            [self _sendHasReadResponseForMessages:unreadMessages isRead:YES];
        }
        
        [_conversation markAllMessagesAsRead:nil];
        if (self.dataSource && [self.dataSource respondsToSelector:@selector(messageViewControllerMarkAllMessagesAsRead:)]) {
            [self.dataSource messageViewControllerMarkAllMessagesAsRead:self];
        }
    }
}

- (void)hideImagePicker
{
    if (_imagePicker && [EaseSDKHelper shareHelper].isShowingimagePicker) {
        [_imagePicker dismissViewControllerAnimated:NO completion:nil];
    }
}

#pragma mark - private
- (void)_reloadTableViewDataWithMessage:(EMMessage *)message
{
    if ([self.conversation.conversationId isEqualToString:message.conversationId])
    {
        for (int i = 0; i < self.dataArray.count; i ++) {
            id object = [self.dataArray objectAtIndex:i];
            if ([object isKindOfClass:[EaseMessageModel class]]) {
                id<IMessageModel> model = object;
                if ([message.messageId isEqualToString:model.messageId]) {
                    id<IMessageModel> model = nil;
                    if (self.dataSource && [self.dataSource respondsToSelector:@selector(messageViewController:modelForMessage:)]) {
                        model = [self.dataSource messageViewController:self modelForMessage:message];
                    }
                    else{
                        model = [[EaseMessageModel alloc] initWithMessage:message];
                        model.avatarImage = [UIImage imageNamed:@"EaseUIResource.bundle/user"];
                        model.failImageName = @"imageDownloadFail";
                    }
                    
                    [self.tableView beginUpdates];
                    [self.dataArray replaceObjectAtIndex:i withObject:model];
                    [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:i inSection:0]] withRowAnimation:UITableViewRowAnimationNone];
                    [self.tableView endUpdates];
                    break;
                }
            }
        }
    }
}

- (void)_updateMessageStatus:(EMMessage *)aMessage
{
    BOOL isChatting = [aMessage.conversationId isEqualToString:self.conversation.conversationId];
    if (aMessage && isChatting) {
        id<IMessageModel> model = nil;
        if (_dataSource && [_dataSource respondsToSelector:@selector(messageViewController:modelForMessage:)]) {
            model = [_dataSource messageViewController:self modelForMessage:aMessage];
        }
        else{
            model = [[EaseMessageModel alloc] initWithMessage:aMessage];
            model.avatarImage = [UIImage imageNamed:@"EaseUIResource.bundle/user"];
            model.failImageName = @"imageDownloadFail";
        }
        if (model) {
            __block NSUInteger index = NSNotFound;
            [self.dataArray enumerateObjectsUsingBlock:^(EaseMessageModel *model, NSUInteger idx, BOOL *stop){
                if ([model conformsToProtocol:@protocol(IMessageModel)]) {
                    if ([aMessage.messageId isEqualToString:model.message.messageId])
                    {
                        index = idx;
                        *stop = YES;
                    }
                }
            }];
            
            if (index != NSNotFound)
            {
                [self.dataArray replaceObjectAtIndex:index withObject:model];
                [self.tableView beginUpdates];
                [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:index inSection:0]] withRowAnimation:UITableViewRowAnimationNone];
                [self.tableView endUpdates];
            }
        }
    }
}

- (NSArray*)_searchAtTargets:(NSString*)text
{
    NSMutableArray *targets = nil;
    if (text.length > 1) {
        targets = [NSMutableArray array];
        NSArray *splits = [text componentsSeparatedByString:@"@"];
        if ([splits count]) {
            for (NSString *split in splits) {
                if (split.length) {
                    NSString *atALl = NSEaseLocalizedString(@"group.atAll", @"all");
                    if (split.length >= atALl.length && [split compare:atALl options:NSCaseInsensitiveSearch range:NSMakeRange(0, atALl.length)] == NSOrderedSame) {
                        [targets removeAllObjects];
                        [targets addObject:kGroupMessageAtAll];
                        return targets;
                    }
                    for (EaseAtTarget *target in self.atTargets) {
                        if ([target.userId length]) {
                            if ([split hasPrefix:target.userId] || (target.nickname && [split hasPrefix:target.nickname])) {
                                [targets addObject:target.userId];
                                [self.atTargets removeObject:target];
                                break;
                            }
                        }
                    }
                }
            }
        }
    }
    return targets;
}

#pragma mark 表情
- (NSMutableAttributedString *)emotionStrWithString:(NSString *)text
{

    
    NSString *filePath = [[NSBundle mainBundle] pathForResource:@"emoticons" ofType:@"plist"];
    NSArray  *face = [NSArray arrayWithContentsOfFile:filePath];
    //1、创建一个可变的属性字符串
    NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithString:text];
    //2、通过正则表达式来匹配字符串
    NSString *regex_emoji = @"\\[[a-zA-Z0-9\\/\\u4e00-\\u9fa5]+\\]"; //匹配表情
    
    NSError *error = nil;
    NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:regex_emoji options:NSRegularExpressionCaseInsensitive error:&error];
    if (!re) {
        NSLog(@"%@", [error localizedDescription]);
        return attributeString;
    }
    
    NSArray *resultArray = [re matchesInString:text options:0 range:NSMakeRange(0, text.length)];
    //3、获取所有的表情以及位置
    //用来存放字典，字典中存储的是图片和图片对应的位置
    NSMutableArray *imageArray = [NSMutableArray arrayWithCapacity:resultArray.count];
    //根据匹配范围来用图片进行相应的替换
    for(NSTextCheckingResult *match in resultArray) {
        //获取数组元素中得到range
        NSRange range = [match range];
        //获取原字符串中对应的值
        NSString *subStr = [text substringWithRange:range];
        for (int i = 0; i < face.count; i ++) {
            if ([face[i][@"cht"] isEqualToString:subStr]) {
                //face[i][@"png"]就是我们要加载的图片
                //新建文字附件来存放我们的图片,iOS7才新加的对象
                NSTextAttachment *textAttachment = [[NSTextAttachment alloc] init];
                //给附件添加图片
                textAttachment.image = [UIImage imageNamed:face[i][@"png"]];
                //调整一下图片的位置,如果你的图片偏上或者偏下，调整一下bounds的y值即可
                textAttachment.bounds = CGRectMake(0, -8, textAttachment.image.size.width, textAttachment.image.size.height);
                //把附件转换成可变字符串，用于替换掉源字符串中的表情文字
                NSAttributedString *imageStr = [NSAttributedString attributedStringWithAttachment:textAttachment];
                //把图片和图片对应的位置存入字典中
                NSMutableDictionary *imageDic = [NSMutableDictionary dictionaryWithCapacity:2];
                [imageDic setObject:imageStr forKey:@"image"];
                [imageDic setObject:[NSValue valueWithRange:range] forKey:@"range"];
                //把字典存入数组中
                [imageArray addObject:imageDic];
            }
        }
    }
    
    //4、从后往前替换，否则会引起位置问题
    for (int i = (int)imageArray.count -1; i >= 0; i--) {
        NSRange range;
        [imageArray[i][@"range"] getValue:&range];
        //进行替换
        [attributeString replaceCharactersInRange:range withAttributedString:imageArray[i][@"image"]];
    }
    return attributeString;
}

//#pragma mark - scrollview
//- (void)scrollViewDidScroll:(UIScrollView *)scrollView
//{
//    CGFloat height = scrollView.frame.size.height;
//    CGFloat contentYoffset = scrollView.contentOffset.y;
//    CGFloat distanceFromBottom = scrollView.contentSize.height - contentYoffset;
//    NSLog(@"====height:%f contentYoffset:%f frame.y:%f",height,contentYoffset,scrollView.frame.origin.y);
//    if (distanceFromBottom < height) {
//        [self.tableView reloadData];
//    }
//}
@end
