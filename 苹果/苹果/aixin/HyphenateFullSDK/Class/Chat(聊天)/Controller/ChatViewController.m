//
//  ChatViewController.m
//  hongbao
//
//  Created by luoping on 2017/2/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ChatViewController.h"
#import "TransforViewController2.h"
#import "NoPushRedPackageVC.h"
#import "MyAPI.h"
#import "LPRedPackageModel.h"
#import "RedPackageDetail.h"
#import "NoPushRPModel.h"
#import "NoPushRPDetail.h"
#import "PeopleInfoViewController.h"
#import "UserProfileManager.h"
#import "ChatDemoHelper.h"
#import "ZCZTransferMoneyController.h"

@interface ChatViewController ()<EMClientDelegate,EaseMessageViewControllerDelegate,NoPushRedPackageDelegate,UITextFieldDelegate,CWTransferViewControllerDelegate>
@property (nonatomic) NSMutableDictionary *emotionDic;
@property (nonatomic, copy) EaseSelectAtTargetCallback selectedCallback;
@property (nonatomic,strong)UIView *gragView;
@property (nonatomic,strong)UIView *redPackageView;
@property (strong, nonatomic) id<IMessageModel> value1;
@property (nonatomic,copy)NSString *sendNickName;
//红包界面的视图
@property (nonatomic,strong)UIImageView *headIcon;
@property (nonatomic,strong)UIImageView *zhuan;
@property (nonatomic,strong)UILabel *nickNameLabel;
@property (nonatomic,strong)UILabel *msgLabel;
@property (nonatomic,copy)NSString *msgString;
@property (nonatomic,strong)UIButton *kaiBtn;
@property (nonatomic,copy)NSString *msgType;
@property (nonatomic,strong)NoPushRPModel *model1;
//好友数组
@property (nonatomic,strong)NSArray *contactsSource;
@end

@implementation ChatViewController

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

+(id)sharedManager {
    static ChatViewController *sharedMyManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once (&onceToken, ^{
        sharedMyManager = [[self alloc] init];
    });
    return sharedMyManager;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    WS(weakSelf)
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        EMError *error = nil;
        weakSelf.contactsSource = [[EMClient sharedClient].contactManager getContactsFromServerWithError:&error];
        
    });
}

- (void)viewDidLoad {
    NSLog(@"--------%@",self.nickName);
    NSLog(@"--------%@",self.titleName);
    [super viewDidLoad];
    
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:self.titleName]];
    
    self.title = peopleModel.nickname;
    
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    
    self.tableView.backgroundColor = [UIColor colorWithRed:235/255.0 green:235/255.0 blue:235/255.0 alpha:1.0];
    if (self.conversation.type==EMConversationTypeChat) {
        self.tableView.frame = CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT-self.chatToolbar.frame.size.height);
    }
    else
    {
        self.tableView.frame = CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT-66-SCREEN_NavigationBarHeight);
    }
    self.showRefreshHeader = YES;
  
    self.delegate = self;
    self.dataSource = self;
    self.showRefreshHeader = YES;
    UIButton *clearButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 44, 44)];
    clearButton.accessibilityIdentifier = @"clear_message";
    [clearButton setImage:[UIImage imageNamed:@"delete"] forState:UIControlStateNormal];
    [clearButton addTarget:self action:@selector(deleteAllMessages:) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:clearButton];
