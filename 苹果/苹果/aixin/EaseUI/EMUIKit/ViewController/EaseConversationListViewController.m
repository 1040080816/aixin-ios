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

#import "EaseConversationListViewController.h"
#import "ChatRoomModel.h"
#import "EaseEmotionEscape.h"
#import "EaseConversationCell.h"
#import "EaseConvertToCommonEmoticonsHelper.h"
#import "EaseMessageViewController.h"
#import "NSDate+Category.h"
#import "EaseLocalDefine.h"
#import "ChatViewController.h"
#import <SDWebImage/UIImageView+WebCache.h>
#import "AdminViewController.h"
#import "MyAPI.h"
#import "ChatRoomModel1.h"
#import "RoomListCell.h"
#import "SendSingleView.h"
#import "ChatViewController2.h"

@interface EaseConversationListViewController ()
@property (nonatomic,strong)NSMutableArray *arr1;
@property (nonatomic,strong)NSDictionary *dic;
@property (nonatomic,copy) NSString *type;
@property (nonatomic,strong) SendSingleView * sendSingleView;
@property (nonatomic,strong) ZCZUserModel *userModel;
@property (nonatomic,copy) NSString *homeGroupId;
@property (nonatomic,copy) NSString *homePsdStr;
@property (nonatomic,copy) NSString *homeHuanxinGroupId;
@property (nonatomic,assign) BOOL cwRoomNameRequesting;
@end

@implementation EaseConversationListViewController
-(NSMutableArray *)arr1{
    if (_arr1 == nil) {
        _arr1 = [[NSMutableArray alloc]init];
    }
    return _arr1;
}
-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    [self registerNotifications];
}

-(void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    [self unregisterNotifications];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notAction1:) name:@"userdata" object:nil];
     [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notclick) name:@"rename" object:nil];
    NSLog(@"txrefresh1");
    [self tableViewDidTriggerHeaderRefresh];
    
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
    UIWindow * window = [UIApplication sharedApplication].keyWindow;
    [window addSubview:_sendSingleView];
    [_sendSingleView setHidden:YES];
}

-(void)notclick{
    NSLog(@"txrefresh2");
    [self tableViewDidTriggerHeaderRefresh];
}

-(void)loadData{
    __weak typeof(self) weakself = self;
    NSString *username = [MyTool GetInfoWith:@"username"];
//    NSString *check = [MyTool GetInfoWith:@"check"];
//    if ([check isEqualToString:@"1"]) {
   
    if (![MyTool JudgeIsEmpty:username]) {
        [MyAPI AppGetUserJoinRoomWithLoginName:username WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            NSDictionary *dic = (NSDictionary *)json;
            
            NSString *result = dic[@"status"];
            NSString *message = dic[@"info"];
            NSLog(@"----++++++---%@",dic);
            if ([result boolValue] == YES){
                NSArray *arr1 = [MyTool ArrayWithJsonString: dic[@"data"]];
                NSMutableArray *arr  = [NSMutableArray array];
                NSMutableArray *arrId  = [NSMutableArray array];
                for (NSDictionary *dic1 in arr1) {
                    ChatRoomModel1 *model = [[ChatRoomModel1 alloc] initWithDictionary:dic1 error:nil];
                    [arr addObject:model];
                }
                
                [[NSNotificationCenter defaultCenter]postNotificationName:@"roomOfUser" object:nil userInfo:@{@"value":arr}];
                //房间id数组
                for (ChatRoomModel1 *model in arr) {
                    [arrId addObject:model.Id];
                }
                for (int i = 0; i<self.dataArray.count; i++) {
                    id<IConversationModel> model = self.dataArray[i];
                    if (![arrId containsObject:model.conversation.conversationId] && ![model.conversation.conversationId isEqualToString: HX_redMsg_admin] && model.conversation.type != EMConversationTypeChat) {
                        [[EMClient sharedClient].chatManager deleteConversation:model.conversation.conversationId isDeleteMessages:YES completion:nil];
                        [weakself.dataArray removeObject:model];
                    }
                    
                }
                weakself.arr1  = arr;
                [weakself.tableView reloadData];
            }else{
//                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakself hideHud];
//            [MBProgressHUD showError:@"连接超时,请稍后重试"];
        }];
    }
//    }
}

-(void)notAction1:(NSNotification *)not{
    self.dic = not.userInfo[@"value"];
    NSLog(@"txrefresh3");
    [self tableViewDidTriggerHeaderRefresh];
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    return [self.dataArray count];
}

