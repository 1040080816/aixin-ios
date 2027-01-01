//
//  ChatViewController2.m
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//
#import "ChatViewController2.h"
#import "UserProfileViewController.h"
#import "UserProfileManager.h"
#import "MyAPI.h"
#import "RedPackageDetail.h"
#import "HBFilterModel.h"
#import "PeoPleInfo.h"
#import "ChatDemoHelper.h"
#import "continueRoomTime.h"
#import "RoomModel.h"
#import "continueTimeVC.h"
#import "NoPushQunViewController.h"
#import "PeopleInfoViewController.h"
#import "ShouRedPackageCell.h"
#import "FaRedPackageCell.h"
#import "SolitaireViewController1.h"
#import "ThunderViewController1.h"
#import "ContactSelectionViewController.h"
#import "GroupSettingViewController.h"
#import <Hyphenate/EMGroup.h>
#import "ContactView.h"
#import "GroupSubjectChangingViewController.h"
#import "SearchMessageViewController.h"
#import "ChatGroupDetailViewController.h"
#import "ZCZHXRedMsgModel.h"
#import "ZCZHXRedSuccessModel.h"
#import <AVFoundation/AVFoundation.h>
#import "SendSingleView.h"
#import "VMarqueeBar.h"
#import "CWFaBaoDuoVC.h"
#import "ChatDetailViewController.h"
#import "ChatViewController.h"
#import "DHZJJLVC.h"

@interface CWPlatformNoticeDetailVC : UIViewController
@property (nonatomic, copy) NSString *noticeTitle;
@property (nonatomic, copy) NSString *noticeContent;
@end

@implementation CWPlatformNoticeDetailVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.noticeTitle.length > 0 ? self.noticeTitle : @"群公告";
    self.view.backgroundColor = [UIColor whiteColor];

    UITextView *textView = [[UITextView alloc] initWithFrame:CGRectZero];
    textView.translatesAutoresizingMaskIntoConstraints = NO;
    textView.editable = NO;
    textView.selectable = YES;
    textView.scrollEnabled = YES;
    textView.backgroundColor = [UIColor whiteColor];
    textView.textContainerInset = UIEdgeInsetsMake(16, 14, 28, 14);

    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 4;
    NSDictionary *attributes = @{
        NSFontAttributeName: [MyTool FONT:15],
        NSForegroundColorAttributeName: [UIColor colorWithWhite:0.18 alpha:1.0],
        NSParagraphStyleAttributeName: paragraphStyle
    };
    textView.attributedText = [[NSAttributedString alloc] initWithString:self.noticeContent ?: @"" attributes:attributes];

    [self.view addSubview:textView];
    UILayoutGuide *guide = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [textView.topAnchor constraintEqualToAnchor:guide.topAnchor],
        [textView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [textView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [textView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

@end

@interface ChatViewController2 ()<EMClientDelegate,EaseMessageViewControllerDelegate,UITextFieldDelegate,EMGroupManagerDelegate,AVAudioPlayerDelegate,EMChatManagerDelegate>
{
    UIMenuItem *_copyMenuItem;
    UIMenuItem *_deleteMenuItem;
    UIMenuItem *_transpondMenuItem;
}

@property (nonatomic) BOOL isPlayingAudio;
@property (nonatomic, retain)AVAudioPlayer *player;
@property (nonatomic) NSMutableDictionary *emotionDic;
@property (nonatomic, copy) EaseSelectAtTargetCallback selectedCallback;
@property (nonatomic, copy) NSString *psdType;
@property (nonatomic,strong)UIView *gragView;
@property (nonatomic,strong)UIView *redPackageView;
@property (strong, nonatomic) id<IMessageModel> model;
//上方余额金币数
@property (strong,nonatomic)UIView *topView;
//余额金币数
@property (strong ,nonatomic)UILabel *label1;
//盈亏
@property (strong,nonatomic)UILabel *label2;
//房间室里面的人
@property (strong, nonatomic) EMChatroom *chatgroup;
// 续费按钮的点击事件视图
@property (strong,nonatomic)continueRoomTime *createRoomView;

//倒计时时间
@property (nonatomic,strong)UILabel *timeLabel;
//定时器
@property (strong,nonatomic)NSTimer *timer;
//输入雷点视图
@property (nonatomic,strong)UIView *pdView;
@property (nonatomic,strong)UIView *blackView;
@property (nonatomic,strong)UITextField *tf1;
// 时间
@property(assign ,nonatomic)int num1;
@property (nonatomic,copy)NSString *msgType;

@property (nonatomic,strong)ZCZHXRedMsgModel *redModel;

@property (nonatomic,strong)HBFilterModel *hbFilterModel;
//红包界面的视图
@property (nonatomic,strong)UIImageView *headIcon;
@property (nonatomic,strong)UIImageView *zhuan;
@property (nonatomic,strong)UILabel *nickNameLabel;
@property (nonatomic,strong)UILabel *msgLabel;
//红包类型
@property (nonatomic,copy)NSString *msgString;
//红包id
@property (nonatomic,copy)NSString *redpacketid;
//红包数据
@property (nonatomic,strong)ZCZHXRedMsgModel *redMsgModel;

@property (nonatomic,strong)UIButton *kaiBtn;
@property (nonatomic,strong)UILabel *redDetaiLabel;
@property (nonatomic,strong)UIButton *btn3;
//金币数
@property (nonatomic,copy)NSString *goldString;
// 初始化
@property (nonatomic,copy)NSString *conversationChatter;
@property (nonatomic,assign)EMConversationType conversationType;
@property (nonatomic,strong)UIImageView *viewRight;
@property (nonatomic,strong) VMarqueeBar *  vMarqueeBarView;
@property (nonatomic,strong) NSDictionary *platformNoticeDict;
@property (nonatomic,strong) ZCZHomeListModel *homeListModel;

@property(nonatomic,strong) SendSingleView * sendSingleView;

/**雷点*/
@property (nonatomic,copy) NSString *inputMoneyStr;
/**雷点*/
@property (nonatomic,copy) NSString *inputRayPointStr;

//刚进入房间的时间
@property (nonatomic,strong) NSString *enterHomeTimeStr;

@property (nonatomic,assign) BOOL isEnableSendRed;


@end

@implementation ChatViewController2

-(UIView *)gragView{
    if (_gragView == nil) {
        _gragView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height)];
        _gragView.backgroundColor = [UIColor colorWithRed:20/255.0 green:20/255.0 blue:20/255.0 alpha:0.5];
    }
    return _gragView;
}
-(NSArray *)contactsSource{
    if (_contactsSource == nil) {
        _contactsSource = [NSArray array];
    }
    return  _contactsSource;
}
-(UIView *)redPackageView{
    if (_redPackageView == nil) {
        _redPackageView = [[UIView alloc]init];
        _redPackageView.backgroundColor = [UIColor clearColor];
        
    }
    return _redPackageView;
}

-(continueRoomTime *)createRoomView{
    if (nil == _createRoomView) {
    
        _createRoomView = [[continueRoomTime alloc]initWithFrame:CGRectMake(40, -self.view.height, self.view.width-90, SHeight*0.51)];
        
        [_createRoomView createWithSEL:@selector(createRoomClick1:) WithVC:self];
        [self.view addSubview:_createRoomView];
    }
    return _createRoomView;
}

-(EMChatroom *)chatgroup{
    if (_chatgroup == nil) {
        _chatgroup = [EMChatroom chatroomWithId:self.roomId];
        
        EMChatroom *model = _chatgroup;
        
        NSLog(@"--self.roomId = %@----EMGroup *model = %@",self.roomId,model);
        
        
    }
    
    return _chatgroup;
}

- (instancetype)initWithConversationChatter:(NSString *)conversationChatter
                           conversationType:(EMConversationType)conversationType
{

    self = [super initWithConversationChatter:conversationChatter conversationType:conversationType];
    if (self) {
        self.conversationChatter = conversationChatter;
        self.conversationType = conversationType;
    }
    
    return self;
}

+(id)sharedManagerWithConversationChatter:(NSString *)conversationChatter
                         conversationType:  (EMConversationType)conversationType {
    
    static ChatViewController2 *sharedMyManager = nil;
    
    static dispatch_once_t onceToken;
    
    dispatch_once (&onceToken, ^{
        sharedMyManager = [[self alloc] initWithConversationChatter:conversationChatter conversationType:conversationType];
        
    });
    return sharedMyManager;
    
}
- (void)dealloc {
    NSLog(@"我死了");
    [[EMClient sharedClient].chatManager removeDelegate:self];
    [[EMClient sharedClient].roomManager removeDelegate:self];
    [[EMClient sharedClient] removeDelegate:self];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    self.player=nil;
   
    //离开房间，调用退出接口
//    [MyAPI AppDelCustomerWithRoomId:self.conversation.conversationId  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
//        //        if (retmodel.retSuccess) {
//        //            [SVProgressHUD showSuccessWithStatus:@"退出成功"];
//        //        }else{
//        //            [SVProgressHUD showInfoWithStatus:@"退出房间失败"];
//        //        }
//    } WithFailure:^(NSError * _Nonnull error) {
//        //[SVProgressHUD showErrorWithStatus:@"退出房间失败"];
//    }];
}
-(UIView *)blackView{
    if (_blackView == nil) {
        _blackView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height)];
        _blackView.backgroundColor = [UIColor blackColor];
        _blackView.alpha = 0.5;
    }
    return _blackView;
}
-(UIView *)pdView{
    if (_pdView == nil) {
        _pdView = [[UIView alloc]initWithFrame:CGRectMake(20, (SHeight-64)/2-75, self.view.width-40, 150)];
        _pdView.layer.cornerRadius = 5;
        _pdView.layer.masksToBounds = YES;
        _pdView.backgroundColor = [UIColor whiteColor];
        UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0,10 , _pdView.width, 40)];
        label1.text = @"输入雷点";
        label1.font = [MyTool FONT:22];
        label1.textColor = [UIColor colorWithRed:17/255.0 green:139/255.0 blue:226/255.0 alpha:1.0];
        label1.textAlignment = NSTextAlignmentCenter;
        [_pdView addSubview:label1];
        UITextField *tf1 = [[UITextField alloc]initWithFrame:CGRectMake(10, 60, self.view.width-60, 40)];
        tf1.borderStyle = UITextBorderStyleRoundedRect;
        tf1.keyboardType = UIKeyboardTypeNumberPad;
        self.tf1 = tf1;
        self.tf1.delegate = self;
        [_pdView addSubview:tf1];
        UIButton *btn1 = [[UIButton alloc]initWithFrame:CGRectMake(0, 110, _pdView.width/2, 30)];
        [btn1 addTarget:self action:@selector(CancelClick) forControlEvents:UIControlEventTouchUpInside];
        [btn1 setTitleColor:[UIColor colorWithRed:17/255.0 green:139/255.0 blue:226/255.0 alpha:1.0] forState:UIControlStateNormal];
        [btn1 setTitle:@"取消" forState:UIControlStateNormal];
        [_pdView addSubview:btn1];
        UIButton *btn2 = [[UIButton alloc]initWithFrame:CGRectMake(_pdView.width/2, 110, _pdView.width/2, 30)];
        [btn2 addTarget:self action:@selector(SureClick) forControlEvents:UIControlEventTouchUpInside];
        [btn2 setTitleColor:[UIColor colorWithRed:17/255.0 green:139/255.0 blue:226/255.0 alpha:1.0] forState:UIControlStateNormal];
        [btn2 setTitle:@"确定" forState:UIControlStateNormal];
        [_pdView addSubview:btn2];
    }
    return  _pdView;
}
#pragma mark - 踩雷红包界面的隐藏
-(void)CancelClick{
    [self.pdView removeFromSuperview];
    self.pdView = nil;
    [self.blackView removeFromSuperview];
    self.blackView  =nil;
}
#pragma mark - 发踩雷红包
-(void)SureClick{
    int num = self.tf1.text.intValue;
    if ([MyTool JudgeIsEmpty:self.tf1.text]) {
        [KVNProgress showErrorWithStatus:@"请输入雷点1~9"];
        return;
    }else if (num == 0) {
        [KVNProgress showErrorWithStatus:@"雷点不能为0"];
        return;
    }else{
        __weak typeof(self) weakSelf = self;
       
        [KVNProgress showWithStatus:@"正在发包"];
        [MyAPI AppsendRedBagThunderWithId:self.roomId WithType:self.roomType WithbombPoint:self.tf1.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [KVNProgress dismiss];
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [weakSelf CancelClick];
                [weakSelf loadData];
            }else{
                [KVNProgress showErrorWithStatus:retmodel.retMsg];
               
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [KVNProgress dismiss];
        }];

    }
}