//    EMError *error = nil;
//    self.contactsSource = [[EMClient sharedClient].contactManager getContactsFromServerWithError:&error];
    
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"kefu_ChatTool" object:nil userInfo:@{@"username":self.titleName}];
    
   
}
-(void)dealloc{
    NSLog(@"===backAction");
    [[EMClient sharedClient].chatManager removeDelegate:self];
    [[EMClient sharedClient].roomManager removeDelegate:self];
    [[EMClient sharedClient] removeDelegate:self];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - 点击头像和长按事件
//点击自己发头像的点击是事件红包
-(void)FaIconAction:(id<IMessageModel>)value{
    NSString *username = [MyTool GetInfoWith:@"username"];
//    PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//    vc.username = username;
//    vc.isSelf = YES;
//    [self.navigationController pushViewController:vc animated:YES];
}
//点击被人头像的点击事件红包
-(void)RadIconRedPackageClick:(id<IMessageModel>)value{
    NSString *userName = value.message.ext[@"username"];
    BOOL isFriend = NO;
    for (NSString *str in self.contactsSource) {
        if ([userName isEqualToString:str]) {
            isFriend = YES;
//            PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//            vc.username = str;
//            vc.isSelf = NO;
//            vc.chatType = @"chat";
//            [self.navigationController pushViewController:vc animated:YES];
            break;
        }
    }
    if (isFriend == NO) {
//        PeopleInfoViewController *vc= [[PeopleInfoViewController alloc]init];
//        vc.username = userName;
//        vc.chatType = @"chat";
//        [self.navigationController pushViewController:vc animated:YES];
    }

}
//长按消息
-(void)LongAction:(id<IMessageModel>)value WithIndexPath:(NSIndexPath *)indexPath{
}
//被人发红包长按事件
-(void)RadLongAction:(id<IMessageModel>)value WithIndexPath:(NSIndexPath *)indexPath{
}
//转账头像点击事件
-(void)TranforIconRedPackageClick:(id<IMessageModel>)value{
    NSString *userName = value.message.ext[@"username"];
    BOOL isFriend = NO;
    for (NSString *str in self.contactsSource) {
        if ([userName isEqualToString:str]) {
            isFriend = YES;
//            PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//            vc.username = str;
//            vc.chatType = @"chat";
//            vc.isSelf = NO;
//            [self.navigationController pushViewController:vc animated:YES];
            break;
        }
    }
    if (isFriend == NO) {
//        PeopleInfoViewController *vc= [[PeopleInfoViewController alloc]init];
//        vc.username = userName;
//        vc.chatType = @"chat";
//        [self.navigationController pushViewController:vc animated:YES];
    }

   
}
-(void)TranforIconRedPackageClick1:(id<IMessageModel>)value{
    NSString *username = [MyTool GetInfoWith:@"username"];
//    PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//    vc.username = username;
//    vc.isSelf = YES;
//    [self.navigationController pushViewController:vc animated:YES];
    
}

//删除信息
- (void)deleteAllMessages:(id)sender{
    if (self.dataArray.count == 0) {
        [self showHint:NSLocalizedString(@"message.noMessage", @"no messages")];
        return;
    }
    
    if ([sender isKindOfClass:[NSNotification class]]) {
        NSString *groupId = (NSString *)[(NSNotification *)sender object];
        BOOL isDelete = [groupId isEqualToString:self.conversation.conversationId];
        if (self.conversation.type != EMConversationTypeChat && isDelete) {
            self.messageTimeIntervalTag = -1;
            [self.conversation deleteAllMessages:nil];
            [self.messsagesSource removeAllObjects];
            [self.dataArray removeAllObjects];
            
            [self.tableView reloadData];
            [self showHint:NSLocalizedString(@"message.noMessage", @"no messages")];
        }
    }
    else if ([sender isKindOfClass:[UIButton class]]){
        UIAlertController *alertView = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"prompt", @"Prompt") message:NSLocalizedString(@"sureToDelete", @"please make sure to delete") preferredStyle:UIAlertControllerStyleAlert];
        [alertView addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"cancel", @"Cancel") style:UIAlertActionStyleCancel handler:nil]];
        [alertView addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"ok", @"OK") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            self.messageTimeIntervalTag = -1;
            [self.conversation deleteAllMessages:nil];
            [self.dataArray removeAllObjects];
            [self.messsagesSource removeAllObjects];
            [self.tableView reloadData];
        }]];
        [self presentViewController:alertView animated:YES completion:nil];
    }
}
#pragma mark - 发红包的代理方法
-(void)NoPushRedPackageDelegateWithParms:(NSDictionary *)dic{
    NSLog(@"代理是否执行");
    [self sendTextMessage:@"红包来了" withExt:dic];

}
-(void)TransforDelegateWithParams:(NSDictionary *)dic{
      [self sendTextMessage:@"转账成功" withExt:dic];
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
   
}