#pragma mark - 消息列表---每条信息展示
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    id object=[self.dataArray objectAtIndex:indexPath.row];
    
    if ([object isKindOfClass:[EaseConversationModel class]]) {
        NSString *CellIdentifier = [EaseConversationCell cellIdentifierWithModel:nil];
        EaseConversationCell *cell = (EaseConversationCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[EaseConversationCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        }
        if ([self.dataArray count] <= indexPath.row) {
            return cell;
        }
        id<IConversationModel> model = object;
        
        cell.model = model;
        
        cell.titleLabelFont=[UIFont systemFontOfSize:16.0f weight:UIFontWeightMedium];
        cell.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        cell.titleLabel.numberOfLines = 1;
        cell.detailLabelFont=[UIFont systemFontOfSize:15.0f];
        
        if (model.conversation.type == EMChatTypeChat) {
            ZCZPeopleHXModel *peopleModel  = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:[model.conversation.conversationId stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]]];
            
            
            if ([MyTool isObjectNULL:peopleModel]) {
                ZCZHomeHXModel *homeHXModel = [ZCZHomeHXModel mj_objectWithKeyValues:[model.conversation lastReceivedMessage].ext];
                
                [cell.avatarView.imageView sd_setImageWithURL:[NSURL URLWithString:homeHXModel.avatarurl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                
                cell.titleLabel.text=homeHXModel.nickname;
                
                ZCZPeopleHXModel *pModel = [ZCZPeopleHXModel new];
                
                pModel.avatarUrl = homeHXModel.avatarurl;
                pModel.userid = [model.conversation.conversationId stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
                pModel.nickname = homeHXModel.nickname;
                pModel.phone = [MyTool isNULL:homeHXModel.phone]?@"客服":homeHXModel.phone;
                
                [MyTool savePeopleMsg:pModel AndHomeId:[model.conversation.conversationId stringByReplacingOccurrencesOfString:@"-aixin" withString:@""]];
            }
            else
            {
                [cell.avatarView.imageView sd_setImageWithURL:[NSURL URLWithString:peopleModel.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                cell.titleLabel.text=peopleModel.nickname;
            }
        }
        else
        {
            NSDictionary *cwRoom = [self cw_resolveRoomDisplayForChatroomId:model.conversation.conversationId];
            cell.titleLabel.text = cwRoom[@"name"];
            NSString *cwRoomAvatar = cwRoom[@"avatar"];
            if ([MyTool JudgeIsEmpty:cwRoomAvatar]) {
                [cell.avatarView.imageView sd_setImageWithURL:nil placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
            } else {
                [cell.avatarView.imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(cwRoomAvatar)] placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
            }
        }
        
        if (_dataSource && [_dataSource respondsToSelector:@selector(conversationListViewController:latestMessageTitleForConversationModel:)]) {
            
            NSString *msgType =     model.conversation.latestMessage.ext[@"msgType"];
            
            if([msgType isEqualToString:HX_redMsg_returngo] || [msgType isEqualToString:HX_redMsg_rabend] || [msgType isEqualToString:HX_redMsg_rab] ||[msgType isEqualToString:HX_redMsg_punishment] || [msgType isEqualToString:HX_redMsg_welfare]) {
                ZCZHomeHXModel *homeHXModel = [ZCZHomeHXModel mj_objectWithKeyValues:model.conversation.latestMessage.ext];
                if (![self.userModel.nickName isEqualToString:homeHXModel.nickname] && ![self.userModel.nickName isEqualToString:homeHXModel.sendnickname]) {
                    cell.avatarView.badge = model.conversation.unreadMessagesCount;
                }
            }
            EMMessage * lastMessage = [model.conversation latestMessage];
            if ([[lastMessage.ext objectForKey:@"pushmsg"] integerValue] == 1) {
                __weak typeof(EaseConversationCell *) weakCell = cell;
                __weak typeof(self) weakSelf = self;
                [_dataSource conversationListViewController:self latestMessageTitleForConversationModel:model withMessage:lastMessage block:^(NSAttributedString *attr) {
                    if (attr) {
                        NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithAttributedString:attr];
                        [attributedText addAttributes:@{NSFontAttributeName : weakCell.detailLabel.font} range:NSMakeRange(0, attributedText.length)];
                        weakCell.detailLabel.attributedText = attributedText;
                    }else{
                        NSMutableAttributedString *attributedText = [[_dataSource conversationListViewController:weakSelf latestMessageTitleForConversationModel:model] mutableCopy];
                        [attributedText addAttributes:@{NSFontAttributeName : weakCell.detailLabel.font} range:NSMakeRange(0, attributedText.length)];
                        weakCell.detailLabel.attributedText = attributedText;
                    }
                }];
                
            }else{
                NSMutableAttributedString *attributedText = [[_dataSource conversationListViewController:self latestMessageTitleForConversationModel:model] mutableCopy];
                [attributedText addAttributes:@{NSFontAttributeName : cell.detailLabel.font} range:NSMakeRange(0, attributedText.length)];
                cell.detailLabel.attributedText = attributedText;
            }
            
        } else {
            cell.detailLabel.attributedText = [[EaseEmotionEscape sharedInstance] attStringFromTextForChatting:[self _latestMessageTitleForConversationModel:model]textFont:cell.detailLabel.font];
        }
        
        if (_dataSource && [_dataSource respondsToSelector:@selector(conversationListViewController:latestMessageTimeForConversationModel:)]) {
            cell.timeLabel.text = [_dataSource conversationListViewController:self latestMessageTimeForConversationModel:model];
        } else {
            cell.timeLabel.text = [self _latestMessageTimeForConversationModel:model];
        }
        
        
        // 系统消息的cell
        if ([model.title isEqualToString: HX_redMsg_admin] || [model.title isEqualToString: @"001"] || [model.title isEqualToString: @"002"]) {
            cell.titleLabel.text = @"系统通知";
            cell.avatarView.image = [UIImage imageNamed:@"icon"];
            //cell.avatarView.imageCornerRadius = 10;
        }else{
            //cell.avatarView.imageCornerRadius = 0;
        }
        NSLog(@"数组的个数%lu",(unsigned long)self.arr1.count);
        //群头像
        for (int i = 0; i<self.arr1.count; i++) {
            ChatRoomModel1 *model1 = self.arr1[i];
            if ([model.conversation.conversationId isEqualToString:model1.Id]) {
                cell.titleLabel.text = model1.name;
                
                [cell.avatarView.imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarURLPath)] placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
            }
        }
        
        if ([MyTool JudgeIsEmpty:cell.titleLabel.text]) {
            if (model.conversation.type == EMConversationTypeChatRoom) {
                cell.titleLabel.text = [NSString stringWithFormat:@"群聊 %@", [self cw_shortChatroomId:model.conversation.conversationId]];
            } else {
                cell.titleLabel.text = model.title;
            }
        }
        if ([model.conversation.conversationId isEqualToString: @"001"]) {
            cell.titleLabel.text = @"客服1";
        }
        if ([model.conversation.conversationId isEqualToString: @"002"]) {
            cell.titleLabel.text = @"客服2";
        }
        
        return cell;
    }
    else
    {
        ZCZHomeListModel *model  = object;
        
        static NSString *CellIdentifier = @"RoomListCell";
        RoomListCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        if ([model.type isEqualToString:homeType_DZ]) {
            cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
        }else{
            cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
        }
        
        if ([model.type isEqualToString:@"3"]) {
            cell.label2.text = @"";
            cell.icon.image=[UIImage imageNamed:@"logo"];
        }else{
            cell.label2.text = @"本群为扫雷游戏群，快来赚取大量金币";//[NSString stringWithFormat:@"%@个包(倍率为:%.1f)",model.amount,[model.odds floatValue]];
            [cell.icon sd_setImageWithURL:[NSURL URLWithString:model.roomUrl] placeholderImage:[UIImage imageNamed:@"logo"]];
        }
//        cell.label2.font = [MyTool FONT:15];
        
        
        if ([MyTool isNULL:model.password]) {
            [cell.suoImg setHidden:YES];
        }else{
            [cell.suoImg setHidden:NO];
        }
        
        if ([model.userId isEqualToString:dAppManager.currentUser.userid]) {
            cell.label1.textColor = [UIColor redColor];
        }else{
            cell.label1.textColor = [UIColor blackColor];
        }
        return cell;
        
    }
}

#pragma mark - Table view delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    id object=[self.dataArray objectAtIndex:indexPath.row];
    
    if ([object isKindOfClass:[EaseConversationModel class]]) {
        return [EaseConversationCell cellHeightWithModel:nil];
    }
    return 70;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    id object=[self.dataArray objectAtIndex:indexPath.row];
    
    if ([object isKindOfClass:[EaseConversationModel class]]) {
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        
        if (_delegate && [_delegate respondsToSelector:@selector(conversationListViewController:didSelectConversationModel:)]) {
            EaseConversationModel *model = [self.dataArray objectAtIndex:indexPath.row];
            [_delegate conversationListViewController:self didSelectConversationModel:model];
        }
        [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUnreadMessageCount" object:nil];
        [self.tableView reloadData];
    }
    else
    {
        ZCZHomeListModel* homeListModel=object;
        [self enterChatHomeWith:homeListModel];
    }
}

#pragma mark - 进入聊天页
-(void)enterChatHomeWith:(ZCZHomeListModel *)homeListModel{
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
        
        [[EMClient sharedClient].roomManager getChatroomSpecificationFromServerWithId:[NSString stringWithFormat:@"%@",model.huanxinGroupId] completion:^(EMChatroom *aChatroom, EMError *aError) {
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
                
                if ([aChatroom.memberList containsObject:[NSString stringWithFormat:@"%@-aixin",dAppManager.currentUser.userid]]) {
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

-(void)showInputView{
    _homePsdStr = nil;
    [self.sendSingleView setHidden:NO];
    
    UIWindow * window = [UIApplication sharedApplication].keyWindow;
    [window bringSubviewToFront:self.sendSingleView];
}

#pragma mark - 加入房间的方法
-(void)addHomeAction{
    WS(weakSelf)
    [MyAPI AppJoinRoomWithGroupId:_homeGroupId withPassword:weakSelf.homePsdStr  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:weakSelf.homeHuanxinGroupId conversationType:EMConversationTypeChatRoom roomType:[_type integerValue]];
            [weakSelf.navigationController pushViewController:chatVC animated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    }WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
}

-(BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath{
//    id object=[self.dataArray objectAtIndex:indexPath.row];
//    
//    if ([object isKindOfClass:[EaseConversationModel class]]) {
//        return YES;
//    }
    return NO;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    
    id object=[self.dataArray objectAtIndex:indexPath.row];
    
    if ([object isKindOfClass:[EaseConversationModel class]]) {
        if (editingStyle == UITableViewCellEditingStyleDelete) {
            EaseConversationModel *model = [self.dataArray objectAtIndex:indexPath.row];
            [[EMClient sharedClient].chatManager deleteConversation:model.conversation.conversationId isDeleteMessages:YES completion:nil];
            [self.dataArray removeObjectAtIndex:indexPath.row];
            [self.tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
        }
    }
}


#pragma mark - 房间名称解析

- (NSString *)cw_shortChatroomId:(NSString *)chatroomId
{
    if (chatroomId.length > 4) {
        return [chatroomId substringFromIndex:chatroomId.length - 4];
    }
    return chatroomId.length > 0 ? chatroomId : @"";
}

- (BOOL)cw_isNumericText:(NSString *)text
{
    if (text.length == 0) {
        return NO;
    }
    NSCharacterSet *nonDigits = [[NSCharacterSet decimalDigitCharacterSet] invertedSet];
    return [text rangeOfCharacterFromSet:nonDigits].location == NSNotFound;
}

- (NSDictionary *)cw_resolveRoomDisplayForChatroomId:(NSString *)chatroomId
{
    if ([MyTool JudgeIsEmpty:chatroomId]) {
        return @{@"name": @"群聊", @"avatar": @""};
    }

    ZCZHomeListModel *homeModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:chatroomId]];
    NSString *roomName = homeModel.name;
    NSString *roomAvatar = homeModel.roomUrl;
    if ([MyTool JudgeIsEmpty:roomAvatar]) {
        roomAvatar = homeModel.roomImg;
    }

    if ([MyTool JudgeIsEmpty:roomName] || [self cw_isNumericText:roomName]) {
        for (ChatRoomModel1 *roomModel in self.arr1) {
            if ([roomModel.Id isEqualToString:chatroomId]) {
                if (![MyTool JudgeIsEmpty:roomModel.name]) {
                    roomName = roomModel.name;
                }
                if ([MyTool JudgeIsEmpty:roomAvatar] && ![MyTool JudgeIsEmpty:roomModel.head]) {
                    roomAvatar = roomModel.head;
                }
                break;
            }
        }
    }

    if ([MyTool JudgeIsEmpty:roomName] || [self cw_isNumericText:roomName]) {
        [self cw_requestRoomNamesIfNeeded];
        roomName = [NSString stringWithFormat:@"群聊 %@", [self cw_shortChatroomId:chatroomId]];
    }

    return @{@"name": roomName ?: @"群聊", @"avatar": roomAvatar ?: @""};
}

- (void)cw_requestRoomNamesIfNeeded
{
    if (self.cwRoomNameRequesting) {
        return;
    }
    self.cwRoomNameRequesting = YES;
    __weak typeof(self) weakSelf = self;
    [MyAPI AppGetAllRoomWithPage:@"1" Withtype:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        weakSelf.cwRoomNameRequesting = NO;
        DHResultModel *retmodel = [DHObjectListModel dh_setModelByData:json];
        if (!retmodel.retSuccess || !retmodel.retData) {
            return;
        }
        DHObjectListModel *obj = retmodel.retData;
        NSArray *roomList = [obj valueForKey:@"list"];
        BOOL changed = NO;
        for (NSDictionary *dict in roomList) {
            if (![dict isKindOfClass:[NSDictionary class]]) {
                continue;
            }
            ZCZHomeListModel *room = [ZCZHomeListModel mj_objectWithKeyValues:dict];
            if (![MyTool JudgeIsEmpty:room.huanxinGroupId] && ![MyTool JudgeIsEmpty:room.name]) {
                [MyTool saveHomeMsg:room AndHomeId:room.huanxinGroupId];
                changed = YES;
            }
        }
        if (changed) {
            [weakSelf.tableView reloadData];
        }
    } WithFailure:^(NSURLSessionDataTask *task, NSError *error) {
        weakSelf.cwRoomNameRequesting = NO;
    }];
}

#pragma mark - data

-(void)refreshAndSortView
{
    if ([self.dataArray count] > 1) {
        if ([[self.dataArray objectAtIndex:0] isKindOfClass:[EaseConversationModel class]]) {
            NSArray* sorted = [self.dataArray sortedArrayUsingComparator:
                               ^(EaseConversationModel *obj1, EaseConversationModel* obj2){
                                   EMMessage *message1 = [obj1.conversation latestMessage];
                                   EMMessage *message2 = [obj2.conversation latestMessage];
                                   if(message1.timestamp > message2.timestamp) {
                                       return(NSComparisonResult)NSOrderedAscending;
                                   }else {
                                       return(NSComparisonResult)NSOrderedDescending;
                                   }
                               }];
            [self.dataArray removeAllObjects];
            [self.dataArray addObjectsFromArray:sorted];
        }
    }
    [self.tableView reloadData];
}

/*!
 @method
 @brief 加载会话列表
 @discussion
 @result
 */

- (void)tableViewDidTriggerHeaderRefresh
{
    //    [self loadData];
    
    //保存所有好友信息
    [self saveAllFriendMsg];
    
    WS(weakSelf)
    [MyAPI AppGetHomeListDataWithPage:@"1" WithType:@"2" WithPersonal:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        
        if (retmodel.retSuccess) {
            DHObjectListModel * obj = retmodel.retData;
            //            NSLog(@"++++++++%ld",self.dataArray.count);
            
            [self.dataArray removeAllObjects];
            
            NSMutableArray* idArr=[NSMutableArray array];
            
            if (obj.list && obj.list.count > 0) {
                // 保存房间数据
                for (NSDictionary* dict in obj.list) {
                    
                    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:dict];
                    [self.dataArray addObject:model];
                    [idArr addObject:model.huanxinGroupId];
                    NSLog(@"-----%@，%ld",model.huanxinGroupId,self.dataArray.count);
                    [MyTool saveHomeMsg:model AndHomeId:model.huanxinGroupId];
                }
            }
            
            NSArray *conversations = [[EMClient sharedClient].chatManager getAllConversations];
            NSArray* sorted = [conversations sortedArrayUsingComparator:
                               ^(EMConversation *obj1, EMConversation* obj2){
                                   EMMessage *message1 = [obj1 latestMessage];
                                   EMMessage *message2 = [obj2 latestMessage];
                                   if(message1.timestamp > message2.timestamp) {
                                       return(NSComparisonResult)NSOrderedAscending;
                                   }else {
                                       return(NSComparisonResult)NSOrderedDescending;
                                   }
                               }];
            for (EMConversation *converstion in sorted) {
                EaseConversationModel *model = nil;
                if (self.dataSource && [self.dataSource respondsToSelector:@selector(conversationListViewController:modelForConversation:)]) {
                    model = [self.dataSource conversationListViewController:self
                                                       modelForConversation:converstion];
                }
                else{
                    model = [[EaseConversationModel alloc] initWithConversation:converstion];
                }
                
                if (model) {
                    id<IConversationModel> newModel = model;
                    NSLog(@"%@",newModel.title);
                    if (![newModel.title isEqualToString:HX_redMsg_admin]) {
                        if (model.conversation.type==EMChatTypeChatRoom) {
                            
                            if ([idArr containsObject:model.conversation.conversationId]) {
                                [self.dataArray replaceObjectAtIndex:[idArr indexOfObject:model.conversation.conversationId] withObject:model];
                            }
                            else
                            {
                                [self.dataArray addObject:model];
                            }
                        }
                        else
                        {
                            [self.dataArray addObject:model];
                        }
                    }
                }
            }
            
            [self.tableView reloadData];
            [self tableViewDidFinishTriggerHeader:YES reload:NO];
            
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
    
    NSLog(@"++==++%ld",self.dataArray.count);
}


#pragma mark - 保存所有好友信息
-(void)saveAllFriendMsg{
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

#pragma mark - EMGroupManagerDelegate

- (void)didUpdateGroupList:(NSArray *)groupList
{
    NSLog(@"txrefresh4");
    [self tableViewDidTriggerHeaderRefresh];
}

#pragma mark - registerNotifications
-(void)registerNotifications{
    [self unregisterNotifications];
    [[EMClient sharedClient].chatManager addDelegate:self delegateQueue:nil];
    [[EMClient sharedClient].roomManager addDelegate:self delegateQueue:nil];
}

-(void)unregisterNotifications{
    [[EMClient sharedClient].chatManager removeDelegate:self];
    [[EMClient sharedClient].roomManager removeDelegate:self];
}

- (void)dealloc{
    [self unregisterNotifications];
}

#pragma mark - private

/*!
 @method
 @brief 获取会话最近一条消息内容提示
 @discussion
 @param conversationModel  会话model
 @result 返回传入会话model最近一条消息提示
 */
- (NSString *)_latestMessageTitleForConversationModel:(id<IConversationModel>)conversationModel
{   
    NSString *latestMessageTitle = @"";
    EMMessage *lastMessage = [conversationModel.conversation latestMessage];
    if (lastMessage) {
        EMMessageBody *messageBody = lastMessage.body;
        switch (messageBody.type) {
            case EMMessageBodyTypeImage:{
                latestMessageTitle = NSEaseLocalizedString(@"message.image1", @"[image]");
            } break;
            case EMMessageBodyTypeText:{
                NSString *didReceiveText = [EaseConvertToCommonEmoticonsHelper
                                            convertToSystemEmoticons:((EMTextMessageBody *)messageBody).text];
                latestMessageTitle = didReceiveText;
            } break;
            case EMMessageBodyTypeVoice:{
                latestMessageTitle = NSEaseLocalizedString(@"message.voice1", @"[voice]");
            } break;
            case EMMessageBodyTypeLocation: {
                latestMessageTitle = NSEaseLocalizedString(@"message.location1", @"[location]");
            } break;
            case EMMessageBodyTypeVideo: {
                latestMessageTitle = NSEaseLocalizedString(@"message.video1", @"[video]");
            } break;
            case EMMessageBodyTypeFile: {
                latestMessageTitle = NSEaseLocalizedString(@"message.file1", @"[file]");
            } break;
            default: {
            } break;
        }
    }
    return latestMessageTitle;
}

/*!
 @method
 @brief 获取会话最近一条消息时间
 @discussion
 @param conversationModel  会话model
 @result 返回传入会话model最近一条消息时间
 */
- (NSString *)_latestMessageTimeForConversationModel:(id<IConversationModel>)conversationModel
{
    NSString *latestMessageTime = @"";
    EMMessage *lastMessage = [conversationModel.conversation latestMessage];;
    if (lastMessage) {
        double timeInterval = lastMessage.timestamp ;
        if(timeInterval > 140000000000) {
            timeInterval = timeInterval / 1000;
        }
        NSDateFormatter* formatter = [[NSDateFormatter alloc]init];
        [formatter setDateFormat:@"YYYY-MM-dd"];
        latestMessageTime = [formatter stringFromDate:[NSDate dateWithTimeIntervalSince1970:timeInterval]];
    }
    return latestMessageTime;
}

@end