#pragma mark - 刷新房间数据
-(void)reloadHomeMsgData{
    
    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:self.roomId]];
    
//    amount = 2;
//    createTime = "2018-01-02 17:20:57";
//    huanxinGroupId = 37210246152196;
//    id = 108;
//    isWelfare = 1;
//    moneyMax = 10;
//    moneyMin = 10;
//    name = "ghg ";
//    notice = "";
//    odds = 1;
//    password = 111111;
//    personal = 1;
//    punishType = "";
//    roomUrl = "";
//    status = 0;
//    type = 2;
//    userId = 76;
//    userName = "\U56de\U5bb6\U89c1\U89c1\U8fc7";
//    welfareType = "WELFARE_SHUN_ZI,WELFARE_BAO_ZI";
    
    _homeListModel = model;
    
    self.titleName = model.name;
    self.roomMasterName = model.userName;
    self.addTime = model.createTime;
    self.roomHeadUrl = model.roomUrl;
    self.roomType = model.type;
    self.roomName = model.name;
//    self.bagMoney = model.money;
    
    //刷新个人记录
    [self reloadPeopleRecord];
}

#pragma mark - 显示设置雷点页面
-(void)showInputView{
    _inputRayPointStr = nil;
    [self.sendSingleView setHidden:NO];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(reloadHomePeopleNumData) name:mainNoti_HX_reloadGroupNum_home object:nil];
    
    _homeListModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:_homeListModel.huanxinGroupId]];
    
//    WS(weakSelf)
//    dispatch_async(dispatch_get_global_queue(0, 0), ^{
//        EMError *error = nil;
//        weakSelf.contactsSource = [[EMClient sharedClient].contactManager getContactsFromServerWithError:&error];
//
//    });
}


#pragma mark - 保存群内--用户数据
-(void)saveGroupPeopleMsg{
    return;
    //调用:
    EMError *error1 = nil;
    EMChatroom *group = [[EMClient sharedClient].roomManager getChatroomSpecificationFromServerWithId:self.roomId error:&error1];
    
    if (!error1) {
        NSLog(@"-------%@",group.owner);
        
        [MyAPI AppgetNickNamesWithNames:group.owner WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"0" : @"1";
            NSString *message = retmodel.retMsg;
            NSLog(@"---------%@",dic);
            
            if ([result isEqualToString:@"0"]){
                NSArray <ZCZPeopleHXModel *> *peopleMsgArr = [ZCZPeopleHXModel mj_objectArrayWithKeyValuesArray:retmodel.retData];
                [peopleMsgArr enumerateObjectsUsingBlock:^(ZCZPeopleHXModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    @autoreleasepool{
                        ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:obj];
                        [MyTool savePeopleMsg:model AndHomeId:model.userid];
                    }
                }];
            }else{
                
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            
        }];
    }
    
    EMError *error2 = nil;
//    EMCursorResult* result = [[EMClient sharedClient].groupManager getGroupMemberListFromServerWithId:self.roomId cursor:nil pageSize:500 error:&error2];
    EMCursorResult* result=[[EMClient sharedClient].roomManager getChatroomMemberListFromServerWithId:self.roomId cursor:nil pageSize:500 error:&error2];
    if (!error2) {
        NSLog(@"-------%@",result.list);
        
       
        if ([MyTool isObjectNULL:result.list] || (![result.list isKindOfClass:[NSArray class]])) {
            
        }else{
             NSArray *idsArr = [NSArray arrayWithArray:result.list];
            if (idsArr.count == 0) {
                return;
            }
            NSString *ids = nil;
            for (int i = 0; i<idsArr.count; i++) {
                if (i == 0) {
                    ids = idsArr[0];
                }else{
                    ids = [NSString stringWithFormat:@"%@,%@",ids,idsArr[i]];
                }
            }
            [MyAPI AppgetNickNamesWithNames:ids WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                NSDictionary *dic = (NSDictionary *)json;
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                NSString *result = retmodel.retSuccess ? @"0" : @"1";
                NSString *message = retmodel.retMsg;
                NSLog(@"---------%@",dic);
                
                if ([result isEqualToString:@"0"]){
                    NSArray <ZCZPeopleHXModel *> *peopleMsgArr = [ZCZPeopleHXModel mj_objectArrayWithKeyValuesArray:retmodel.retData];
                    [peopleMsgArr enumerateObjectsUsingBlock:^(ZCZPeopleHXModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        @autoreleasepool{
                            ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:obj];
                            [MyTool savePeopleMsg:model AndHomeId:model.userid];
                        }
            
                    }];
                }else{
                    
                    [MBProgressHUD showError:message];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                
            }];
        }
    }
}

-   (void)updateMoney:(NSNotification*)noti
{
    [self raloadUserModel];
}

-   (void)geren
{
    ChatDetailViewController *vc = [[ChatDetailViewController alloc] init];;
    vc.text = self.title;
    vc.roomId = self.homeListModel.id;
    vc.groupId=self.roomId;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc]
                                   initWithTitle:@"返回"
                                   style:UIBarButtonItemStylePlain target:nil action:nil];
    [self.navigationItem setBackBarButtonItem:backButton];
    
    UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
    rightBtn.image=[UIImage imageNamed:@"gerenxinx"];
    rightBtn.target = self;
    rightBtn.action = @selector(geren);
    self.navigationItem.rightBarButtonItem = rightBtn;
    
    NSDate *date = [NSDate date];
    NSDateFormatter *dateformatter = [[NSDateFormatter alloc] init];
    [dateformatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    _enterHomeTimeStr = [dateformatter stringFromDate:date];
    NSLog(@"%@",_enterHomeTimeStr);

    _isEnableSendRed = YES;
    
    NSBundle *bundle = [NSBundle mainBundle];
    NSString *urlString = [bundle pathForResource:@"kai" ofType:@"mp3"];
    /* 初始化url */
    NSURL *url = [[NSURL alloc] initFileURLWithPath:urlString];
    /* 初始化音频文件 */
    self.player = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:nil];
    /* 加载缓冲 */
    [self.player prepareToPlay];
    
    //保存群内--用户数据
    WS(weakSelf)
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
           [weakSelf saveGroupPeopleMsg];
    });
 
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    
    _sendSingleView = [[SendSingleView alloc] shareInstance:state_CL];
    _sendSingleView.sendSingleViewBlock = ^(NSInteger selectIndex,NSString *oneRowStr,NSString *twoRowStr){
        NSLog(@"=====%ld",(long)selectIndex);
        weakSelf.inputRayPointStr = nil;
        [weakSelf.view endEditing:YES];
        if (selectIndex == 0) {
            [weakSelf.sendSingleView setHidden:YES];
        }else if (selectIndex == 1){
            if ([MyTool isNULL:oneRowStr]) {
                [KVNProgress showErrorWithStatus:@"请输入金额"];
                return ;
            }else if ([MyTool isNULL:twoRowStr]) {
                [KVNProgress showErrorWithStatus:@"请输入雷点"];
                 return ;
            }else if([oneRowStr rangeOfString:@"."].length>0)
            {
               [KVNProgress showErrorWithStatus:@"金额不能为小数"];
                return ;
            }else if([twoRowStr rangeOfString:@"."].length>0)
            {
                [KVNProgress showErrorWithStatus:@"雷点不能为小数"];
                return ;
            }else{
                [weakSelf.sendSingleView setHidden:YES];
                weakSelf.inputMoneyStr = oneRowStr;
                weakSelf.inputRayPointStr = twoRowStr;
                
                //需要支付密码
                [weakSelf showPsdView:homeName_CL];
            }
        }
    };
    
    [self.view addSubview:_sendSingleView];
    [_sendSingleView setHidden:YES];
    
    //刷新房间数据
    [self reloadHomeMsgData];

