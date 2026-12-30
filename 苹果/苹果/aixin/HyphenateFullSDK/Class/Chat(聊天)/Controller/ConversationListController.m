//
//  ConversationListController.m
//  hongbao
//
//  Created by luoping on 2017/2/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ConversationListController.h"
#import "ChatViewController2.h"
#import "ChatViewController.h"
#import "ChatRoomModel.h"
#import "ChatViewController2.h"
#import "UserProfileManager.h"
#import "RealtimeSearchUtil.h"
#import "MyAPI.h"
#import "ChatDemoHelper.h"
#import "PeoPleInfo.h"
#import "AdminViewController.h"
@interface ConversationListController ()<EaseConversationListViewControllerDelegate, EaseConversationListViewControllerDataSource,UITextFieldDelegate>
@property (nonatomic,strong)NSArray *arr1;
@property (nonatomic, strong) UIView *networkStateView;
@property (nonatomic,strong)NSDictionary *dic;
@property (nonatomic,copy)NSString *lastMsg;
@property (nonatomic,strong)NSMutableArray *msgArray;
@property (nonatomic,assign)BOOL isDis;
@property (nonatomic,assign)BOOL isCTR;


@property (nonatomic,strong) UITextField * searchBar;
@end

@implementation ConversationListController
-(NSArray *)arr1{
    if (_arr1 == nil) {
        _arr1 = [[NSArray alloc]init];
    }
    return _arr1;
}

-(instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notAction:) name:@"roomOfUser" object:nil];
    }
    return self;
}

-(NSMutableArray *)msgArray{
    if (_msgArray == nil) {
        _msgArray = [[NSMutableArray alloc]init];
    }
    return _msgArray;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self refreshDataSource];
}

-(UISearchBar *)searchBar{
    if (!_searchBar) {
        _searchBar = [[UITextField alloc]initWithFrame:CGRectMake(15, 10, SCREEN_WIDTH-30, 30)];
        _searchBar.backgroundColor = [UIColor whiteColor];
        _searchBar.layer.masksToBounds = YES;
        _searchBar.layer.cornerRadius = 15;
        _searchBar.font = [UIFont systemFontOfSize:13];
        _searchBar.textColor = DH_Color_UIColorFromRGB(0x333333);
        _searchBar.textAlignment = NSTextAlignmentCenter;
        _searchBar.placeholder = @"搜索手机号";
        _searchBar.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索手机号" attributes:@{NSForegroundColorAttributeName: DH_Color_UIColorFromRGB(0x999999)}];
        _searchBar.returnKeyType = UIReturnKeySearch;
        _searchBar.userInteractionEnabled = NO;
        _searchBar.enabled = NO;
        _searchBar.delegate = self;
    }
    return _searchBar;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    NSLog(@"===textFieldShouldReturn");
    if (textField.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入手机号"];
        return NO;
    }
    [textField resignFirstResponder];
    return YES;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self config];

    self.showRefreshHeader = YES;
    self.delegate = self;
    self.dataSource = self;
    [self networkStateView];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(deleteAllMsgData:) name:mainNoti_PromotionAgency_DeleteAllMsgData object:nil];
    [self saveAllFriendMsg];
    
    self.view.backgroundColor = DH_Color_UIColorFromRGB(0xf7f7f7);
    //[self.view addSubview:self.searchBar];
}

#pragma mark - 保存所有好友信息
-(void)saveAllFriendMsg{
    {
       NSArray *idsArr = [[EMClient sharedClient].contactManager getContacts];

        if ([MyTool isObjectNULL:idsArr] || idsArr.count == 0) {
            
        }else{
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
                NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
                NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
                NSLog(@"---------%@",dic);
                
                if ([result isEqualToString:@"0"]){
                    NSArray <ZCZPeopleHXModel *> *peopleMsgArr = [ZCZPeopleHXModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
                    [peopleMsgArr enumerateObjectsUsingBlock:^(ZCZPeopleHXModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:obj];
                        [MyTool savePeopleMsg:model AndHomeId:model.userid];
                    }];
                }else{
                    
                    [MBProgressHUD showError:message];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                
            }];
        }
    }
}

-(void)notAction:(NSNotification *)not{
    NSLog(@"我接受到了自己房间的通知");
    self.arr1 = not.userInfo[@"value"];
    self.showRefreshHeader = YES;
    self.delegate = self;
    self.dataSource = self;
    [self networkStateView];
}

