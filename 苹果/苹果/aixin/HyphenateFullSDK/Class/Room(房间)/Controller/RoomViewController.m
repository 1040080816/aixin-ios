    //
//  RoomViewController.m
//  redPackage
//
//  Created by luoping on 2017/1/19.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RoomViewController.h"
#import "UIView+Util.h"
#import "ChatViewController.h"
#import "RealtimeSearchUtil.h"
#import <Hyphenate/EMCursorResult.h>
#import "BaseTableViewCell.h"
#import "ChatViewController.h"
#import "MyAPI.h"
#import "UIViewController+SearchController.h"
#import "ChatRoomModel.h"
#import "RoomListCell.h"
#import "ChatViewController2.h"

#import "XLsn0wLoop.h"
#import "WebViewController.h"
#import "SeachViewController.h"
#import "ShareView.h"
#import <UMShare/UMShare.h>

#import "MJRefresh.h"

#import "ZCZHomeListModel.h"
#import "ZCZPicModel.h"


#define FetchChatroomPageSize   20
@interface RoomViewController ()<XLsn0wLoopDelegate, EMChatroomManagerDelegate,UITextFieldDelegate>

@property (nonatomic,strong)UIView *blackView;
@property (nonatomic,strong)UIView *pdView;
@property (nonatomic) NSInteger pageNum;
@property (nonatomic,strong) NSMutableArray <ZCZHomeListModel *>*homeListArr;

@property (nonatomic,strong)UITextField *tf1;
@property (nonatomic,copy)NSString *pdString;

@property (nonatomic, strong) XLsn0wLoop *loop;
@property (nonatomic,strong)NSMutableArray<ZCZPicModel *> *bannerArray;
//分享界面的视图
@property (nonatomic,strong)UIView *bgView;
@property (nonatomic,strong)UIView *bgView1;
@property (nonatomic,strong)ShareView *hdView;
//避免重复点击
@property (nonatomic, assign) BOOL isSelect;
//
@property (nonatomic,copy)NSString *type;
@property (nonatomic,assign)int totalPage;


@property (nonatomic,strong) ZCZUserModel *userModel;

@end

@implementation RoomViewController
- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:style];
    if (self) {
        
      
        _pageNum = 1;
    }
    return self;
}

-(NSMutableArray<ZCZPicModel *> *)bannerArray{
    if (!_bannerArray) {
        _bannerArray = [NSMutableArray array];
    }
    return _bannerArray;
}

-(ShareView *)hdView{
    if (nil == _hdView){
        _hdView = [[ShareView alloc]initWithFrame:CGRectMake(0, self.view.height, self.view.width, self.view.height*0.326 +44)];
        _hdView.backgroundColor = [UIColor whiteColor];
        [_hdView  createShareViewWithSEL:@selector(shareClick:) WithVC:self];
        [self.view addSubview:_hdView];
    }
    return _hdView;
    
}

-(UIView *)pdView{
    if (_pdView == nil) {
        _pdView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width-40, 150)];
        _pdView.center = self.view.center;
        _pdView.layer.cornerRadius = 5;
        _pdView.layer.masksToBounds = YES;
        _pdView.backgroundColor = [UIColor whiteColor];
        UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0,10 , _pdView.width, 40)];
        label1.text = @"输入密码";
        label1.font = [MyTool FONT:22];
        label1.textColor = [UIColor colorWithRed:17/255.0 green:139/255.0 blue:226/255.0 alpha:1.0];
        label1.textAlignment = NSTextAlignmentCenter;
        [_pdView addSubview:label1];
        UITextField *tf1 = [[UITextField alloc]initWithFrame:CGRectMake(10, 60, self.view.width-60, 40)];
        tf1.borderStyle = UITextBorderStyleRoundedRect;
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

-(UIView *)blackView{
    if (_blackView == nil) {
        _blackView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height)];
        _blackView.backgroundColor = [UIColor blackColor];
        _blackView.alpha = 0.5;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(cancle)];
        [_blackView addGestureRecognizer:tap];
    }
    return _blackView;
}
-(void)cancle{
    [self.pdView removeFromSuperview];
    self.pdView = nil;
    [self.blackView removeFromSuperview];
    self.blackView  =nil;
   
}
- (void)viewDidLoad {
    [super viewDidLoad];
    
     self.type = homeType_DZ;
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    self.totalPage = 1;
    [self config];
    [self textNetWorking];
    [self loadData1];
    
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
    
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(promotionAgencyAfterReloadHomeData) name:mainNoti_PromotionAgency_ReloadHomeData object:nil];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"NewRoom" object:nil];
    //修改房间的信息通知事件
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"ChangeRoomInfo" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"setroomname" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWasShown:) name:UIKeyboardWillShowNotification object:nil];
     [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector (keyboardHide:) name: UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"notice" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"rename" object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"newRoomData" object:nil];
    //分段器
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(segMentedClick:) name:mainNoti_Home_goto object:nil];
}