//    [self createMoneyView];

    [[NSNotificationCenter defaultCenter] removeObserver:self];

    
    [self configUI];
    [self loadData];
 
    weakSelf.delegate = weakSelf;
    weakSelf.dataSource = weakSelf;
    // 底部控件传值
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    //续费的通知事件
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notClick:) name:@"newtime1" object:nil];
    
    //刷新个人记录

//
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(manNum) name:@"manNum" object:nil];
    //发不惩罚红包的通知事件
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newAction5) name:@"newMoney" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newAction3:) name:@"setroomname" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newAction4:) name:@"notice" object:nil];
 
    NSString *newPeople = [NSString stringWithFormat:@"%@newPeople",self.roomId];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(newPeople) name:newPeople object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(ModifyName) name:@"rename" object:nil];
    //接龙房间的修改通知
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(ChangeRoomInfo1:) name:@"ChangeRoomInfo1" object:nil];
    //修改踩雷红包的通知
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(ChangeRoomInfo2:) name:@"ChangeRoomInfo2" object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateMoney:) name:@"updateMoney" object:nil];
    
    [self loadData1];
    
}

-   (void)update
{
    [self showPsdView:homeName_CL];
}

-(void)ModifyName{
    [self loadData1];
}

//房间详情返回时候的通知房间人数的
-(void)manNum{
//    __weak typeof(self) weakSelf = self;
//    [[EMClient sharedClient].groupManager getGroupSpecificationFromServerWithId:self.chatgroup.groupId completion:^(EMGroup *aGroup, EMError *aError) {
//        weakSelf.title =aGroup.subject;
//         weakSelf.title = [NSString stringWithFormat:@"%@(%@)",weakSelf.homeListModel.name,weakSelf.homeListModel.roomUserNum];
    
//        UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
//        rightBtn.title = [NSString stringWithFormat:@"%ld人",aGroup.occupantsCount];
//        self.navigationItem.rightBarButtonItem = rightBtn;
//    }];
}

//接龙房间信息的修改通知
-(void)ChangeRoomInfo1:(NSNotification *)not{
    NSDictionary *dic =  not.object;
    self.roomName = dic[@"roomName"];
    self.bagAcount = dic[@"bagAmount"];
    self.bagMoney = dic[@"money"];
    self.num = dic[@"punishmentRank"];
    self.puishMoney = dic[@"punishmentMoney"];
    self.timeLabel.text = dic[@"time"];
    self.titleName =  self.roomName;
    [ self fetchChatroomInfo];
}
-(void)reloadHomePeopleNumData{
    
    dispatch_async(dispatch_get_main_queue(), ^{
         [ self fetchChatroomInfo];
    });
  
}
//踩雷房间信息的修改通知
-(void)ChangeRoomInfo2:(NSNotification *)not{
    NSDictionary *dic =  not.object;
    self.roomName = dic[@"roomName"];
    self.bagAcount = dic[@"bagAmount"];
    self.bagMoney = dic[@"money"];
    self.num = dic[@"punishmentRank"];
    self.timeLabel.text = dic[@"time"];
    self.titleName =  self.roomName;
    self.multiple = dic[@"multiple"];
    [self fetchChatroomInfo];
}
//房间人员发送变化
-(void)newPeople{
    [self fetchChatroomInfo];
}
//续费通知事件
-(void)notClick:(NSNotification *)not{
    NSMutableString *time1 = [NSMutableString stringWithFormat:@"%@", self.timeLabel.text];
    NSRange r1 = [time1 rangeOfString:@"还剩:"];
    [time1 deleteCharactersInRange:r1];
    int s122 = time1.intValue;
    NSString *time3 = not.object[@"time"];
    int s123 = time3.intValue;
    int s124 = self.time.intValue;
    self.time = [NSString stringWithFormat:@"%d",s123+s124];
    self.timeLabel.text = [NSString stringWithFormat:@"还剩:%d分钟",s122+s123];
    self.timeLabel.textAlignment = NSTextAlignmentRight;
   float wid  = [MyTool widthForString:self.timeLabel.text fontSize:15 andHeight:40];
//    [self.viewRight mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.topView.mas_bottom).offset(5);
//        make.right.equalTo(self.view).offset(0);
//        make.height.mas_equalTo(40);
//        make.width.mas_equalTo(wid);
//    }];
}
//添加好友的点击事件
-(void)newAction1{
     [ self fetchChatroomInfo];
}
-(void)newAction5{
    [ self loadData];
}
-(void)newAction3:(NSNotification *)not{
    self.titleName = not.userInfo[@"value"];
    [ self fetchChatroomInfo];
}
-(void)newAction4:(NSNotification *)not{
    self.notices = not.userInfo[@"value"];
   
}

//删除好有的通知事件
-(void)newAction2{
   [self fetchChatroomInfo];
}
-(void)newAction2:(NSNotification*)not{
    self.titleName = not.userInfo[@"value"];
    [self fetchChatroomInfo];
}
#pragma mark - 加载金币数
-(void)loadData{
//    self.label1.text = [NSString stringWithFormat:@"余额 :%.2f%@",dAppManager.currentUser.money,moneyStr_normal];
}


#pragma mark - 通知判断是否 刷新个人盈亏
//-(void)noti_reloadPeopleRecord:(NSNotification *)noti{
//
//    NSLog(@"--------noti = %@",noti);
//    //刷新用户数据
//    [self raloadUserModel];
//
//
//    NSDictionary *userInfo = [NSDictionary dictionaryWithDictionary:noti.userInfo];
//
//    NSString *msgType = [NSString stringWithFormat:@"%@",[userInfo objectForKey:@"msgType"]];
//
//    if ([msgType isEqualToString:HX_redMsg_returngo]){
//        EMError *error1 = nil;
//        EMGroup *group = [[EMClient sharedClient].groupManager getGroupSpecificationFromServerWithId:self.roomId error:&error1];
//        if (!error1) {
//            NSLog(@"-------%@",group.owner);
//            //红包被打回，不是群主，不用刷新数据
//            if(![group.owner isEqualToString:self.homeListModel.userId]){
//                return;
//            }
//        }
//    }
//    //刷新个人盈亏
//    [self reloadPeopleRecord];
//}

#pragma mark - 刷新个人盈亏
-(void)reloadPeopleRecord{
    return;
       __weak typeof(self) weakSelf = self;
    [MyAPI AppPeopleIncomeWithObjectTypeStr:nil withYears:_enterHomeTimeStr withRoomId:self.homeListModel.huanxinGroupId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        //        msg = "\U6210\U529f";
        //        obj = "-56.62";
        //        result = 0;
        
        if ([result isEqualToString:@"0"]){
            //            NSDictionary *obj = [NSDictionary dictionaryWithDictionary:retmodel.retData];
            NSString *obj = [NSString stringWithFormat:@"%@",retmodel.retData];
            NSString *goldString = [NSString stringWithFormat:@"%.2lf",[obj doubleValue]];
            weakSelf.label2.text = [NSString stringWithFormat:@"盈亏 :%@%@",goldString,moneyStr_normal];
            
            
        }else{
            
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        
    }];
}

#pragma mark - 加载房间信息
-(void)loadData1{
    __weak typeof(self) weakSelf = self;
    [MyAPI AppGetRoomInfoWithRoomId:self.roomId WithType:self.roomType WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        
        DHResultModel * retmodel = [ZCZHomeListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            weakSelf.homeListModel = retmodel.retData;
            
            weakSelf.chatBarMoreView.caileiArray = weakSelf.homeListModel.roomLeiList;
        
            weakSelf.titleName = weakSelf.homeListModel.name;
            weakSelf.title = [NSString stringWithFormat:@"%@(%@)",weakSelf.homeListModel.name,weakSelf.homeListModel.roomUserNum];
            
            weakSelf.roomMasterName =weakSelf.homeListModel.userName ? weakSelf.homeListModel.userName : @"";;
            //            weakSelf.addTimzre = model.createTime;
            weakSelf.roomHeadUrl = weakSelf.homeListModel.roomUrl;
            weakSelf.roomType = weakSelf.homeListModel.type;
            weakSelf.roomName = weakSelf.homeListModel.name;
            //            weakSelf.bagMoney = model.money;
            
            [[NSNotificationCenter defaultCenter] postNotificationName:@"roomMaster_ChatTool" object:nil userInfo:@{@"value":weakSelf.roomMasterName,@"value1":weakSelf.roomType}];
            [[NSNotificationCenter defaultCenter] postNotificationName:@"roomMaster" object:nil userInfo:@{@"value":weakSelf.roomMasterName,@"value1":weakSelf.roomType}];
            
            [MyTool saveHomeMsg:weakSelf.homeListModel AndHomeId:weakSelf.roomId];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        
    }];
}

#pragma mark - 群公告详情入口
- (void)openPlatformNoticeDetail {
    NSDictionary *dict = self.platformNoticeDict;
    if (!dict) {
        return;
    }
    NSString *content = [NSString stringWithFormat:@"%@", dict[@"noticeContent"] ?: @""];
    if (content.length == 0 || [content isEqualToString:@"(null)"]) {
        return;
    }
    CWPlatformNoticeDetailVC *detail = [[CWPlatformNoticeDetailVC alloc] init];
    detail.noticeTitle = [NSString stringWithFormat:@"%@", dict[@"noticeTitle"] ?: @"群公告"];
    detail.noticeContent = content;
    if (self.navigationController) {
        [self.navigationController pushViewController:detail animated:YES];
    } else {
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:detail];
        [self presentViewController:nav animated:YES completion:nil];
    }
}