#pragma mark - 清除所有的会话数据
-(void)deleteAllMsgData:(NSNotification *)not{
    self.dic = not.userInfo[@"value"];
    NSLog(@"txrefresh10");
    [self tableViewDidTriggerHeaderRefresh];
    self.showRefreshHeader = YES;
    self.delegate = self;
    self.dataSource = self;
    [self networkStateView];
    NSLog(@"txrefresh11");
    [self tableViewDidTriggerHeaderRefresh];
    [self removeEmptyConversationsFromDB];
}

-(void)config{
    self.showRefreshHeader = YES;
    self.title = @"消息";
    self.tableView.enablePlaceHolderView = YES;
    self.lastMsg = @"";
    self.tabBarController.tabBar.backgroundColor = [UIColor whiteColor];
    self.isCTR = NO;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)removeEmptyConversationsFromDB
{
    NSArray *conversations = [[EMClient sharedClient].chatManager getAllConversations];
    NSMutableArray *needRemoveConversations;
    for (EMConversation *conversation in conversations) {
        if (!conversation.latestMessage || (conversation.type == EMConversationTypeChatRoom)) {
            if (!needRemoveConversations) {
                needRemoveConversations = [[NSMutableArray alloc] initWithCapacity:0];
            }
            [needRemoveConversations addObject:conversation];
        }
    }
    if (needRemoveConversations && needRemoveConversations.count > 0) {
        [[EMClient sharedClient].chatManager deleteConversations:needRemoveConversations isDeleteMessages:YES completion:nil];
    }
}

#pragma mark - getter

- (UIView *)networkStateView
{
    if (_networkStateView == nil) {
        _networkStateView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.tableView.frame.size.width, 44)];
        _networkStateView.backgroundColor = [UIColor colorWithRed:255 / 255.0 green:199 / 255.0 blue:199 / 255.0 alpha:0.5];
        
        UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(10, (_networkStateView.frame.size.height - 20) / 2, 20, 20)];
        imageView.image = [UIImage imageNamed:@"messageSendFail"];
        [_networkStateView addSubview:imageView];
        
        UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(imageView.frame) + 5, 0, _networkStateView.frame.size.width - (CGRectGetMaxX(imageView.frame) + 15), _networkStateView.frame.size.height)];
        label.font = [UIFont systemFontOfSize:15.0];
        label.textColor = [UIColor grayColor];
        label.backgroundColor = [UIColor clearColor];
        label.text = NSLocalizedString(@"network.disconnection", @"Network disconnection");
        [_networkStateView addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.right.bottom.equalTo(_networkStateView);
            make.left.equalTo(imageView.mas_right).offset(5);
            
        }];
    }
    return _networkStateView;
}
#pragma mark - EaseConversationListViewControllerDelegate
- (void)conversationListViewController:(EaseConversationListViewController *)conversationListViewController
            didSelectConversationModel:(id<IConversationModel>)conversationModel
{
    NSLog(@"-------%@",conversationModel);
    NSString *roomid = conversationModel.conversation.conversationId;
    if ([conversationModel.conversation.conversationId isEqualToString: @"admin"]) {
        AdminViewController *chatVC = [[AdminViewController alloc]initWithConversationChatter:roomid conversationType:EMConversationTypeChat];
        NSString *nickName = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@nickName",roomid]];
        chatVC.titleName =  roomid;
        chatVC.nickName =nickName;
        [self.navigationController pushViewController:chatVC animated:YES];

    }else{
        if (conversationModel.conversation.type == EMConversationTypeChatRoom) {
            
            //界面的跳转
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:roomid conversationType:EMConversationTypeChatRoom];
            chatVC.roomId = roomid;
            [self.navigationController pushViewController:chatVC animated:YES];
        }else{
            NSString *roomid = conversationModel.conversation.conversationId;
            ChatViewController *chatVC = [[ChatViewController alloc]initWithConversationChatter:roomid conversationType:EMConversationTypeChat];
            NSString *nickName = [MyTool GetInfoWith:[NSString stringWithFormat:@"%@nickName",roomid]];
            chatVC.titleName =  [roomid stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
            chatVC.nickName =nickName;
            [self.navigationController pushViewController:chatVC animated:YES];
        }
    }
}