#pragma mark - 个人对个人转账
-(void)moreViewTranforMoneyAction:(EaseChatBarMoreView *)moreView{
//    TransforViewController2 *vc = [TransforViewController2 new];
//     vc.name = self.titleName;
//     vc.delegate = self;
//    [self.navigationController pushViewController:vc animated:YES];

    ZCZPeopleHXModel *peopleModel  = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[self.conversation.conversationId stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
    ZCZUserModel * usermodel = [[ZCZUserModel alloc]init];
    usermodel.userid = peopleModel.userid;
    usermodel.nickName = peopleModel.nickname;
    usermodel.avatarUrl = peopleModel.avatarUrl;
    NSLog(@"===moreViewTranforMoneyAction:%@,%@",[self.userModel mj_keyValues],self.conversation.conversationId);
    CWTransferViewController* ct=[[CWTransferViewController alloc] init];
    ct.userModel = usermodel;
    ct.delegate = self;
    [self.navigationController pushViewController:ct animated:YES];

}
//转账记录
- (void)moreViewTranforMoneyHistoryAction:(EaseChatBarMoreView *)moreView{
    [self.navigationController pushViewController:[CWZZJLViewController new] animated:YES];
}

//个人对个人红包
//- (void)moreViewRedPackageNoPushAction:(EaseChatBarMoreView *)moreView{
////    NoPushRedPackageVC *vc = [NoPushRedPackageVC new];
////    vc.name1 = self.titleName;
////    vc.delegate = self;
////    [self presentViewController:vc animated:YES completion:nil];
//
//
//}

#pragma mark - 转账记录
- (void)moreViewRedPackageNoPushAction:(EaseChatBarMoreView *)moreView{

    ZCZTransferMoneyController *vc = [[ZCZTransferMoneyController alloc]init];
    vc.transferMoneyId = self.peopleModel.userid;
    [self.navigationController pushViewController:vc animated:YES];
}


//自己发红包的红包界面点击事件
-(void)transferValue:(id<IMessageModel>)value{
     NSString *name = [MyTool GetInfoWith:@"username"];
    self.value1 = value;
    LPRedPackageModelDetail *model = [[LPRedPackageModelDetail alloc]initWithString:value.message.ext[@"redBagInfo"] error:nil];
   [self showHudInView:self.view hint:@"正在加载"];
     __weak typeof(self) weakself = self;
    [MyAPI AppNoPushRedPackageRabFilterWithRedBagId:model.redid WithLoginName:name WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakself hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        NSString *data1 = @"";
        if ([retmodel.retData isKindOfClass:[NSString class]]) {
            data1 = retmodel.retData;
        } else if (retmodel.retData) {
            data1 = [MyTool dictionaryToJson:retmodel.retData];
        }
        NoPushRPModel *model = [[NoPushRPModel alloc]initWithString:data1 error:nil];
        if ([result boolValue] == YES){
            if ([model.mark isEqualToString:@"2"]) {
                NoPushRPDetail *vc = [NoPushRPDetail new];
                vc.name =model.data.sendNickName;
                vc.msg = value.message.ext[@"messageinfo"];
                vc.mark = @"2";
                vc.iconImage = model.data.sendHead;
                vc.modalPresentationStyle = UIModalPresentationFullScreen;
                [weakself presentViewController:vc animated:YES completion:nil];
            }else{
                NoPushRPDetail *vc = [NoPushRPDetail new];
                vc.name =model.data.sendNickName;
                vc.msg = value.message.ext[@"messageinfo"];
                vc.iconImage = model.data.sendHead;
                vc.mark = @"0";
                vc.money = model.data.money;
                vc.timeString = model.data.updTime;
                vc.iconImage1 = model.data.getHead;
                vc.otherName = self.nickName;
                vc.modalPresentationStyle = UIModalPresentationFullScreen;
                [weakself presentViewController:vc animated:YES completion:nil];
            }
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
         [weakself hideHud];
    }];
}
//别人发红包的红包界面点击事件
-(void)RadRedPackageClick:(id<IMessageModel>)value{
    NSString *name = [MyTool GetInfoWith:@"username"];
    self.value1 = value;
    LPRedPackageModelDetail *model = [[LPRedPackageModelDetail alloc]initWithString:value.message.ext[@"redBagInfo"] error:nil];
    [self showHudInView:self.view hint:@"正在加载"];
    __weak typeof(self) weakself = self;
    [MyAPI AppNoPushRedPackageRabFilterWithRedBagId:model.redid WithLoginName:name WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakself hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        if ([result boolValue] == YES){
            weakself.value1 = value;
            NSString *data1 = @"";
            if ([retmodel.retData isKindOfClass:[NSString class]]) {
                data1 = retmodel.retData;
            } else if (retmodel.retData) {
                data1 = [MyTool dictionaryToJson:retmodel.retData];
            }
            NoPushRPModel *model = [[NoPushRPModel alloc]initWithString:data1 error:nil];
            weakself.model1 = model;
            NSString *nickName = [MyTool GetInfoWith:@"nickname"];
            NSString *username = [MyTool GetInfoWith:@"username"];
            NSString *nameContent = @"";
            if (![MyTool JudgeIsEmpty:nickName]) {
                nameContent = nickName;
            }else{
                 nameContent = username;
            }
            weakself.sendNickName = model.data.sendNickName;
            if ([model.mark isEqualToString:@"3"]) {
                [weakself RabRedPackage];
                weakself.nickNameLabel.text = model.data.sendNickName;
                
                if (![MyTool JudgeIsEmpty:model.data.sendWord]) {
                    weakself.msgLabel.text = model.data.sendWord;
                }else{
                     weakself.msgLabel.text = @"恭喜发财，大吉大利";
                }
                NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,model.data.sendHead]];
                [weakself.headIcon sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            }else{
                NoPushRPDetail *vc = [NoPushRPDetail new];
                vc.name =model.data.sendNickName;
                vc.msg = value.message.ext[@"messageinfo"];
                vc.iconImage = model.data.sendHead;
                vc.mark = @"0";
                vc.money = model.data.money;
                vc.timeString = model.data.updTime;
                vc.iconImage1 = model.data.getHead;
                vc.otherName = nameContent;
                vc.modalPresentationStyle = UIModalPresentationFullScreen;
                [weakself presentViewController:vc animated:YES completion:nil];

            }
            
            
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
         [weakself hideHud];
    }];
}