-(void)configUI{
    self.tableView.backgroundColor = [UIColor colorWithRed:235/255.0 green:235/255.0 blue:235/255.0 alpha:1.0];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(keyBoardHidden1:)];
    [self.view addGestureRecognizer:tap];
     self.showRefreshHeader = YES;
   
     NSString *username = [MyTool GetInfoWith:@"username"];
    // 群成员
    UIButton *addButton1 = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 30, 20)];
    [addButton1 setImage:[UIImage imageNamed:@"icon-11"] forState:UIControlStateNormal];
    [addButton1 addTarget:self action:@selector(addFriendAction1) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *addFriendItem1 = [[UIBarButtonItem alloc] initWithCustomView:addButton1];
    if ([self.roomMasterName isEqualToString:username]) {
        UIButton *addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 18, 18)];
        [addButton setImage:[UIImage imageNamed:@"icon-23"] forState:UIControlStateNormal];
        [addButton addTarget:self action:@selector(addFriendAction) forControlEvents:UIControlEventTouchUpInside];
        UIBarButtonItem *addFriendItem = [[UIBarButtonItem alloc] initWithCustomView:addButton];
        self.navigationItem.rightBarButtonItems = @[addFriendItem1, addFriendItem];
    } else {
        self.navigationItem.rightBarButtonItems = @[addFriendItem1];
    }
   //余额金币数
    self.topView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, 40)];
    self.topView.backgroundColor = RGBA(218, 216, 179, 1);
    self.topView.alpha=0.7;
    [self.view addSubview:self.topView];
//    self.label1 = [[UILabel alloc]initWithFrame:CGRectMake(10, 0, kScreen_Width-20, 40)];
//    self.label1.font = [MyTool FONT:15];
//    self.label1.textColor = DH_UIColorFromRGB(0x666666);
//    [self.topView addSubview:self.label1];
    
    UIImageView* lbView=[[UIImageView alloc] initWithFrame:CGRectMake(13, 14, 14, 12)];
    lbView.image=[UIImage imageNamed:@"laba"];
    lbView.contentMode=UIViewContentModeScaleAspectFit;
    [self.topView addSubview:lbView];
    
    [MyAPI AppPlatformNoticeListDataWithPage:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            if (retmodel.retData) {
                DHObjectListModel * obj = retmodel.retData;
                NSDictionary* dict=[obj.list firstObject];
                if (dict) {
                    self.platformNoticeDict = dict;
                    NSString *noticeTitle = [NSString stringWithFormat:@"%@", dict[@"noticeTitle"]];
                    if (noticeTitle.length == 0 || [noticeTitle isEqualToString:@"(null)"]) {
                        noticeTitle = @"群公告";
                    }
                    self.vMarqueeBarView = [VMarqueeBar marqueeBarWithFrame:CGRectMake(40, 7, SCREEN_WIDTH-50, 27) title:[NSString stringWithFormat:@"%@（点击查看）", noticeTitle]];
                    self.vMarqueeBarView.backgroundColor = [UIColor clearColor];
                    self.vMarqueeBarView.tintColor = DH_UIColorFromRGB(0xff482d);
                    self.vMarqueeBarView.userInteractionEnabled = YES;
                    UITapGestureRecognizer *noticeTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openPlatformNoticeDetail)];
                    [self.vMarqueeBarView addGestureRecognizer:noticeTap];
                    [self.topView addSubview:self.vMarqueeBarView];
                }
            }
        }
    } WithFailure:nil];
    
    self.tableView.frame = CGRectMake(0, topViewHeight, self.view.width, SCREEN_HEIGHT -topViewHeight-46-SCREEN_TabBarFootHeight);
    
   [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUnreadMessageCount" object:nil];

    self.title = self.titleName;
    
//    UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
//    rightBtn.title = [NSString stringWithFormat:@"%ld人",self.chatgroup.occupantsCount];
//    self.navigationItem.rightBarButtonItem = rightBtn;
}


#pragma mark 修改声音
-(void)messagesDidReceive:(NSArray *)aMessages{
    EMMessage *msg = aMessages[aMessages.count-1];
    
    NSString *username = [MyTool GetInfoWith:@"username"];
    if ([[msg.ext objectForKey:@"msgType"] isEqualToString:@"adduser"]) {
        NSString *newPeople = [NSString stringWithFormat:@"%@newPeople",self.roomId];
        //房间人数发送变换
        [[NSNotificationCenter defaultCenter]postNotificationName:newPeople object:nil];
        
        [[NSNotificationCenter defaultCenter]postNotificationName:mainNoti_HX_reloadGroupNum_detail object:nil];
        
    }
    //房间名称
    if ([[msg.ext objectForKey:@"msgType"] isEqualToString:@"rename"]) {
        //房间名称
        [[NSNotificationCenter defaultCenter]postNotificationName:@"rename" object:nil];
    }
    if ([msg.ext[@"msgType"] isEqualToString:HX_redMsg_rab]) {
        if (![username isEqualToString:msg.ext[@"loginName"]] && ![username isEqualToString:msg.ext[@"sendLoginName"]]) {
            [self savePushOptionsWithIsPush:NO];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"Off" object:nil];
        }else{
            [self savePushOptionsWithIsPush:YES];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"On" object:nil];
        }
    }else{
        [self savePushOptionsWithIsPush:YES];
        [[NSNotificationCenter defaultCenter]postNotificationName:@"On" object:nil];
    }
}

//推送设置
- (void)savePushOptionsWithIsPush:(BOOL)ctr{

}
//房间定时器
-(void)timeOver{
    if (self.num1 > 0) {
        self.num1 -= 1;
        if (self.num1 == 0) {
            int timeOfInt = self.time.intValue - 1;
            self.time = [NSString stringWithFormat:@"%d",timeOfInt];
            self.timeLabel.text = [NSString stringWithFormat:@"还剩:%@分钟",self.time];
            [MyTool SetInfoWith:[NSString stringWithFormat:@"%@time",self.roomId] AndValue:self.time];
            
            self.num1 = 60;
        }

    }
    
}

- (void)fetchGroupInfo
{
  
}



- (void)fetchChatroomInfo
{
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^(){
        EMError *error = nil;
        
//        NSLog(@"-----------weakSelf.chatgroup = %@ weakSelf.chatgroup.groupId = %@",weakSelf.chatgroup,weakSelf.chatgroup.groupId);
        
        
//        EMGroup *group = [[EMClient sharedClient].groupManager getGroupSpecificationFromServerWithId:weakSelf.chatgroup.groupId error:&error];
        EMChatroom* group=[[EMClient sharedClient].roomManager getChatroomSpecificationFromServerWithId:weakSelf.chatgroup.chatroomId error:&error];
        if (!error) {
            weakSelf.chatgroup = group;
            EMConversation *conversation = [[EMClient sharedClient].chatManager getConversation:group.chatroomId type:EMConversationTypeChatRoom createIfNotExist:YES];
            if ([group.chatroomId isEqualToString:conversation.conversationId]) {
                NSMutableDictionary *ext = [NSMutableDictionary dictionaryWithDictionary:conversation.ext];
                
                NSLog(@"------group.groupId = %@",group.chatroomId);
                [ext setObject:group.chatroomId forKey:@"subject"];
//                [ext setObject:[NSNumber numberWithBool:group.isPublic] forKey:@"isPublic"];
                
                conversation.ext = ext;
            }
  
                [weakSelf reloadDataSource];
        
        }
        else{

//            [weakSelf showHint:NSLocalizedString(@"group.fetchInfoFail", @"failed to get the group details, please try again later")];
//            [weakSelf hideHud];
        }
    });

    [self reloadDataSource];
}

- (void)reloadDataSource
{
   
//    self.title =self.titleName;
    
//    UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
//    rightBtn.title = [NSString stringWithFormat:@"%ld人",self.chatgroup.occupantsCount];
//    self.navigationItem.rightBarButtonItem = rightBtn;

}

//房间设置
-(void)addFriendAction{
    [self createRoom];
}
//加载续费视图
-(void)createRoom{
    [self.view addSubview:self.gragView];
    
    [self.view bringSubviewToFront:self.createRoomView];
    [UIView animateWithDuration:0.2 animations:^{
        self.createRoomView.y = SHeight*0.21739;
    }];
    self.createRoomView.tf1.text = self.roomName;
    self.createRoomView.tf2.text = self.bagAcount;
    self.createRoomView.tf3.text = self.bagMoney;
    self.createRoomView.tf4.text = self.num;
    int f1 = (int)(self.puishMoney.floatValue*100);
    self.createRoomView.tf5.text = [NSString stringWithFormat:@"%d",f1];;
    self.createRoomView.tf6.text = [NSString stringWithFormat:@"还剩:%@分钟",self.time];
    self.createRoomView.tf6.textColor = [UIColor lightGrayColor];
    [self.createRoomView.tf6 setEnabled:NO];
    self.createRoomView.tf7.text = self.roomPd;
    self.createRoomView.tf7.textColor = [UIColor lightGrayColor];
    [self.createRoomView.tf7 setEnabled:NO];
}
-(void)createRoomClick1:(UIButton *)btn{
    if (btn.tag == 100) {
        [self.view endEditing:YES];
        [self.gragView removeFromSuperview];
        [self.createRoomView removeFromSuperview];
        self.createRoomView = nil;
    }else if (btn.tag == 102){
        continueTimeVC *vc = [continueTimeVC new];
        vc.roomId = self.roomId;
        [self.navigationController pushViewController:vc animated:YES];
    }else{
        __weak typeof(self) weakself = self;
         [self showHudInView:self.view hint:@"正在修改"];
         [MyAPI AppChageRoomInfoWithName:self.createRoomView.tf1.text WithbagAmount:self.createRoomView.tf2.text WithMoney:self.createRoomView.tf3.text WithPunishmentRank:self.createRoomView.tf4.text WithPunishmentMoney:self.createRoomView.tf5.text WithRoomPwd:self.createRoomView.tf7.text WithCardNum:@"" WithRoomId:self.roomId WithNotice:@"" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
             [self hideHud];
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [weakself.view endEditing:YES];
                [weakself.gragView removeFromSuperview];
                [weakself.createRoomView removeFromSuperview];
                weakself.roomName = weakself.createRoomView.tf1.text;
                weakself.title =weakself.titleName;
                
//                UIBarButtonItem * rightBtn = [[UIBarButtonItem alloc]init];
//                rightBtn.title = [NSString stringWithFormat:@"%ld人",weakself.chatgroup.occupantsCount];
//                self.navigationItem.rightBarButtonItem = rightBtn;
                [[NSNotificationCenter defaultCenter]postNotificationName:@"ChangeRoomInfo" object:nil];
                weakself.createRoomView = nil;

            }else{
                [MBProgressHUD showError:retmodel.retMsg];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
             [weakself hideHud];
             [MBProgressHUD showError:@"连接超时"];
        }];
    }
}
//房间人员
-(void)addFriendAction1{
    UIBarButtonItem *barButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"返回" style:UIBarButtonItemStyleDone target:nil action:nil];
    self.navigationItem.backBarButtonItem = barButtonItem;
    RoomDetailVC *vc = [[RoomDetailVC alloc] initWithGroupId:self.conversation.conversationId];;
    vc.isChatroom = (self.conversation.type == EMConversationTypeChatRoom);
    
    vc.titleName = self.titleName;
    
    
    vc.roomMasterName = self.roomMasterName;
    vc.chatroomId = self.roomId;
    vc.addTime = self.addTime;
    vc.notices = self.notices;
    vc.roomHeadUrl = self.roomHeadUrl;
    vc.roomId = self.homeListModel.roomNumber.length > 0 ? self.homeListModel.roomNumber : self.homeListModel.id;
    vc.roomType = self.roomType;
    vc.roomPd = self.roomPd;
    vc.multiple = self.multiple;
    vc.bagAcount = self.bagAcount;
    vc.bagMoney = self.bagMoney;
    
    
    [self.navigationController pushViewController:vc animated:YES];