#pragma mark - EaseConversationListViewControllerDataSource
- (id<IConversationModel>)conversationListViewController:(EaseConversationListViewController *)conversationListViewController
                                    modelForConversation:(EMConversation *)conversation
{
    EaseConversationModel *model = [[EaseConversationModel alloc] initWithConversation:conversation];
    if (model.conversation.type == EMConversationTypeChat) {
            UserProfileEntity *profileEntity = [[UserProfileManager sharedInstance] getUserProfileByUsername:conversation.conversationId];
        
            if (profileEntity) {
                model.title = profileEntity.nickname == nil ? profileEntity.username : profileEntity.nickname;
                model.avatarURLPath = profileEntity.imageUrl;
            }
        
    } else if (model.conversation.type == EMConversationTypeGroupChat) {
        NSString *imageName = @"groupPublicHeader";
//        if (![conversation.ext objectForKey:@"subject"])
//        {
            NSArray *groupArray = [[EMClient sharedClient].groupManager getJoinedGroups];
            for (EMGroup *group in groupArray) {
                if ([group.groupId isEqualToString:conversation.conversationId]) {
                    NSMutableDictionary *ext = [NSMutableDictionary dictionaryWithDictionary:conversation.ext];
                    
                    NSLog(@"%@",group.groupId);
                       NSLog(@"%@",conversation.ext);
                    
                    [ext setObject:group.groupId forKey:@"subject"];
                    [ext setObject:[NSNumber numberWithBool:group.isPublic] forKey:@"isPublic"];
                    conversation.ext = ext;
                    break;
                }
            }
//        }
        NSDictionary *ext = conversation.ext;
        model.title = [ext objectForKey:@"subject"];
        
        imageName = [[ext objectForKey:@"isPublic"] boolValue] ? @"groupPublicHeader" : @"groupPrivateHeader";
        model.avatarImage = [UIImage imageNamed:imageName];
    }
    return model;
}

-(void)getM:(EMConversation *)conv withM:(NSString *)msgId{
    [conv loadMessagesStartFromId:msgId count:1 searchDirection:EMMessageSearchDirectionUp completion:^(NSArray *aMessages, EMError *aError) {
        if (!aError && [aMessages count]) {
            EMMessage * msg = [aMessages firstObject];
            NSLog(@"=====aMessages:%@,%@",conv.conversationId,msg.ext);
            if ([[msg.ext objectForKey:@"pushmsg"] integerValue] == 1) {
                [self getM:conv withM:msg.messageId];
            }else{

            }
        }
    }];
}