//抢红包视图
-(void)RabRedPackage{
    [self.chatToolbar endEditing:YES];
    if (self.conversation.type==EMConversationTypeChat) {
        self.tableView.frame = CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT-self.chatToolbar.frame.size.height);
    }
    else
    {
        self.tableView.frame = CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT-66-SCREEN_NavigationBarHeight);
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
        make.top.equalTo(self.redPackageView).offset(0);
        make.left.bottom.equalTo(self.redPackageView);
        make.right.equalTo(self.redPackageView).offset(0);
        
    }];
    UIButton *btn1 = [[UIButton alloc]init];
    
    [btn1 addTarget:self action:@selector(action1) forControlEvents:UIControlEventTouchUpInside];
    [self.redPackageView addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self.redPackageView);
        make.height.width.mas_equalTo(60);
    }];
    UIView *view1 = [[UIView alloc]init];
    [self.redPackageView addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.redPackageView).offset(rpHeight*0.557);
        make.centerX.equalTo(self.redPackageView);
        make.width.height.mas_equalTo(rpHeight*0.2308);
    }];
    
    //红包上面的开
    UIImageView *img2 = [[UIImageView alloc]init];
    img2.image = [UIImage imageNamed:@"111开"];
    [view1 addSubview:img2];
    self.zhuan = img2;
    [img2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.redPackageView).offset(rpHeight*0.557);
        make.centerX.equalTo(self.redPackageView);
        make.width.height.mas_equalTo(rpHeight*0.2308);
    }];
    //头像
    UIImageView *headImg = [[UIImageView alloc]init];
    NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,@"/uploadImg/hb1.png"]];
    [headImg sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    [self.redPackageView addSubview:headImg];
    self.headIcon = headImg;
    [headImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.redPackageView).offset(rpHeight*0.0923);
        make.centerX.equalTo(self.redPackageView);
        make.width.height.mas_equalTo(rpHeight*0.1154);
    }];
    headImg.layer.cornerRadius = 5;
    headImg.layer.masksToBounds = YES;
    //昵称
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = @"";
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
        make.centerX.equalTo(self.redPackageView);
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
        make.centerX.equalTo(self.redPackageView);
        make.width.mas_lessThanOrEqualTo(self.redPackageView.mas_width).offset(-32);
        
    }];
    UILabel *label3 = [[UILabel alloc]init];
    label3.text = @"恭喜发财，大吉大利";
    self.msgLabel = label3;
    label3.font = [MyTool FONT:20];
    label3.numberOfLines = 2;
    label3.adjustsFontSizeToFitWidth = YES;
    label3.minimumScaleFactor = 0.65f;
    label3.lineBreakMode = NSLineBreakByWordWrapping;
    label3.textColor  =[UIColor colorWithRed:255/255.0 green:226/255.0 blue:177/255.0 alpha:1.0];
    [self.redPackageView addSubview:label3];
    [label3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label2.mas_bottom).offset(rpHeight*0.0807);
        make.centerX.equalTo(self.redPackageView);
        make.width.mas_lessThanOrEqualTo(self.redPackageView.mas_width).offset(-32);
        
    }];
    //抢红包视图上面的点击事件
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 addTarget:self action:@selector(RabRPAction) forControlEvents:UIControlEventTouchUpInside];
    [self.redPackageView addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.redPackageView).offset(rpHeight*0.4615);
        make.centerX.equalTo(self.redPackageView);
        make.width.height.mas_equalTo(rpHeight*0.3846);
        
    }];
    self.kaiBtn = btn2;
    UILabel *label4 = [[UILabel alloc]init];
    label4.text = @"查看领取详情>";
    label4.textAlignment = NSTextAlignmentCenter;
    label4.textColor = [UIColor colorWithRed:255/255.0 green:226/255.0 blue:177/255.0 alpha:1.0];
    [self.redPackageView addSubview:label4];
    [label4 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.redPackageView.mas_bottom).offset(-rpHeight*0.0692);
        make.centerX.equalTo(self.redPackageView);
        make.width.mas_equalTo(self.redPackageView.mas_width);
    }];
    UIButton *btn3 = [[UIButton alloc]init];
    [btn3 addTarget:self action:@selector(lookDetail) forControlEvents:UIControlEventTouchUpInside];
    [self.redPackageView addSubview:btn3];
    [btn3 mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.bottom.equalTo(self.redPackageView.mas_bottom).offset(-rpHeight*0.0692);
        make.centerX.equalTo(self.redPackageView);
        make.height.mas_equalTo(rpHeight*0.1138);
        make.width.mas_equalTo(self.redPackageView.mas_width);
    }];
    
}