//    ChatGroupDetailViewController *detailController = [[ChatGroupDetailViewController alloc] initWithGroupId:self.conversation.conversationId];
//    [self.navigationController pushViewController:detailController animated:YES];

}

#pragma mark - 抢红包---页面
-(void)RabRedPackage{
    __weak typeof(self) weakself = self;
    [self.chatToolbar endEditing:YES];
    //self.tableView.frame = CGRectMake(0,  0 , self.view.width, SCREEN_HEIGHT-66-SCREEN_NavigationBarHeight);
    if (self.conversation.type == EMConversationTypeChatRoom) {
        self.tableView.frame = CGRectMake(0, topViewHeight, self.view.width, self.view.height-46-topViewHeight-SCREEN_TabBarFootHeight);
    }else{
        self.tableView.frame = CGRectMake(0, 0, self.view.width, self.view.height-46-SCREEN_TabBarFootHeight);
    }
    [self.view addSubview:self.gragView];
    [self.gragView addSubview:self.redPackageView];
    CGFloat rpWidth = SWidth * 0.76f;
    CGFloat rpHeight = rpWidth * 868.0f / 650.0f;
    CGFloat rpMaxHeight = SHeight * 0.62f;
    if (rpHeight > rpMaxHeight) {
        rpHeight = rpMaxHeight;
        rpWidth = rpHeight * 650.0f / 868.0f;
    }
    [self.redPackageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.gragView);
        make.width.mas_equalTo(rpWidth);
        make.height.mas_equalTo(rpHeight);
    }];
    //红包上面取消视图
       UIImageView *img1 = [[UIImageView alloc]init];
    img1.image = [UIImage imageNamed:@"111111(1)"];
    [self.redPackageView addSubview:img1];
    
    [img1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(weakself.redPackageView).offset(0);
        make.left.bottom.equalTo(weakself.redPackageView);
        make.right.equalTo(weakself.redPackageView).offset(0);
        
    }];
    UIButton *btn1 = [[UIButton alloc]init];

    [btn1 addTarget:self action:@selector(action1) forControlEvents:UIControlEventTouchUpInside];
    [self.redPackageView addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(weakself.redPackageView);
        make.height.width.mas_equalTo(60);
    }];
      UIView *view1 = [[UIView alloc]init];
    [self.redPackageView addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(weakself.redPackageView).offset(rpHeight*0.557);
        make.centerX.equalTo(weakself.redPackageView);
        make.width.height.mas_equalTo(rpHeight*0.2308);
    }];

    //红包上面的开
    UIImageView *img2 = [[UIImageView alloc]init];
    img2.image = [UIImage imageNamed:@"111开"];
     [view1 addSubview:img2];
    self.zhuan = img2;
    [img2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(weakself.redPackageView).offset(rpHeight*0.557);
        make.centerX.equalTo(weakself.redPackageView);
        make.width.height.mas_equalTo(rpHeight*0.2308);
    }];
    //头像
    UIImageView *headImg = [[UIImageView alloc]init];
    NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,@"/uploadImg/hb1.png"]];
    [headImg sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
     [self.redPackageView addSubview:headImg];
    self.headIcon = headImg;
    [headImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(weakself.redPackageView).offset(rpHeight*0.0923);
         make.centerX.equalTo(weakself.redPackageView);
         make.width.height.mas_equalTo(rpHeight*0.1154);
    }];
    headImg.layer.cornerRadius = 5;
    headImg.layer.masksToBounds = YES;
    //昵称
    UILabel *label1 = [[UILabel alloc]init];
    
    if ([_homeListModel.type isEqualToString:homeType_DZ]) {
        label1.text = homeName_DZ;
    }else{
        label1.text = homeName_CL;
    }
    
    label1.font = [MyTool FONT:17];
    label1.numberOfLines = 1;
    label1.adjustsFontSizeToFitWidth = YES;
    label1.minimumScaleFactor = 0.6f;
    label1.lineBreakMode = NSLineBreakByTruncatingTail;
    label1.textColor  =[UIColor colorWithRed:255/255.0 green:226/255.0 blue:177/255.0 alpha:1.0];
    self.nickNameLabel = label1;
    [self.redPackageView addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
         make.top.equalTo(headImg.mas_bottom).offset(rpHeight*0.0231);
        make.centerX.equalTo(weakself.redPackageView);
        make.width.mas_lessThanOrEqualTo(self.redPackageView.mas_width).offset(-32);
        
    }];
    //
    UILabel *label2 = [[UILabel alloc]init];
    label2.text = @"发了一个红包哦，金额随机";
    label2.font = [MyTool FONT:13];
    label2.numberOfLines = 1;
    label2.adjustsFontSizeToFitWidth = YES;
    label2.minimumScaleFactor = 0.6f;
    label2.lineBreakMode = NSLineBreakByTruncatingTail;
    label2.textColor  =[UIColor colorWithRed:255/255.0 green:226/255.0 blue:177/255.0 alpha:1.0];
    [self.redPackageView addSubview:label2];
    [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(rpHeight*0.0231);
        make.centerX.equalTo(weakself.redPackageView);
        make.width.mas_lessThanOrEqualTo(self.redPackageView.mas_width).offset(-32);
        
    }];
    UILabel *label3 = [[UILabel alloc]init];
    label3.text = @"恭喜发财，大吉大利";
    self.msgLabel = label3;
    label3.textAlignment = NSTextAlignmentCenter;
    label3.font = [MyTool FONT:20];
    label3.numberOfLines = 2;
    label3.adjustsFontSizeToFitWidth = YES;
    label3.minimumScaleFactor = 0.65f;
    label3.lineBreakMode = NSLineBreakByWordWrapping;
    label3.textColor  =[UIColor colorWithRed:255/255.0 green:226/255.0 blue:177/255.0 alpha:1.0];
    [self.redPackageView addSubview:label3];
    [label3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label2.mas_bottom).offset(rpHeight*0.0807);
        make.left.equalTo(weakself.redPackageView).offset(10);
        make.right.equalTo(weakself.redPackageView).offset(-10);
        
    }];
    //抢红包视图上面的点击事件
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 addTarget:self action:@selector(RabRPAction) forControlEvents:UIControlEventTouchUpInside];
    [self.redPackageView addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(weakself.redPackageView).offset(rpHeight*0.4615);
        make.centerX.equalTo(weakself.redPackageView);
        make.width.height.mas_equalTo(rpHeight*0.3846);
        
    }];
    self.kaiBtn = btn2;
    UILabel *label4 = [[UILabel alloc]init];
    label4.text = @"";
    label4.textAlignment = NSTextAlignmentCenter;
    label4.textColor = [UIColor colorWithRed:255/255.0 green:226/255.0 blue:177/255.0 alpha:1.0];

    [self.redPackageView addSubview:label4];
    self.redDetaiLabel  = label4;
    
    [label4 mas_makeConstraints:^(MASConstraintMaker *make) {
        NSLog(@"%f",rpHeight*0.0692);
        make.bottom.equalTo(weakself.redPackageView.mas_bottom).offset(-rpHeight*0.0692);
        make.centerX.equalTo(weakself.redPackageView);
        make.width.mas_equalTo(weakself.redPackageView.mas_width);
    }];
    UIButton *btn3 = [[UIButton alloc]init];
    [btn3 addTarget:self action:@selector(lookDetail) forControlEvents:UIControlEventTouchUpInside];
    [self.redPackageView addSubview:btn3];
    self.btn3 = btn3;
    [self.btn3 setEnabled:NO];
    [btn3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(weakself.redPackageView.mas_bottom).offset(-rpHeight*0.0692);
        make.centerX.equalTo(weakself.redPackageView);
        make.height.mas_equalTo(rpHeight*0.1138);
        make.width.mas_equalTo(weakself.redPackageView.mas_width);
    }];

}


#pragma mark - 跳入-------红包详情页
-(void)lookDetail{
    NSLog(@"%@",self.model.message.ext);
    ZCZHXRedMsgModel *redMsgModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:self.model.message.ext];

    //隐藏红包页面
    [self action1];
    
    RedPackageDetail *vc = [RedPackageDetail new];

    vc.redMsgModel = redMsgModel;
    vc.homeListModel = _homeListModel;
    
    
    vc.redPackageId = redMsgModel.redpacketid;
    vc.roomType = _homeListModel.type;
//    vc.name =name;
    vc.type = redMsgModel.msgType;
    vc.redPackageMaster  = redMsgModel.nickname;
    vc.isLoadData = YES;
    vc.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:vc animated:YES completion:nil];
    
    [self raloadUserModel];
}