#pragma mark - 升级代理后刷新房间数据
-(void)promotionAgencyAfterReloadHomeData{
    [self.tableView.mj_header beginRefreshing];
}

-(void)textNetWorking{
    __weak typeof(self) weakself = self;
    AFNetworkReachabilityManager *manager = [AFNetworkReachabilityManager sharedManager];
    [manager setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status) {
        switch (status) {
            case AFNetworkReachabilityStatusUnknown:
                NSLog(@"未识别的网络");
                [KVNProgress dismiss];
                
                break;
                
            case AFNetworkReachabilityStatusNotReachable:
                 [weakself.homeListArr removeAllObjects];
                [weakself.tableView reloadData];
                [weakself configAlert];
               
                [KVNProgress dismiss];
                break;
                
            case AFNetworkReachabilityStatusReachableViaWWAN:
                NSLog(@"2G,3G,4G...的网络");
                break;
                
            case AFNetworkReachabilityStatusReachableViaWiFi:
                NSLog(@"wifi的网络");
                break;
            default:
                break;
        }
    }];
    [manager startMonitoring];
}
-(void)configAlert{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"网络错误" message:@"当前网络不可用，请检测你的网络设置" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }]];
    
    [self presentViewController:alert animated:YES completion:nil];
    
}

#pragma mark - 分段器
-(void)segMentedClick:(NSNotification *)not{
    [KVNProgress dismiss];
    NSString *dd = not.userInfo[@"value"];
    if ([dd isEqualToString:@"0"]) {
        self.type = homeType_DZ;
    }else  if ([dd isEqualToString:@"1"]) {
        self.type = homeName_CL;
    }
    _pageNum = 1;
    [self loadData];
}
#pragma mark - 键盘出现函数
- (void)keyboardWasShown:(NSNotification *)notif
{
    NSDictionary *info = [notif userInfo];
    NSValue *value = [info objectForKey:UIKeyboardFrameEndUserInfoKey];
    CGSize keyboardSize = [value CGRectValue].size;
    NSLog(@"%f",keyboardSize.height);
    //开始动画
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
        self.pdView.y = SHeight-keyboardSize.height-self.pdView.height-64-20;

    //动画结束
    [UIView commitAnimations];
    
}
#pragma mark - 键盘关闭函数
-(void)keyboardHide:(NSNotification *)notif
{
    NSDictionary *info = [notif userInfo];
    NSValue *value = [info objectForKey:UIKeyboardFrameEndUserInfoKey];
    CGSize keyboardSize = [value CGRectValue].size;
     NSLog(@"%f",keyboardSize.height);
    //开始动画
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
    self.pdView.center = self.view.center;
    //动画结束
    [UIView commitAnimations];
}
-(void)CancelClick{
    [self cancle];
}