//红包界面查看详情
-(void)lookDetail{
    NoPushRPDetail *vc = [NoPushRPDetail new];
    vc.name =self.model1.data.sendNickName;
    vc.msg = self.value1.message.ext[@"messageinfo"];
    vc.mark = @"2";
    vc.iconImage = self.model1.data.sendHead;
    vc.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:vc animated:YES completion:nil];
}

//红包界面上的取消视图
-(void)action1{
    [self.gragView removeFromSuperview];
    self.gragView = nil;
    self.redPackageView = nil;
    [self.chatToolbar endEditing:YES];
    if (self.conversation.type==EMConversationTypeChat) {
        self.tableView.frame = CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT-self.chatToolbar.frame.size.height);
    }
    else
    {
         self.tableView.frame = CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT-66-SCREEN_NavigationBarHeight);
    }
}

//红包界面上的抢红包
-(void)RabRPAction{
    CABasicAnimation* rotationAnimation;
    rotationAnimation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.y"];
    rotationAnimation.toValue = [NSNumber numberWithFloat: M_PI * 2.0 ];
    rotationAnimation.duration = 3;
    rotationAnimation.cumulative = YES;
    rotationAnimation.repeatCount = MAXFLOAT;
    self.zhuan.image = [UIImage imageNamed:@"22开(1)@2x"];
    [self.zhuan.layer addAnimation:rotationAnimation forKey:@"rotationAnimation"];
    [self.kaiBtn setEnabled:NO];
    
    NSString *name = [MyTool GetInfoWith:@"username"];
   
    LPRedPackageModelDetail *model = [[LPRedPackageModelDetail alloc]initWithString:self.value1.message.ext[@"redBagInfo"] error:nil];
    __weak typeof(self) weakself = self;
    [MyAPI AppNoPushRabRedPackageWithRedBagId:model.redid WithLoginName:name WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        
        [self hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        NSString *data1 = dic[@"data"];
        NoPushRPModelDetail *model = [[NoPushRPModelDetail alloc]initWithString:data1 error:nil];
        if ([result boolValue] == YES){
            NSString *nickName = [MyTool GetInfoWith:@"nickname"];
            NSString *username = [MyTool GetInfoWith:@"username"];
            NSString *phone = [MyTool GetInfoWith:@"phone"];
            NSString *nameContent = @"";
            if (![MyTool JudgeIsEmpty:nickName]) {
                nameContent = nickName;
            }else{
                nameContent = username;
            }
            
            NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:@"perrab",@"msgType",username,@"name",weakself.sendNickName,@"names",nickName,@"nickname",phone,@"phone",nil];
            [weakself sendTextMessage:[NSString stringWithFormat:@"%@的红包被领取",self.sendNickName] withExt:params];
            [weakself action1];
            NoPushRPDetail *vc = [NoPushRPDetail new];
            vc.name =model.sendNickName;
            vc.msg = self.value1.message.ext[@"messageinfo"];
            vc.iconImage = model.sendHead;
            vc.mark = @"0";
            vc.money = [NSString stringWithFormat:@"%.2f",[model.money floatValue]];
            vc.timeString = model.updTime;
            vc.iconImage1 = model.getHead;
            vc.otherName = nameContent;
            vc.modalPresentationStyle = UIModalPresentationFullScreen;
            [weakself presentViewController:vc animated:YES completion:nil];
        }

    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
          [self hideHud];
    }];
}