#pragma mark - 红包界面上的取消视图
-(void)action1{
    [self.gragView removeFromSuperview];
    self.gragView = nil;
    self.redPackageView = nil;
    [self.chatToolbar endEditing:YES];
}
#pragma mark - 红包界面上的抢红包点击事件---抢红包了-------开抢
//红包界面上的抢红包
-(void)RabRPAction{
    
    [self.player play];
    
    CABasicAnimation* rotationAnimation;
    rotationAnimation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.y"];
    rotationAnimation.toValue = [NSNumber numberWithFloat: M_PI * 2.0 ];
    rotationAnimation.duration = 0.5;
    rotationAnimation.cumulative = YES;
    rotationAnimation.repeatCount = MAXFLOAT;
    self.zhuan.image = [UIImage imageNamed:@"22开(1)@2x"];
    [self.zhuan.layer addAnimation:rotationAnimation forKey:@"rotationAnimation"];
    [self.kaiBtn setEnabled:NO];
      __weak typeof(self) weakself = self;
    if([self.msgType isEqualToString:HX_redMsg]){
        [MyAPI AppRabRedPackagerWithRedBagId:self.redpacketid WithloginName:nil WithType:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [weakself lookDetail];
            }else{
                [weakself action1];
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [weakself action1];
            [SVProgressHUD showErrorWithStatus:@"连接超时"];
        }];
    }
}


#pragma mark - 点击自己抢自己的红包
-(void)transferValue:(id<IMessageModel>)value{

    self.msgType = value.message.ext[@"msgType"];
    self.redModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:value.message.ext];
          NSLog(@"-------value.message.ext = %@",value.message.ext);
    
    self.model = value;
 
    
    if([value.message.ext[@"msgType"] isEqualToString:HX_redMsg]){
        
        NSLog(@"-------value.message.ext = %@",value.message.ext);
        
        _redMsgModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:value.message.ext];
        
        NSString *redPacketId = value.message.ext[@"redpacketid"];
        self.redpacketid = redPacketId;
        
        [self checkRedStatusWithRedPacketId:redPacketId];
    }
}