-(void)notclick{
//     [self tableViewDidTriggerHeaderRefresh];
    _pageNum = 1;
    [self.homeListArr removeAllObjects];
    [self loadData];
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

#pragma mark - 获取轮播图
-(void)loadData1{
    __weak typeof(self) weakself = self;
    [MyAPI AppGetBannerListWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"0" : @"1";
        NSString *message = retmodel.retMsg;
        NSLog(@"---------%@",dic);
        if ([result isEqualToString:@"0"]){
            [weakself.bannerArray removeAllObjects];
            NSArray <ZCZPicModel *> *imgArr = [ZCZPicModel mj_objectArrayWithKeyValuesArray:retmodel.retData];
            [weakself.bannerArray addObjectsFromArray:imgArr]; ;
            [weakself addLoop];
        }else{
            [weakself hideHud];
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [weakself hideHud];
        [MBProgressHUD showSuccess:@"修改失败，请稍后重试" toView:self.view];
        
    }];
}

-(void)config{
    self.showRefreshHeader = YES;
    [self.tableView registerNib:[UINib nibWithNibName:@"RoomListCell" bundle:nil] forCellReuseIdentifier:@"RoomCell"];
    [[EMClient sharedClient].roomManager addDelegate:self delegateQueue:nil];
    self.tableView.frame = CGRectMake(0, 0,self.view.frame.size.width, self.view.frame.size.height);
    [self.tableView.mj_header beginRefreshing];
    NSLog(@"txrefresh9");
    [self tableViewDidTriggerHeaderRefresh];
    self.isSelect = NO;
}
//轮播页 
- (void)addLoop {
    self.loop = [[XLsn0wLoop alloc] initWithFrame:CGRectMake(0, 0, kScreen_Width, kScreen_Width/3)];
    self.tableView.tableHeaderView = self.loop;
    self.loop.xlsn0wDelegate = self;
    self.loop.time = 2;
    [self.loop setPageColor:[UIColor grayColor] andCurrentPageColor:[UIColor whiteColor]];
    if (self.bannerArray.count != 0) {
        NSMutableArray *imageArray = [NSMutableArray array];
        [self.bannerArray enumerateObjectsUsingBlock:^(ZCZPicModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            ZCZPicModel *model = [ZCZPicModel mj_objectWithKeyValues:obj];
            [imageArray addObject:main_ImageURLWithDetail(model.url)];
        }];
        self.loop.imageArray = imageArray;
    }
}

#pragma mark XRCarouselViewDelegate
- (void)loopView:(XLsn0wLoop *)loopView clickImageAtIndex:(NSInteger)index {
      [self share];
}
-(void)share{
    if (self.bgView1 == nil) {
        [self createGraView];
        [self createBtnView];
    }
    
}
-(void)createBtnView{
    [self.view bringSubviewToFront:self.hdView];
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height*0.674-44;
        
    }];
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
//单机取消灰色页面
-(void)fingerTapped:(UITapGestureRecognizer *)gestureRecognizer{
    [self.bgView removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    self.bgView = nil;
    self.bgView1 = nil;
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height;
        
    }];
    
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

    UMSocialMessageObject *messageObject = [UMSocialMessageObject messageObject];
    UMShareWebpageObject *shareObject = [UMShareWebpageObject shareObjectWithTitle:@"乐聊" descr:@"注册即送20元红包可提现，红包接龙、红包踩雷" thumImage:[UIImage imageNamed:@"iTunesArtwork"]];
    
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
    self.isSelect = NO;
    [self.bgView removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    self.bgView = nil;
    self.bgView1 = nil;
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height;
        
    }];
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if ([MyTool isObjectNULL:_homeListArr] || (_homeListArr.count == 0)) {
        return 0;
    }
    return [self.homeListArr count];

}

#pragma mark - Table view delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 70;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"RoomCell";
    RoomListCell *cell = (RoomListCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    
    if (cell == nil) {
        cell = [[RoomListCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:self.homeListArr[indexPath.row]];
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
//         cell.label2.text = [NSString stringWithFormat:@"%@%@/%@个包/倍率为:%@（红包踩雷）",model.money,moneyStr_normal,model.amount,model.odds];
//    }

        [cell.icon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.roomUrl)] placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
        if ([model.userId isEqualToString:self.userModel.userid]) {
            cell.label1.textColor = [UIColor redColor];
        }else{
            cell.label1.textColor = [UIColor blackColor];
        }
   
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    __weak typeof(self) weakself = self;
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:self.homeListArr[indexPath.row]];
    
    if ([self.userModel.nickName isEqualToString:model.userName]) {

        ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeGroupChat];
        chatVC.roomId = model.huanxinGroupId;

        [weakself.navigationController pushViewController:chatVC animated:YES];
    }else{
        EMGroup *chatgroup = [EMGroup groupWithId:model.huanxinGroupId];
        EMError *error = nil;
        EMGroup *group = [[EMClient sharedClient].groupManager getGroupSpecificationFromServerWithId:chatgroup.groupId error:&error];
        if (!error) {
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.huanxinGroupId conversationType:EMConversationTypeGroupChat];
            chatVC.roomId = model.huanxinGroupId;
            [weakself.navigationController pushViewController:chatVC animated:YES];
        }else{
            [MyAPI AppJoinRoomWithGroupId:group.groupId withPassword:@""  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
                    [weakself.navigationController pushViewController:chatVC animated:YES];
                }else{
                    [weakself hideHud];
                    [MBProgressHUD showError:message];
                }
            }WithFailure:^(NSError * _Nonnull error) {
                [KVNProgress dismiss];
                [KVNProgress showErrorWithStatus:@"连接超时"];
            }];
        }

    }
}


- (void)repeatDelay{
    
    self.isSelect = NO;
    
}


#pragma mark - EMChatroomManagerDelegate



#pragma mark - data
- (void)tableViewDidTriggerHeaderRefresh
{
    _pageNum = 1;
    [self loadData];
    [self tableViewDidFinishTriggerHeader:YES reload:NO];
}

- (void)tableViewDidTriggerFooterRefresh
{
    _pageNum += 1;
    [self loadData];
    [self tableViewDidFinishTriggerHeader:NO reload:NO];

}
-(BOOL)textFieldShouldReturn:(UITextField *)textField{
   
    [self.view endEditing:YES];
    return  YES;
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

@end