- (BOOL)isNoPushOneToOneRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController
                                                     messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString: @"perredbag"] && messageModel.isSender) {
     
        return YES;
    }
    return flag;
}

- (BOOL)isNoPushOneToOneSenderRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController
                                                           messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString: @"perredbag"] && !messageModel.isSender) {
     
        return YES;
    }
    return flag;
}
-(BOOL)isNoPushOneToOneRabRedPackageMessageFormessageViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString: @"perrab"] ) {
        
        return YES;
    }
    return flag;
}
-(BOOL)isTranforMoneyViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString:@"turn"] && !messageModel.isSender) {
        
        return YES;
    }
    return flag;
}
-(BOOL)isTranforMoney1ViewController:(EaseMessageViewController *)viewController messageModel:(id<IMessageModel>)messageModel{
    BOOL flag = NO;
    if ([[messageModel.message.ext objectForKey:@"msgType"] isEqualToString:@"turn"] && messageModel.isSender) {
        
        return YES;
    }
    return flag;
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
{      NSString *username = self.userModel.userid;
       NSString *userName = messageModel.nickname;
    if ([userName isEqualToString:username]) {
//        PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//        vc.username = username;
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
//                vc.chatType = @"chat";
//                [self.navigationController pushViewController:vc animated:YES];
                break;
            }
        }
        if (isFriend == NO) {
//            PeopleInfoViewController *vc= [[PeopleInfoViewController alloc]init];
//            vc.username = userName;
//           vc.chatType = @"chat";
//            if ([userName isEqualToString:@"001"] || [userName isEqualToString:@"002"]) {
//                
//            }else{
//               [self.navigationController pushViewController:vc animated:YES];
//            }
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
            __weak ChatViewController* weakSelf = self;
           
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                EMError *error = nil;
                EMGroup *group = [[EMClient sharedClient].groupManager fetchGroupInfo:chatGroup.groupId includeMembersList:YES error:&error];
                dispatch_async(dispatch_get_main_queue(), ^{
                    __strong ChatViewController *strongSelf = weakSelf;
                    if (strongSelf) {
                        [strongSelf hideHud];
                        if (error) {
                            UIAlertController *alertView = [UIAlertController alertControllerWithTitle:@"Error" message:[NSString stringWithFormat:@"Fetching group members failed [%@]", error.errorDescription] preferredStyle:UIAlertControllerStyleAlert];
                            [alertView addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
                            [strongSelf presentViewController:alertView animated:YES completion:nil];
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
-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
       [[ChatDemoHelper shareHelper] asyncConversationFromDB];
}
@end