- (NSAttributedString *)conversationListViewController:(EaseConversationListViewController *)conversationListViewController
                latestMessageTitleForConversationModel:(id<IConversationModel>)conversationModel 
{
    EMMessage *lastMessage = [conversationModel.conversation latestMessage];
    self.isCTR = NO;
    NSMutableAttributedString *attributedStr = [[NSMutableAttributedString alloc] initWithString:@""];
    
    //[self getM:conversationModel.conversation withM:lastMessage.messageId];
//    [self archiver:lastMessage];
//    [self fanarchiver:lastMessage.conversationId];
//    return attributedStr;
    if (lastMessage) {
        NSString *latestMessageTitle = @"";
        
        EMMessageBody *messageBody = lastMessage.body;
        
        switch (messageBody.type) {
            case EMMessageBodyTypeImage:{
                latestMessageTitle = NSLocalizedString(@"message.image1", @"[image]");
            } break;
            case EMMessageBodyTypeText:{
                // 表情映射。
                NSString *didReceiveText = [EaseConvertToCommonEmoticonsHelper
                                            convertToSystemEmoticons:((EMTextMessageBody *)messageBody).text];
                latestMessageTitle = didReceiveText;
                NSLog(@"===lastMessage:%@,%@",lastMessage.ext[@"msgType"],didReceiveText);
                if ([lastMessage.ext objectForKey:MESSAGE_ATTR_IS_BIG_EXPRESSION]) {
                    latestMessageTitle = @"[动画表情]";
                }
            } break;
            case EMMessageBodyTypeVoice:{
                latestMessageTitle = NSLocalizedString(@"message.voice1", @"[voice]");
            } break;
            case EMMessageBodyTypeLocation: {
                latestMessageTitle = NSLocalizedString(@"message.location1", @"[location]");
            } break;
            case EMMessageBodyTypeVideo: {
                latestMessageTitle = NSLocalizedString(@"message.video1", @"[video]");
            } break;
            case EMMessageBodyTypeFile: {
                latestMessageTitle = NSLocalizedString(@"message.file1", @"[file]");
            } break;
            default: {
            } break;
        }
        
        
        // || lastMessage.direction == EMMessageDirectionSend
        if (lastMessage.direction == EMMessageDirectionReceive || lastMessage.direction == EMMessageDirectionSend) {
            NSString *from = lastMessage.from;
            UserProfileEntity *profileEntity = [[UserProfileManager sharedInstance] getUserProfileByUsername:from];
            if (profileEntity) {
              from = profileEntity.nickname == nil ? profileEntity.username : profileEntity.nickname;
                
            }
            
            NSString *msgType = [NSString stringWithFormat:@"%@",[lastMessage.ext objectForKey:@"msgType"]];
            
            if ([lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg]){
                from = lastMessage.ext[@"name"];
            }else if ([lastMessage.ext[@"msgType"] isEqualToString:@"basiccrowdcbag"]){
                from = lastMessage.ext[@"nickName"];
            }else if ([lastMessage.ext[@"msgType"] isEqualToString:@"expireremind"]){
                from = @"系统通知";
            }else if ([lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg_recharge]||[lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg_turn]||[lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg_withdrawal]){
                [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel_Main object:nil userInfo:nil];
            }else{
                from = [MyTool JudgeIsEmpty:lastMessage.ext[@"nickname"]] ? lastMessage.ext[@"username"] : lastMessage.ext[@"nickname"];
                if ([lastMessage.from isEqualToString:@"admin"]) {
                    from = @"提示";
                }
            }
            NSString *username = [MyTool GetInfoWith:@"username"];
            //判断是抢的消息
      
       
            
            if([msgType isEqualToString:HX_redMsg_returngo] || [msgType isEqualToString:HX_redMsg_rabend] || [msgType isEqualToString:HX_redMsg_rab] ||[msgType isEqualToString:HX_redMsg_punishment] || [msgType isEqualToString:HX_redMsg_welfare]) {
                
                if (![username isEqualToString:lastMessage.ext[@"loginName"]] && ![username isEqualToString:lastMessage.ext[@"sendLoginName"]]) {
                     __weak typeof(self) weakself = self;
//                    [conversationModel.conversation markMessageAsReadWithId:conversationModel.conversation.latestMessage.messageId error:nil];
                   [conversationModel.conversation markMessageAsReadWithId:conversationModel.conversation.latestMessage.messageId];
                    NSArray *aMessages =  [conversationModel.conversation loadMoreMessagesWithType:EMMessageBodyTypeText before:-1 limit:10 from:nil direction:EMMessageSearchDirectionUp];
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUnreadMessageCount" object:nil];
                        for (int i=(int)aMessages.count-1; i<aMessages.count; i--) {
                            EMMessage *msg1 = aMessages[i];
                            NSString *didReceiveText = [EaseConvertToCommonEmoticonsHelper
                                                        convertToSystemEmoticons:((EMTextMessageBody *)msg1.body).text];

                            if([weakself isBoolRabMessage:msg1]){
                                
                 
                              
                                weakself.lastMsg = didReceiveText;
                                NSString *from1 =  msg1.from;
                                if ([msg1.ext[@"msgType"] isEqualToString:HX_redMsg]){
                                    from1 = msg1.ext[@"name"];
                                    if ([MyTool JudgeIsEmpty:from]) {
                                        from = @"提示";
                                    }
                                }else if ([msg1.ext[@"msgType"] isEqualToString:@"basiccrowdcbag"]){
                                    from1 = msg1.ext[@"nickName"];
                                    if ([MyTool JudgeIsEmpty:from]) {
                                        from = @"提示";
                                    }
                                }else if ([msg1.ext[@"msgType"] isEqualToString:@"expireremind"]){
                                    from1 = @"系统通知";
                                }else if([msg1.ext[@"msgType"] isEqualToString:HX_redMsg_rab] && [msg1.ext[@"loginName"] isEqualToString:username]){
                                    from = @"提示";
                                    latestMessageTitle = @"你领取了本房间的红包";
                                    break;
                                }
                                else{
                                   
                                    from1 =  [MyTool JudgeIsEmpty:msg1.ext[@"nickname"]] ? msg1.ext[@"username"] : msg1.ext[@"nickname"];
                                    if ([MyTool JudgeIsEmpty:from]) {
                                        from = @"提示";
                                    }
                                }
                                    latestMessageTitle=[NSString stringWithFormat:@"%@", weakself.lastMsg];
                                    self.isCTR = YES;
                                    break;
                            }else{
                                self.isCTR = NO;
                            }
                        }
                }else{
                    from = @"提示";
                    if([lastMessage.ext[@"loginName"] isEqualToString:username]){
                        latestMessageTitle = @"你领取了本房间的红包";
                    }else{
                        latestMessageTitle = [NSString stringWithFormat:@"%@领取了你的红包", lastMessage.ext[@"getUser"]];
                    }
                }
            }else{
                
            }
            if ([lastMessage.from isEqualToString:@"admin"]) {
                from = @"提示";
            }
            if (self.isCTR==NO) {
//                 latestMessageTitle = [NSString stringWithFormat:@"%@: %@", from, latestMessageTitle];
//                 latestMessageTitle = [NSString stringWithFormat:@"%@", latestMessageTitle];
            }
            
            //个人对个人
            if ([lastMessage.ext[@"msgType"] isEqualToString:@"perrab"]){
                 if([lastMessage.ext[@"name"] isEqualToString:username]){
                     latestMessageTitle = [NSString stringWithFormat:@"你领取了%@的红包", lastMessage.ext[@"names"]];
                 }else{
                     NSString *nameContent = @"";
                     if (![MyTool JudgeIsEmpty:lastMessage.ext[@"nickname"]]) {
                         nameContent = lastMessage.ext[@"nickname"];
                     }else{
                         nameContent = lastMessage.ext[@"name"];
                     }
                      latestMessageTitle = [NSString stringWithFormat:@"%@领取了你的红包", nameContent];
                 }
            }
            if ([MyTool JudgeIsEmpty:from]) {
                from = @"提示";

                latestMessageTitle = [NSString stringWithFormat:@"%@",latestMessageTitle];
            }
        }
     
        NSDictionary *ext = conversationModel.conversation.ext;
        if (ext && [ext[kHaveUnreadAtMessage] intValue] == kAtAllMessage) {
            latestMessageTitle = [NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"group.atAll", nil), latestMessageTitle];
            attributedStr = [[NSMutableAttributedString alloc] initWithString:latestMessageTitle];
            [attributedStr setAttributes:@{NSForegroundColorAttributeName : [UIColor colorWithRed:1.0 green:.0 blue:.0 alpha:0.5]} range:NSMakeRange(0, NSLocalizedString(@"group.atAll", nil).length)];
            
        }
        else if (ext && [ext[kHaveUnreadAtMessage] intValue] == kAtYouMessage) {
            latestMessageTitle = [NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"group.atMe", @"[Somebody @ me]"), latestMessageTitle];
            attributedStr = [[NSMutableAttributedString alloc] initWithString:latestMessageTitle];
            [attributedStr setAttributes:@{NSForegroundColorAttributeName : [UIColor colorWithRed:1.0 green:.0 blue:.0 alpha:0.5]} range:NSMakeRange(0, NSLocalizedString(@"group.atMe", @"[Somebody @ me]").length)];
        }
        else {
            if ([latestMessageTitle containsString:@"(null)"]) {
                [latestMessageTitle stringByReplacingOccurrencesOfString:@"(null)" withString:@"提示"];
            }
            attributedStr = [[NSMutableAttributedString alloc] initWithString:latestMessageTitle];
        }
    }
    NSLog(@"======attributedStr:%@,%@",attributedStr,[attributedStr mj_keyValues]);
    return attributedStr;
}
//-(void)archiver:(EMMessage *)m
//{
//
//    //准备路径:
//    NSString *path = NSHomeDirectory();
//    NSLog(@"%@",path);
//
//    path = [path stringByAppendingPathComponent:@"singeGirl.txt"];
//    //1:准备存储数据的对象
//    NSMutableData *data = [NSMutableData data];
//    //2:创建归档对象
//    NSKeyedArchiver *archiver = [[NSKeyedArchiver alloc] initForWritingWithMutableData:data];
//    //3:开始归档
//    [archiver encodeObject:m forKey:m.conversationId];
//    //4:完成归档
//    [archiver finishEncoding];
//    //5:写入文件当中
//    BOOL result = [data writeToFile:path atomically:YES];
//    if (result) {
//        NSLog(@"归档成功:%@",path);
//    }else
//    {
//        NSLog(@"归档不成功!!!");
//    }
//
//}
////---  反归档/反序列化/解码/解档 ----
//-(EMMessage *)fanarchiver:(NSString *)convId{
//    //准备解档路径
//    NSString *path = NSHomeDirectory();
//    NSLog(@"%@",path);
//
//    path = [path stringByAppendingPathComponent:@"singeGirl.txt"];
//    NSData *myData = [NSData dataWithContentsOfFile:path];
//    //创建反归档对象
//    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingWithData:myData];
//    //反归档
//    EMMessage * m = [unarchiver decodeObjectForKey:convId];
//    //完成反归档
//    [unarchiver finishDecoding];
//    //测试
//    NSLog(@"fanarchiver:%@",m);
//    return m;
//}