#pragma mark - 打开红包后或者打开红包----检查红包状态
-(void)checkRedStatusWithRedPacketId:(NSString *)redPacketId{
    WS(weakself)
    [MyAPI AppRabFilterWithRedBagId:redPacketId WithloginName:nil WithType:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        
        if (retmodel.retSuccess) {
            NSInteger redStatus = [retmodel.retData integerValue];
//            switch (redStatus) {
//                case ES_red_returned:
//                {//红包过期退回
//                    [weakself RabRedPackage];
//                    //                        weakself.nickNameLabel.text = model.name;
//                    weakself.msgLabel.text = @"红包过期";
//                    weakself.redDetaiLabel.text = @"";
//                    [weakself.btn3 setEnabled:NO];
//                    [weakself.zhuan removeFromSuperview];
//                    [weakself.kaiBtn setEnabled:NO];
//                    [weakself.btn3 setHidden:YES];
//                    [weakself.redDetaiLabel setHidden:YES];
//                    //                    if ([self.userModel.id isEqualToString:_redMsgModel.id]) {
//                    //                        weakself.redDetaiLabel.text = @"查看领取详情>";
//                    //                        [weakself.btn3 setEnabled:YES];
//                    //                    }
//
//                }
//                    break;
//                case ES_red_beOverdue:{//红包过期
//                    [weakself RabRedPackage];
//                    weakself.msgLabel.text = @"红包过期";
//                    weakself.redDetaiLabel.text = @"";
//                    [weakself.btn3 setEnabled:NO];
//                    [weakself.zhuan removeFromSuperview];
//                    [weakself.kaiBtn setEnabled:NO];
//                    [weakself.btn3 setHidden:YES];
//                    [weakself.redDetaiLabel setHidden:YES];
//
//                }
//                    break;
//                case ES_red_grabbed://-24
//                {//红包未抢完，已经抢过了
//                    //                    [weakself RabRedPackage];
//                    //                    weakself.msgLabel.text = @"您已抢过红包！不能重复参与";
//                    //                    weakself.redDetaiLabel.text = @"查看领取详情>";
//                    //                    [weakself.btn3 setEnabled:YES];
//                    //                    [weakself.zhuan removeFromSuperview];
//                    //                    [weakself.kaiBtn setEnabled:NO];
//                    [weakself lookDetail];
//                }
//                    break;
//                case ES_redAlreadlyGrabEnd:{//包已抢完  1
//
//                }
//                    break;
//                case ES_success://接口调用成功
//                {
//
//                    [weakself RabRedPackage];
//                    if ([self.userModel.userid isEqualToString:_redMsgModel.id]) {
//                        weakself.redDetaiLabel.text = @"查看领取详情>";
//                        [weakself.btn3 setEnabled:YES];
//                    }
//                }
//                    break;
//                case ES_red_notGrabbed:
//                    //                case ES_success:
//                {//红包未抢完，还可以抢
//
//                    [weakself RabRedPackage];
//                    if ([self.userModel.userid isEqualToString:_redMsgModel.id]) {
//                        weakself.redDetaiLabel.text = @"查看领取详情>";
//                        [weakself.btn3 setEnabled:YES];
//                    }
//                }
//                    break;
//                case ES_red_participateGrabbed://红包已抢完，参与-26
//                {
//
//                    [weakself lookDetail];
//
//                }
//                    break;
//
//                case ES_red_notParticipateGrabbed://红包已抢完，未参与-27
//                {
//                    //                    [weakself lookDetail];
//                    [weakself RabRedPackage];
//
//                    weakself.msgLabel.text = @"红包已抢完";
//                    weakself.redDetaiLabel.text = nil;
//                    [weakself.btn3 setEnabled:NO];
//                    [weakself.zhuan removeFromSuperview];
//                    [weakself.kaiBtn setEnabled:NO];
//                    //                    if ([self.userModel.id isEqualToString:_redMsgModel.id]) {
//                    weakself.redDetaiLabel.text = @"查看领取详情>";
//                    [weakself.btn3 setEnabled:YES];
//                    //                    }
//                }
//                    break;
//                case -1:{
//                    [weakself RabRedPackage];
//                    //                        weakself.nickNameLabel.text = model.name;
//                    weakself.msgLabel.text = @"群主免死，红包失效";
//                    weakself.redDetaiLabel.text = @"";
//                    [weakself.btn3 setEnabled:NO];
//                    [weakself.zhuan removeFromSuperview];
//                    [weakself.kaiBtn setEnabled:NO];
//                    [weakself.btn3 setHidden:YES];
//                    [weakself.redDetaiLabel setHidden:YES];
//                    //                    if ([self.userModel.id isEqualToString:_redMsgModel.id]) {
//                    //                        weakself.redDetaiLabel.text = @"查看领取详情>";
//                    //                        [weakself.btn3 setEnabled:YES];
//                    //                    }
//                }
//                    break;
//                default:
//                {
//                    [weakself RabRedPackage];
//                    weakself.msgLabel.text = @"红包过期";
//                    weakself.redDetaiLabel.text = @"";
//                    [weakself.btn3 setEnabled:NO];
//                    [weakself.zhuan removeFromSuperview];
//                    [weakself.kaiBtn setEnabled:NO];
//                    [weakself.btn3 setHidden:YES];
//                    [weakself.redDetaiLabel setHidden:YES];
//                    //                    if ([self.userModel.id isEqualToString:_redMsgModel.id]) {
//                    //                        weakself.redDetaiLabel.text = @"查看领取详情>";
//                    //                        [weakself.btn3 setEnabled:YES];
//                    //                    }
//                }
//                    break;
//            }
            
            switch (redStatus) {
                case -1:
                    [weakself RabRedPackage];
                    weakself.msgLabel.text = @"红包过期";
                    weakself.redDetaiLabel.text = @"";
                    [weakself.btn3 setEnabled:NO];
                    [weakself.zhuan removeFromSuperview];
                    [weakself.kaiBtn setEnabled:NO];
                    [weakself.btn3 setHidden:YES];
                    [weakself.redDetaiLabel setHidden:YES];
                    break;
                case 10:
                    //去红包详情
                    [weakself lookDetail];
                    break;
                case 11:
                    [weakself RabRedPackage];
                    [weakself.btn3 setEnabled:YES];
                    break;
                case 20:
                    [weakself lookDetail];
                    break;
                case 21:
                    [weakself lookDetail];
                    break;
                default:
                    break;
            }
            
            [weakself.headIcon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(_redModel.headImg)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            
            weakself.nickNameLabel.text = _redModel.nickname;
            
            [weakself loadData];
            
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
}

//点击自己发头像的点击是事件
-(void)FaIconAction:(id<IMessageModel>)value{

//    PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//    vc.username = self.userModel.id;
//    vc.isSelf = YES;
//    [self.navigationController pushViewController:vc animated:YES];
}
#pragma mark - 点击抢别人的红包
-(void)RadRedPackageClick:(id<IMessageModel>)value{
    
    if ([_homeListModel.type isEqualToString:@"3"]) {
        if ([self.userModel.alipay isEqualToString:@""]) {
            [MBProgressHUD showError:@"请先绑定支付宝"];
        }
        else
        {
            self.redModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:value.message.ext];
            
            self.msgType = value.message.ext[@"msgType"];
            
            self.model = value;
            
            if([value.message.ext[@"msgType"] isEqualToString:HX_redMsg]){
                
                NSLog(@"-------value.message.ext = %@",value.message.ext);
                
                _redMsgModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:value.message.ext];
                
                NSString *redPacketId = value.message.ext[@"redpacketid"];
                self.redpacketid = redPacketId;
                
                [self checkRedStatusWithRedPacketId:redPacketId];
                
            }
        }
    }
    else
    {
        self.redModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:value.message.ext];
        
        self.msgType = value.message.ext[@"msgType"];
        
        self.model = value;
        
        if([value.message.ext[@"msgType"] isEqualToString:HX_redMsg]){
            
            NSLog(@"-------value.message.ext = %@",value.message.ext);
            
            _redMsgModel = [ZCZHXRedMsgModel mj_objectWithKeyValues:value.message.ext];
            
            NSString *redPacketId = value.message.ext[@"redpacketid"];
            self.redpacketid = redPacketId;
            
            [self checkRedStatusWithRedPacketId:redPacketId];
            
        }
    }
}
#pragma mark - 点击别人头像的点击事件
-(void)RadIconRedPackageClick:(id<IMessageModel>)value{
//    amount = 2;
//    avatarurl = "/uploadFile/avatar/[2017-12-20-09-51-56]_0.9244483443914274.png";
//    id = 43;
//    money = "10.00";
//    msgType = redpacket;
//    nickname = "\U4f1a\U54586068";
//    odds = "1.0";
//    redPacketType = 1;
//    redpacketid = 1552;
//    remark = "\U606d\U559c\U53d1\U8d22";
//    thunderPoint = 0;
    NSLog(@"%@",value.message.ext);

    
    NSString *userName = value.message.ext[@"id"];
    if ([MyTool isNULL:userName]) {
        return;
    }
                                           
    BOOL isFriend = NO;
    for (NSString *str in self.contactsSource) {
        
        if ([userName isEqualToString:str]) {
            isFriend = YES;
//            PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//            vc.username = str;
//            vc.isSelf = NO;
//            [self.navigationController pushViewController:vc animated:YES];
            break;
        }
    }
    if (isFriend == NO) {
//        PeopleInfoViewController *vc= [[PeopleInfoViewController alloc]init];
//        vc.username = userName;
//        [self.navigationController pushViewController:vc animated:YES];
    }

}
//长按消息
-(void)LongAction:(id<IMessageModel>)value WithIndexPath:(NSIndexPath *)indexPath{
}
//被人发红包长按事件
-(void)RadLongAction:(id<IMessageModel>)value WithIndexPath:(NSIndexPath *)indexPath{
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


#pragma mark -  点击发带惩罚红包
-(void)moreViewHongBaoAction:(EaseChatBarMoreView *)moreView{
    [self.chatToolbar endEditing:YES];
    if ([self.homeListModel.type isEqualToString:homeType_DZ]) {
        [self showPsdView:homeName_DZ];
    } else {
        [self showInputView];
    }
}
#pragma mark - 点击发不带惩罚红包
-(void)moreViewHongBaoNoPushAction:(EaseChatBarMoreView *)moreView{
//    NoPushQunViewController *vc = [NoPushQunViewController new];
//    vc.roomId  =self.homeListModel.huanxinGroupId;
//    vc.roomType = self.homeListModel.type;
//    WS(weakSelf)
//    vc.noPushQunViewControllerBlock_reloadData = ^{
//        [weakSelf performSelector:@selector(raloadUserModel) withObject:nil afterDelay:1.0];
//    };
    [[NSNotificationCenter defaultCenter] postNotificationName:@"TiaoZhuan" object:nil];
    [self.navigationController popViewControllerAnimated:NO];
}

//踩雷红包
- (void)hongbaoCLAction:(EaseChatBarMoreView *)moreView withIdx:(NSInteger)idx{
    NSLog(@"11111==%ld",idx);
    
    [self.chatToolbar endEditing:YES];
    if (idx >= self.chatBarMoreView.caileiArray.count) {
        return;
    }
    NSDictionary * dict = self.chatBarMoreView.caileiArray[idx];
    NSInteger t = [dict[@"type"] integerValue];//1 单雷 2 多雷
    
    if (t == 1) {
        CWFabaoViewController * fabaoVC = [[CWFabaoViewController alloc] init];
        fabaoVC.huanxinGroupId = self.roomId;
        fabaoVC.odd = dict[@"oneLei"];
        fabaoVC.amount = dict[@"amount"];
        fabaoVC.moneyMax = dict[@"moneyMax"];
        fabaoVC.moneyMin = dict[@"moneyMin"];
        __weak typeof(self)weakSelf = self;
        fabaoVC.block = ^{
            [weakSelf raloadUserModel];
        };
        [self.navigationController pushViewController:fabaoVC animated:YES];
    }else{
        CWFaBaoDuoVC * duobao = [[CWFaBaoDuoVC alloc]init];
        duobao.huanxinGroupId = self.roomId;
        duobao.dict = dict;
        duobao.moneyMax = dict[@"moneyMax"];
        duobao.moneyMin = dict[@"moneyMin"];
        __weak typeof(self)weakSelf = self;
        duobao.block = ^{
            [weakSelf raloadUserModel];
        };
        [self.navigationController pushViewController:duobao animated:YES];
    }
}

//账单
- (void)moreViewZDAction:(EaseChatBarMoreView *)moreView{
    [self.chatToolbar endEditing:YES];
    DHZJJLVC *vc = [DHZJJLVC new];
    vc.huanxinGroupId = self.roomId;
    [self.navigationController pushViewController:vc animated:YES];
}

//提现
- (void)tixianAction:(EaseChatBarMoreView *)moreView{
    //提现
    [self.chatToolbar endEditing:YES];
    CWWithdrawalViewController *vc = [CWWithdrawalViewController new];
    [self.navigationController pushViewController:vc animated:YES];
}

//充值
- (void)chongzhiAction:(EaseChatBarMoreView *)moreView{
    //充值
    [self.chatToolbar endEditing:YES];
    ZCZMianWebViewController *vc = [[ ZCZMianWebViewController alloc]init];
    vc.title = @"充值";
    if (self.homeListModel.rechargeUrl.length > 0) {
        vc.customRechargeUrl = self.homeListModel.rechargeUrl;
    }
    [self.navigationController pushViewController:vc animated:YES];
}

//客服
- (void)kefuAction:(EaseChatBarMoreView *)moreView{
    [self.chatToolbar endEditing:YES];
    
    CWKEFUViewController* kefu=[[CWKEFUViewController alloc] init];
    kefu.title=@"人工充值客服";
    [self.navigationController pushViewController:kefu animated:YES];
}

//联系
-   (void)lianxiAction:(EaseChatBarMoreView *)moreView
{
    [self.chatToolbar endEditing:YES];

    EMError *error = nil;

    NSDictionary* dic=[self.homeListModel.roomBossDTOList firstObject];
    
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
    peopleModel.avatarUrl = dic[@"headImg"];
    peopleModel.userid = dic[@"id"];
    peopleModel.nickname = dic[@"nickName"];
    peopleModel.phone = dic[@"phone"];
    peopleModel.proxy = @"";
    [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
    
    ChatViewController *chatController = [[ChatViewController alloc] initWithConversationChatter:[NSString stringWithFormat:@"%@-aixin",self.homeListModel.roomBossId] conversationType:EMConversationTypeChat];

    chatController.nickName = dic[@"nickName"];
    chatController.titleName = [NSString stringWithFormat:@"%@",self.homeListModel.roomBossId];
    [self.navigationController pushViewController:chatController animated:YES];
}
//转账
//- (void)moreViewTranforMoneyAction:(EaseChatBarMoreView *)moreView{
//    CWTransferViewController* ct=[[CWTransferViewController alloc] init];
//    ct.userModel = self.dataArr[indexPath.row];
//    [self.navigationController pushViewController:ct animated:YES];
//}
////转账记录
//- (void)moreViewTranforMoneyHistoryAction:(EaseChatBarMoreView *)moreView{
//
//}

#pragma mark - 一展示密码输入页面
-(void)showPsdView:(NSString *)type{
    //type(1:接龙红包 2:踩雷红包)
    self.psdType = type;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"请输入支付密码" message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.secureTextEntry = YES;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *pwd = alert.textFields.firstObject.text;
        [self sendRedAction:pwd andType:self.psdType ?: homeName_CL];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
            weakSelf.userModel = dAppManager.currentUser;
//            weakSelf.label1.text = [NSString stringWithFormat:@"余额 :%.2f%@",dAppManager.currentUser.money,moneyStr_normal];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
}

-(void)waitReloadEnableSendRed{
    _isEnableSendRed = YES;
}

#pragma mark - 一开始---自己发红包----现在不用输入密码了
-(void)sendRedAction:(NSString *)payPsdStr andType:(NSString *)type{
    //type(1:接龙红包 2:踩雷红包)
    
    if (!_isEnableSendRed) {
        return;
    }
    [self performSelector:@selector(waitReloadEnableSendRed) withObject:nil afterDelay:2.0];
    _isEnableSendRed = NO;
    WS(weakSelf)
    if ([type isEqualToString:homeType_DZ]) {
        [KVNProgress showWithStatus:@"正在发包"];
        [MyAPI AppSendRed_huanxinGroupId:self.homeListModel.huanxinGroupId WithPayPassword:payPsdStr WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [KVNProgress dismiss];
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"0" : @"1";
            NSString *message = retmodel.retMsg;
            NSLog(@"---------%@",dic);
            
            if ([result isEqualToString:@"0"]){
                weakSelf.isEnableSendRed = YES;
                //刷新个人盈亏
                [weakSelf reloadPeopleRecord];
            }else{
                
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            
        }];
    }else{
        WS(weakSelf)
        [KVNProgress showWithStatus:@"正在发包"];
        [MyAPI AppSendRayRed_huanxinGroupId:self.homeListModel.huanxinGroupId WithPayPassword:payPsdStr WithRayPointStr:self.inputRayPointStr WithMoney:self.inputMoneyStr WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [KVNProgress dismiss];
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"0" : @"1";
            NSString *message = retmodel.retMsg;
            NSLog(@"---------%@",dic);
            weakSelf.isEnableSendRed = YES;
            
            if ([result isEqualToString:@"0"]){
                [weakSelf raloadUserModel];
                //刷新个人盈亏
                [weakSelf reloadPeopleRecord];
            }else{
                
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [KVNProgress dismiss];
            [KVNProgress showErrorWithStatus:@"连接超时"];
        }];
    }
}

-(void)keyBoardHidden1:(UITapGestureRecognizer *)tapRecognizer{
   
    if (tapRecognizer.state == UIGestureRecognizerStateEnded) {
        [self.chatToolbar endEditing:YES];
        if (self.conversation.type == EMConversationTypeChatRoom) {
            self.tableView.frame = CGRectMake(0, topViewHeight, self.view.width, self.view.height-46-topViewHeight-SCREEN_TabBarFootHeight);
        }else{
            self.tableView.frame = CGRectMake(0, 0, self.view.width, self.view.height-46-SCREEN_TabBarFootHeight);
        }
    }
}
#pragma mark - EaseMessageViewControllerDelegate长按

- (BOOL)messageViewController:(EaseMessageViewController *)viewController
   canLongPressRowAtIndexPath:(NSIndexPath *)indexPath
{
    return YES;
}

- (BOOL)messageViewController:(EaseMessageViewController *)viewController
   didLongPressRowAtIndexPath:(NSIndexPath *)indexPath
{
    id object = [self.dataArray objectAtIndex:indexPath.row];
    if (![object isKindOfClass:[NSString class]]) {
        EaseMessageCell *cell = (EaseMessageCell *)[self.tableView cellForRowAtIndexPath:indexPath];
        [cell becomeFirstResponder];
        self.menuIndexPath = indexPath;
        [self showMenuViewController:cell.bubbleView andIndexPath:indexPath messageType:cell.model.bodyType];
    }
    return YES;
}

- (void)messageViewController:(EaseMessageViewController *)viewController
  didSelectAvatarMessageModel:(id<IMessageModel>)messageModel
{
     NSString *userName = messageModel.nickname;

    if ([userName isEqualToString:self.userModel.userid]) {
//        PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//        vc.username = self.userModel.id;
//        vc.isSelf = YES;
//        [self.navigationController pushViewController:vc animated:YES];
    }else{
        BOOL isFriend = NO;
        for (NSString *str in self.contactsSource) {
            
            if ([userName isEqualToString:str]) {
                isFriend = YES;
//                PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//                vc.username = str;
//                vc.isSelf = NO;
//                [self.navigationController pushViewController:vc animated:YES];
                break;
            }
        }
        if (isFriend == NO) {
//            PeopleInfoViewController *vc= [[PeopleInfoViewController alloc]init];
//            vc.username = userName;
//
//            [self.navigationController pushViewController:vc animated:YES];
        }
    }

}

- (void)messageViewController:(EaseMessageViewController *)viewController
               selectAtTarget:(EaseSelectAtTargetCallback)selectedCallback
{
    _selectedCallback = selectedCallback;
    EMGroup *chatGroup = nil;
    NSArray *groupArray = [[EMClient sharedClient].groupManager getJoinedGroups];
    for (EMGroup *group in groupArray) {
        if ([group.groupId isEqualToString:self.conversation.conversationId]) {
            chatGroup = group;
            break;
        }
    }
    
    if (chatGroup == nil) {
        chatGroup = [EMGroup groupWithId:self.conversation.conversationId];
    }
    
    if (chatGroup) {
        if (!chatGroup.occupants) {
            __weak ChatViewController2* weakSelf = self;
            [self showHudInView:self.view hint:@"Fetching group members..."];
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                EMError *error = nil;
                EMGroup *group = [[EMClient sharedClient].groupManager fetchGroupInfo:chatGroup.groupId includeMembersList:YES error:&error];
     
                    __strong ChatViewController2 *strongSelf = weakSelf;
                    if (strongSelf) {
                        [strongSelf hideHud];
                        if (error) {
                            UIAlertController *alertView = [UIAlertController alertControllerWithTitle:@"Error" message:[NSString stringWithFormat:@"Fetching group members failed [%@]", error.errorDescription] preferredStyle:UIAlertControllerStyleAlert];
                            [alertView addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
                            [self presentViewController:alertView animated:YES completion:nil];
                        }
                        else {
                            NSMutableArray *members = [group.occupants mutableCopy];
                            NSString *loginUser = [EMClient sharedClient].currentUsername;
                            if (loginUser) {
                                [members removeObject:loginUser];
                            }
                            if (![members count]) {
                                if (strongSelf.selectedCallback) {
                                    strongSelf.selectedCallback(nil);
                                }
                                return;
                            }
                            //                            ContactSelectionViewController *selectController = [[ContactSelectionViewController alloc] initWithContacts:members];
                            //                            selectController.mulChoice = NO;
                            //                            selectController.delegate = self;
                            //                            [self.navigationController pushViewController:selectController animated:YES];
                        }
                    }
            
            });
        }
        else {
            NSMutableArray *members = [chatGroup.occupants mutableCopy];
            NSString *loginUser = [EMClient sharedClient].currentUsername;
            if (loginUser) {
                [members removeObject:loginUser];
            }
            if (![members count]) {
                if (_selectedCallback) {
                    _selectedCallback(nil);
                }
                return;
            }
            //            ContactSelectionViewController *selectController = [[ContactSelectionViewController alloc] initWithContacts:members];
            //            selectController.mulChoice = NO;
            //            selectController.delegate = self;
            //            [self.navigationController pushViewController:selectController animated:YES];
        }
    }
}

#pragma mark - EaseMessageViewControllerDataSource

- (id<IMessageModel>)messageViewController:(EaseMessageViewController *)viewController
                           modelForMessage:(EMMessage *)message
{
    id<IMessageModel> model = nil;
    model = [[EaseMessageModel alloc] initWithMessage:message];
    model.avatarImage = [UIImage imageNamed:@"EaseUIResource.bundle/user"];
    UserProfileEntity *profileEntity = [[UserProfileManager sharedInstance] getUserProfileByUsername:model.nickname];
    if (profileEntity) {
        model.avatarURLPath = profileEntity.imageUrl;
        model.nickname = profileEntity.nickname;
    }
    model.failImageName = @"imageDownloadFail";
    return model;
}


-(BOOL)isSelfEmotionMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    NSArray *array = @[@"[):]",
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
    BOOL flag = NO;
    
    if (messageModel.bodyType == EMMessageBodyTypeText) {
        for (NSString *str in array) {
            if([((EMTextMessageBody *)messageModel.message.body).text  rangeOfString:str].location !=NSNotFound){
                flag = YES;
            }
        }
    }else{
        return NO;
    }

    return flag;
}


- (BOOL)isEmotionMessageFormessageViewController:(EaseMessageViewController *)viewController
                                    messageModel:(id<IMessageModel>)messageModel
{
    BOOL flag = NO;
    if ([messageModel.message.ext objectForKey:MESSAGE_ATTR_IS_BIG_EXPRESSION]) {
        return YES;
    }
    return flag;
}
- (BOOL)isRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString: HX_redMsg] && messageModel.isSender) {
        NSLog(@"%d",messageModel.isSender);
       
        return YES;
    }
    return flag;
}
- (BOOL)isSenderRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString:HX_redMsg] && !messageModel.isSender) {
        NSLog(@"%d",messageModel.isSender);
       
        return YES;
    }
    return flag;
}
- (BOOL)isNoPushRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString: @"basiccrowdcbag"] && messageModel.isSender) {
        NSLog(@"%d",messageModel.isSender);
        return YES;
    }
    return flag;
}
- (BOOL)isNoPushSenderRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString: @"basiccrowdcbag"] && !messageModel.isSender) {
        NSLog(@"%d",messageModel.isSender);
        return YES;
    }
    return flag;
}