- (void)conversationListViewController:(EaseConversationListViewController *)conversationListViewController
latestMessageTitleForConversationModel:(id<IConversationModel>)conversationModel withMessage:(EMMessage *)msg block:(void(^)(NSAttributedString * attr))messageBlock
{
    [conversationModel.conversation loadMessagesStartFromId:msg.messageId count:1 searchDirection:EMMessageSearchDirectionUp completion:^(NSArray *aMessages, EMError *aError) {
        NSLog(@"=====aError:%@",aError);
        if (!aError && [aMessages count]) {
            EMMessage * lastMessage = [aMessages firstObject];
            if ([[lastMessage.ext objectForKey:@"pushmsg"] integerValue] == 1) {
                [self conversationListViewController:conversationListViewController latestMessageTitleForConversationModel:conversationModel withMessage:lastMessage block:messageBlock];
            }else{
                NSLog(@"=====getpushMessage:%@",lastMessage.body);
                self.isCTR = NO;
                NSMutableAttributedString *attributedStr = [[NSMutableAttributedString alloc] initWithString:@""];
                
                if (lastMessage) {
                    NSString *latestMessageTitle = @"";
                    
                    EMMessageBody *messageBody = lastMessage.body;
                    
                    switch (messageBody.type) {
                        case EMMessageBodyTypeImage:{
                            latestMessageTitle = NSLocalizedString(@"message.image1", @"[image]");
                        } break;
                        case EMMessageBodyTypeText:{
                            // 表情映射。
                            NSString *didReceiveText = [EaseConvertToCommonEmoticonsHelper
                                                        convertToSystemEmoticons:((EMTextMessageBody *)messageBody).text];
                            latestMessageTitle = didReceiveText;
                            NSLog(@"===lastMessage:%@,%@",lastMessage.ext[@"message"],didReceiveText);
                            if ([lastMessage.ext objectForKey:MESSAGE_ATTR_IS_BIG_EXPRESSION]) {
                                latestMessageTitle = @"[动画表情]";
                            }
                        } break;
                        case EMMessageBodyTypeVoice:{
                            latestMessageTitle = NSLocalizedString(@"message.voice1", @"[voice]");
                        } break;
                        case EMMessageBodyTypeLocation: {
                            latestMessageTitle = NSLocalizedString(@"message.location1", @"[location]");
                        } break;
                        case EMMessageBodyTypeVideo: {
                            latestMessageTitle = NSLocalizedString(@"message.video1", @"[video]");
                        } break;
                        case EMMessageBodyTypeFile: {
                            latestMessageTitle = NSLocalizedString(@"message.file1", @"[file]");
                        } break;
                        default: {
                        } break;
                    }
                    
                    
                    // || lastMessage.direction == EMMessageDirectionSend
                    if (lastMessage.direction == EMMessageDirectionReceive || lastMessage.direction == EMMessageDirectionSend) {
                        NSString *from = lastMessage.from;
                        UserProfileEntity *profileEntity = [[UserProfileManager sharedInstance] getUserProfileByUsername:from];
                        if (profileEntity) {
                            from = profileEntity.nickname == nil ? profileEntity.username : profileEntity.nickname;
                            
                        }
                        
                        NSString *msgType = [NSString stringWithFormat:@"%@",[lastMessage.ext objectForKey:@"msgType"]];
                        
                        if ([lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg]){
                            from = lastMessage.ext[@"name"];
                        }else if ([lastMessage.ext[@"msgType"] isEqualToString:@"basiccrowdcbag"]){
                            from = lastMessage.ext[@"nickName"];
                        }else if ([lastMessage.ext[@"msgType"] isEqualToString:@"expireremind"]){
                            from = @"系统通知";
                        }else if ([lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg_recharge]||[lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg_turn]||[lastMessage.ext[@"msgType"] isEqualToString:HX_redMsg_withdrawal]){
                            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel_Main object:nil userInfo:nil];
                        }else{
                            from = [MyTool JudgeIsEmpty:lastMessage.ext[@"nickname"]] ? lastMessage.ext[@"username"] : lastMessage.ext[@"nickname"];
                            if ([lastMessage.from isEqualToString:@"admin"]) {
                                from = @"提示";
                            }
                        }
                        NSString *username = [MyTool GetInfoWith:@"username"];
                        //判断是抢的消息
                        
                        
                        
                        if([msgType isEqualToString:HX_redMsg_returngo] || [msgType isEqualToString:HX_redMsg_rabend] || [msgType isEqualToString:HX_redMsg_rab] ||[msgType isEqualToString:HX_redMsg_punishment] || [msgType isEqualToString:HX_redMsg_welfare]) {
                            
                            if (![username isEqualToString:lastMessage.ext[@"loginName"]] && ![username isEqualToString:lastMessage.ext[@"sendLoginName"]]) {
                                __weak typeof(self) weakself = self;
                                //                    [conversationModel.conversation markMessageAsReadWithId:conversationModel.conversation.latestMessage.messageId error:nil];
                                [conversationModel.conversation markMessageAsReadWithId:conversationModel.conversation.latestMessage.messageId];
                                NSArray *aMessages =  [conversationModel.conversation loadMoreMessagesWithType:EMMessageBodyTypeText before:-1 limit:10 from:nil direction:EMMessageSearchDirectionUp];
                                [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUnreadMessageCount" object:nil];
                                for (int i=(int)aMessages.count-1; i<aMessages.count; i--) {
                                    EMMessage *msg1 = aMessages[i];
                                    NSString *didReceiveText = [EaseConvertToCommonEmoticonsHelper
                                                                convertToSystemEmoticons:((EMTextMessageBody *)msg1.body).text];
                                    
                                    if([weakself isBoolRabMessage:msg1]){
                                        
                                        
                                        
                                        weakself.lastMsg = didReceiveText;
                                        NSString *from1 =  msg1.from;
                                        if ([msg1.ext[@"msgType"] isEqualToString:HX_redMsg]){
                                            from1 = msg1.ext[@"name"];
                                            if ([MyTool JudgeIsEmpty:from]) {
                                                from = @"提示";
                                            }
                                        }else if ([msg1.ext[@"msgType"] isEqualToString:@"basiccrowdcbag"]){
                                            from1 = msg1.ext[@"nickName"];
                                            if ([MyTool JudgeIsEmpty:from]) {
                                                from = @"提示";
                                            }
                                        }else if ([msg1.ext[@"msgType"] isEqualToString:@"expireremind"]){
                                            from1 = @"系统通知";
                                        }else if([msg1.ext[@"msgType"] isEqualToString:HX_redMsg_rab] && [msg1.ext[@"loginName"] isEqualToString:username]){
                                            from = @"提示";
                                            latestMessageTitle = @"你领取了本房间的红包";
                                            break;
                                        }
                                        else{
                                            
                                            from1 =  [MyTool JudgeIsEmpty:msg1.ext[@"nickname"]] ? msg1.ext[@"username"] : msg1.ext[@"nickname"];
                                            if ([MyTool JudgeIsEmpty:from]) {
                                                from = @"提示";
                                            }
                                        }
                                        latestMessageTitle=[NSString stringWithFormat:@"%@", weakself.lastMsg];
                                        self.isCTR = YES;
                                        break;
                                    }else{
                                        self.isCTR = NO;
                                    }
                                }
                            }else{
                                from = @"提示";
                                if([lastMessage.ext[@"loginName"] isEqualToString:username]){
                                    latestMessageTitle = @"你领取了本房间的红包";
                                }else{
                                    latestMessageTitle = [NSString stringWithFormat:@"%@领取了你的红包", lastMessage.ext[@"getUser"]];
                                }
                            }
                        }else{
                            
                        }
                        if ([lastMessage.from isEqualToString:@"admin"]) {
                            from = @"提示";
                        }
                        if (self.isCTR==NO) {
                            //                 latestMessageTitle = [NSString stringWithFormat:@"%@: %@", from, latestMessageTitle];
                            //                 latestMessageTitle = [NSString stringWithFormat:@"%@", latestMessageTitle];
                        }
                        
                        //个人对个人
                        if ([lastMessage.ext[@"msgType"] isEqualToString:@"perrab"]){
                            if([lastMessage.ext[@"name"] isEqualToString:username]){
                                latestMessageTitle = [NSString stringWithFormat:@"你领取了%@的红包", lastMessage.ext[@"names"]];
                            }else{
                                NSString *nameContent = @"";
                                if (![MyTool JudgeIsEmpty:lastMessage.ext[@"nickname"]]) {
                                    nameContent = lastMessage.ext[@"nickname"];
                                }else{
                                    nameContent = lastMessage.ext[@"name"];
                                }
                                latestMessageTitle = [NSString stringWithFormat:@"%@领取了你的红包", nameContent];
                            }
                        }
                        if ([MyTool JudgeIsEmpty:from]) {
                            from = @"提示";
                            
                            latestMessageTitle = [NSString stringWithFormat:@"%@",latestMessageTitle];
                        }
                    }
                    
                    NSDictionary *ext = conversationModel.conversation.ext;
                    if (ext && [ext[kHaveUnreadAtMessage] intValue] == kAtAllMessage) {
                        latestMessageTitle = [NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"group.atAll", nil), latestMessageTitle];
                        attributedStr = [[NSMutableAttributedString alloc] initWithString:latestMessageTitle];
                        [attributedStr setAttributes:@{NSForegroundColorAttributeName : [UIColor colorWithRed:1.0 green:.0 blue:.0 alpha:0.5]} range:NSMakeRange(0, NSLocalizedString(@"group.atAll", nil).length)];
                        
                    }
                    else if (ext && [ext[kHaveUnreadAtMessage] intValue] == kAtYouMessage) {
                        latestMessageTitle = [NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"group.atMe", @"[Somebody @ me]"), latestMessageTitle];
                        attributedStr = [[NSMutableAttributedString alloc] initWithString:latestMessageTitle];
                        [attributedStr setAttributes:@{NSForegroundColorAttributeName : [UIColor colorWithRed:1.0 green:.0 blue:.0 alpha:0.5]} range:NSMakeRange(0, NSLocalizedString(@"group.atMe", @"[Somebody @ me]").length)];
                    }
                    else {
                        if ([latestMessageTitle containsString:@"(null)"]) {
                            [latestMessageTitle stringByReplacingOccurrencesOfString:@"(null)" withString:@"提示"];
                        }
                        attributedStr = [[NSMutableAttributedString alloc] initWithString:latestMessageTitle];
                    }
                }
                messageBlock(attributedStr);
            }
        }else{
            messageBlock(nil);
        }
    }];
}
#pragma mark 最后一条消息
//判断上条是否可以显示出来
-(BOOL)isBoolRabMessage :(EMMessage *)message{
    NSString *msgType = [NSString stringWithFormat:@"%@",[message.ext objectForKey:@"msgType"]];

//    if (([msgType isEqualToString:HX_redMsg_rabend])||([msgType isEqualToString:HX_redMsg_punishment])||([msgType isEqualToString:HX_redMsg_rab] || [msgType isEqualToString:HX_redMsg_welfare])) {
//        return NO;
//    }
    return YES;
}
- (NSString *)conversationListViewController:(EaseConversationListViewController *)conversationListViewController
       latestMessageTimeForConversationModel:(id<IConversationModel>)conversationModel
{
    NSString *latestMessageTime = @"";
    EMMessage *lastMessage = [conversationModel.conversation latestMessage];;
    if (lastMessage) {
        latestMessageTime = [NSDate formattedTimeFromTimeInterval:lastMessage.timestamp];
    }
    
    
    return latestMessageTime;
}