- (BOOL)isGetRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    NSString * msgType = [messageModel.message.ext objectForKey:@"msgType"];
    if ([msgType isEqualToString:HX_redMsg_rab] || [msgType isEqualToString:HX_redMsg_welfare] || [msgType isEqualToString:HX_redMsg_punishment]) {
        return YES;
    }
    return flag;
}
- (BOOL)isNoGetRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    NSString * msgType = [messageModel.message.ext objectForKey:@"msgType"];
    if ([msgType isEqualToString:HX_redMsg_rabend] || [msgType isEqualToString:HX_redMsg_returngo]|| [msgType isEqualToString:HX_redMsg_admin]) {
        return YES;
    }
    return flag;
}
- (BOOL)isAddManMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    NSString * msgType = [messageModel.message.ext objectForKey:@"msgType"];
    if ([msgType isEqualToString:HX_redMsg_adduser] || [msgType isEqualToString:HX_redMsg_deluser] ||
        [msgType isEqualToString:HX_redMsg_shotuser] || [msgType isEqualToString:HX_redMsg_rename]) {
        return YES;
    }
    return flag;

}
- (EaseEmotion*)emotionURLFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel
{
    NSString *emotionId = [messageModel.message.ext objectForKey:MESSAGE_ATTR_EXPRESSION_ID];
    EaseEmotion *emotion = [_emotionDic objectForKey:emotionId];
    if (emotion == nil) {
        emotion = [[EaseEmotion alloc] initWithName:@"" emotionId:emotionId emotionThumbnail:@"" emotionOriginal:@"" emotionOriginalURL:@"" emotionType:EMEmotionGif];
    }
    return emotion;
}

- (NSDictionary*)emotionExtFormessageViewController:(EaseMessageViewController *)viewController easeEmotion:(EaseEmotion*)easeEmotion
{
    return @{MESSAGE_ATTR_EXPRESSION_ID:easeEmotion.emotionId,MESSAGE_ATTR_IS_BIG_EXPRESSION:@(YES)};
}

- (void)messageViewControllerMarkAllMessagesAsRead:(EaseMessageViewController *)viewController
{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUnreadMessageCount" object:nil];
}

#pragma UITextField 代理方法
-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [self.view endEditing:YES];
    return YES;
}
-(BOOL)textFieldShouldBeginEditing:(UITextField *)textField{

    return YES;
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
//    if (textField == self.tf1) {
//        if (string.length == 0) return YES;
//        NSInteger existedLength = textField.text.length;
//        NSInteger selectedLength = range.length;
//        NSInteger replaceLength = string.length;
//        if (existedLength - selectedLength + replaceLength > 1) {
//            return NO;
//        }
//    }
    return YES;
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self.timer invalidate];
    self.timer = nil;
    [[ChatDemoHelper shareHelper] asyncConversationFromDB];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}
@end