#pragma mark - EMSearchControllerDelegate

- (void)cancelButtonClicked
{
    [[RealtimeSearchUtil currentUtil] realtimeSearchStop];
}

- (void)searchTextChangeWithString:(NSString *)aString
{
    __weak typeof(self) weakSelf = self;
    [[RealtimeSearchUtil currentUtil] realtimeSearchWithSource:self.dataArray searchText:aString collationStringSelector:@selector(title) resultBlock:^(NSArray *results) {
        if (results) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakSelf.resultController.displaySource removeAllObjects];
                [weakSelf.resultController.displaySource addObjectsFromArray:results];
                [weakSelf.resultController.tableView reloadData];
            });
        }
    }];
}

#pragma mark - private


#pragma mark - public

-(void)refresh
{
    [self tableViewDidTriggerHeaderRefresh];
}

-(void)refreshDataSource
{
    NSLog(@"txrefresh12");
    [self tableViewDidTriggerHeaderRefresh];
}

- (void)isConnect:(BOOL)isConnect{
    if (!isConnect) {
        self.tableView.tableHeaderView = _networkStateView;
    }
    else{
        self.tableView.tableHeaderView = nil;
    }
    
}

- (void)networkChanged:(EMConnectionState)connectionState
{
    if (connectionState == EMConnectionDisconnected) {
        self.tableView.tableHeaderView = _networkStateView;
    }
    else{
        self.tableView.tableHeaderView = nil;
    }
}




@end
