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

#import "ApplyViewController.h"
#import "PeoPleInfo.h"
#import "ApplyFriendCell.h"
#import "InvitationManager.h"
#import "MyAPI.h"
static ApplyViewController *controller = nil;

@interface ApplyViewController ()<ApplyFriendCellDelegate>
@property (nonatomic,strong)NSMutableArray *nickArray;
@property (nonatomic,strong)NSDictionary *dic;
@end

@implementation ApplyViewController
-(NSMutableArray *)nickArray{
    if (_nickArray == nil) {
        _nickArray = [NSMutableArray array];
    }
    return _nickArray;
}

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:style];
    if (self) {
        // Custom initialization
        _dataSource = [[NSMutableArray alloc] init];
    }
    return self;
}

+ (instancetype)shareController
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        controller = [[self alloc] initWithStyle:UITableViewStylePlain];
    });
    
    return controller;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self loadDataSourceFromLocalDB];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    // Uncomment the following line to preserve selection between presentations.
    self.title = @"申请与通知";
//    self.navigationController.navigationBar.backgroundColor = [UIColor blackColor];
    ///
//    self.navigationController.navigationBar.translucent = NO;
    self.navigationItem.backBarButtonItem.title = @"返回";
    self.tableView.tableFooterView = [[UIView alloc] init];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    [self loadDataSourceFromLocalDB];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


#pragma mark - getter

- (NSMutableArray *)dataSource
{
    if (_dataSource == nil) {
        _dataSource = [NSMutableArray array];
    }
    
    return _dataSource;
}

- (NSString *)loginUsername
{
    return [[EMClient sharedClient] currentUsername];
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
    return [self.dataSource count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"ApplyFriendCell";
    ApplyFriendCell *cell = (ApplyFriendCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    
    // Configure the cell...
    if (cell == nil) {
        cell = [[ApplyFriendCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        cell.delegate = self;
        cell.selectionStyle = main_BGSelected_style;
    }
    
    if(self.dataSource.count > indexPath.row)
    {
        ApplyEntity *entity = [self.dataSource objectAtIndex:indexPath.row];
        if (entity) {
            cell.indexPath = indexPath;
            ApplyStyle applyStyle = [entity.style intValue];
            if (applyStyle == ApplyStyleGroupInvitation) {
                cell.titleLabel.text = NSLocalizedString(@"title.groupApply", @"Group Notification");
                cell.headerImageView.image = [UIImage imageNamed:@"groupPrivateHeader"];
            }
            else if (applyStyle == ApplyStyleJoinGroup)
            {
                cell.titleLabel.text = NSLocalizedString(@"title.groupApply", @"Group Notification");
                cell.headerImageView.image = [UIImage imageNamed:@"groupPrivateHeader"];
            }
            else if(applyStyle == ApplyStyleFriend){
              NSString *lookupId = entity.applicantUsername;
              ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:lookupId]];
              if (peopleModel.nickname.length == 0) {
                  NSString *plainId = [lookupId stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
                  peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:plainId]];
              }
              cell.titleLabel.text = peopleModel.nickname;

            [cell.headerImageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                    
                }
      
            if (applyStyle == ApplyStyleFriend && entity.sent) {
                cell.addButton.hidden = YES;
                cell.refuseButton.hidden = YES;
                NSString *reason = entity.reason ?: @"";
                cell.contentLabel.text = reason.length > 0 ? [NSString stringWithFormat:@"%@（等待验证）", reason] : @"等待对方验证";
            } else if (applyStyle == ApplyStyleJoinGroup && entity.sent) {
                cell.addButton.hidden = YES;
                cell.refuseButton.hidden = YES;
                cell.contentLabel.text = @"等待管理员通过";
            } else {
                cell.addButton.hidden = NO;
                cell.refuseButton.hidden = NO;
                cell.contentLabel.text = entity.reason;
            }
        }
    }
    
    return cell;
}

// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row < [self.dataSource count]) {
        ApplyEntity *entity = [self.dataSource objectAtIndex:indexPath.row];
        return entity.sent;
    }
    return NO;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete && indexPath.row < [self.dataSource count]) {
        ApplyEntity *entity = [self.dataSource objectAtIndex:indexPath.row];
        if (entity.sent) {
            [self.dataSource removeObject:entity];
            [[InvitationManager sharedInstance] removeInvitation:entity loginUser:[self loginUsername]];
            [self.tableView reloadData];
        }
    }
}

#pragma mark - Table view delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    ApplyEntity *entity = [self.dataSource objectAtIndex:indexPath.row];
    return [ApplyFriendCell heightWithContent:entity.reason];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

#pragma mark - ApplyFriendCellDelegate

- (void)applyCellAddFriendAtIndexPath:(NSIndexPath *)indexPath
{
    
    if (indexPath.row < [self.dataSource count]) {
        ApplyEntity *entity = [self.dataSource objectAtIndex:indexPath.row];
        if (entity.sent) {
            return;
        }
        [self showHudInView:self.view hint:NSLocalizedString(@"sendingApply", @"sending apply...")];
        
        ApplyStyle applyStyle = [entity.style intValue];
        
        
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            EMError *error;
            if (applyStyle == ApplyStyleGroupInvitation) {
                [[EMClient sharedClient].groupManager acceptInvitationFromGroup:entity.groupId inviter:entity.applicantUsername error:&error];
            }
            else if (applyStyle == ApplyStyleJoinGroup)
            {
                error = [[EMClient sharedClient].groupManager acceptJoinApplication:entity.groupId applicant:entity.applicantUsername];
            }
            else if(applyStyle == ApplyStyleFriend){
                error = [[EMClient sharedClient].contactManager acceptInvitationForUsername:entity.applicantUsername];
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                [self hideHud];
                if (!error) {
                    if (applyStyle == ApplyStyleFriend) {
                        NSString *plainId = [entity.applicantUsername stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
                        if (plainId.length > 0) {
                            [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/userfriendship/addById",mainUrl_Base] Param:@{@"friendId":plainId} Result:^(id _Nullable responseObject, NSError * _Nonnull error) {
                                [[NSNotificationCenter defaultCenter] postNotificationName:@"userInfo" object:nil];
                            } FailureBlock:^(NSError * _Nonnull error) {
                                [[NSNotificationCenter defaultCenter] postNotificationName:@"userInfo" object:nil];
                            }];
                        }
                    }
                    [self.dataSource removeObject:entity];
                    NSString *loginUsername = [[EMClient sharedClient] currentUsername];
                    [[InvitationManager sharedInstance] removeInvitation:entity loginUser:loginUsername];
                    [self.tableView reloadData];
                }
                else{
                    [self showHint:NSLocalizedString(@"acceptFail", @"accept failure")];
                }
            });
        });
    }
}

- (void)applyCellRefuseFriendAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row < [self.dataSource count]) {
        ApplyEntity *entity = [self.dataSource objectAtIndex:indexPath.row];
        if (entity.sent) {
            return;
        }
        [self showHudInView:self.view hint:NSLocalizedString(@"sendingApply", @"sending apply...")];
        ApplyStyle applyStyle = [entity.style intValue];
        EMError *error = nil;
        
        if (applyStyle == ApplyStyleGroupInvitation) {
            error = [[EMClient sharedClient].groupManager declineInvitationFromGroup:entity.groupId inviter:entity.applicantUsername reason:nil];
        }
        else if (applyStyle == ApplyStyleJoinGroup)
        {
            error = [[EMClient sharedClient].groupManager declineJoinApplication:entity.groupId applicant:entity.applicantUsername reason:nil];
        }
        else if(applyStyle == ApplyStyleFriend){
            error = [[EMClient sharedClient].contactManager declineInvitationForUsername:entity.applicantUsername];
        }
        
        [self hideHud];
        if (!error) {
            [self.dataSource removeObject:entity];
            NSString *loginUsername = [[EMClient sharedClient] currentUsername];
            [[InvitationManager sharedInstance] removeInvitation:entity loginUser:loginUsername];
            
            [self.tableView reloadData];
        }
        else{
            [self showHint:NSLocalizedString(@"rejectFail", @"reject failure")];
            [self.dataSource removeObject:entity];
            NSString *loginUsername = [[EMClient sharedClient] currentUsername];
            [[InvitationManager sharedInstance] removeInvitation:entity loginUser:loginUsername];
            
            [self.tableView reloadData];

        }
    }
}

#pragma mark - public

- (void)addNewApply:(NSDictionary *)dictionary
{
    if (dictionary && [dictionary count] > 0) {
        NSString *applyUsername = [dictionary objectForKey:@"username"];
        ApplyStyle style = [[dictionary objectForKey:@"applyStyle"] intValue];
        
        BOOL newSent = [[dictionary objectForKey:@"sent"] boolValue];
        if (applyUsername && applyUsername.length > 0) {
            for (int i = ((int)[_dataSource count] - 1); i >= 0; i--) {
                ApplyEntity *oldEntity = [_dataSource objectAtIndex:i];
                ApplyStyle oldStyle = [oldEntity.style intValue];
                if (oldStyle == style && [applyUsername isEqualToString:oldEntity.applicantUsername] && oldEntity.sent == newSent) {
                    if(style != ApplyStyleFriend)
                    {
                        NSString *newGroupid = [dictionary objectForKey:@"groupname"];
                        if (newGroupid || [newGroupid length] > 0 || [newGroupid isEqualToString:oldEntity.groupId]) {
                            break;
                        }
                    }
                    
                    oldEntity.reason = [dictionary objectForKey:@"applyMessage"];
                    oldEntity.sent = newSent;
                    [_dataSource removeObject:oldEntity];
                    [_dataSource insertObject:oldEntity atIndex:0];
                    [self.nickArray removeAllObjects];
                    for (ApplyEntity *entity in _dataSource) {
                        [self.nickArray addObject:entity.applicantUsername];
                    }
                    [self loadData];
                    return;
                }
            }
            //new apply
            ApplyEntity * newEntity= [[ApplyEntity alloc] init];
            newEntity.applicantUsername = [dictionary objectForKey:@"username"];
            newEntity.style = [dictionary objectForKey:@"applyStyle"];
            newEntity.reason = [dictionary objectForKey:@"applyMessage"];
            newEntity.sent = newSent;
            
            NSString *loginName = [[EMClient sharedClient] currentUsername];
            newEntity.receiverUsername = loginName;
            
            NSString *groupId = [dictionary objectForKey:@"groupId"];
            newEntity.groupId = (groupId && groupId.length > 0) ? groupId : @"";
            
            NSString *groupSubject = [dictionary objectForKey:@"groupname"];
            newEntity.groupSubject = (groupSubject && groupSubject.length > 0) ? groupSubject : @"";
            
            NSString *loginUsername = [[EMClient sharedClient] currentUsername];
            [[InvitationManager sharedInstance] addInvitation:newEntity loginUser:loginUsername];
            
            [_dataSource insertObject:newEntity atIndex:0];
            [self.nickArray removeAllObjects];
            for (ApplyEntity *entity in _dataSource) {
                [self.nickArray addObject:entity.applicantUsername];
            }
            [self loadData];
        }
    }
}

- (void)loadDataSourceFromLocalDB
{
    [_dataSource removeAllObjects];
    NSString *loginName = [self loginUsername];
    
    
    [self.nickArray removeAllObjects];
    if(loginName && [loginName length] > 0)
    {
        NSArray * applyArray = [[InvitationManager sharedInstance] applyEmtitiesWithloginUser:loginName];
        
        for (ApplyEntity *entity in applyArray) {
            [self.nickArray addObject:entity.applicantUsername];
        }

        [self loadData];
        [self.dataSource addObjectsFromArray:applyArray];
        
    }
}

-(void)loadData{
    if (self.nickArray.count == 0) {
        return;
    }
    NSString *ids = nil;
    for (int i = 0; i<self.nickArray.count; i++) {
        
        NSLog(@"%@",self.nickArray);
        
        if (i == 0) {
            ids = self.nickArray[0];
        }else{
            ids = [NSString stringWithFormat:@"%@,%@",ids,self.nickArray[i]];
        }
    }
    
    [MyAPI AppgetNickNamesWithNames:ids WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            NSArray <ZCZPeopleHXModel *> *peopleMsgArr = [ZCZPeopleHXModel mj_objectArrayWithKeyValuesArray:retmodel.retData];
            [peopleMsgArr enumerateObjectsUsingBlock:^(ZCZPeopleHXModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:obj];
                [MyTool savePeopleMsg:model AndHomeId:model.userid];
            }];
            [self.tableView reloadData];
        } else {
            [MBProgressHUD showError:retmodel.retMsg];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        
    }];
    
}


- (void)removeSentApplyForUsername:(NSString *)username
{
    if (username.length == 0) {
        return;
    }
    NSMutableArray *toRemove = [NSMutableArray array];
    for (ApplyEntity *entity in self.dataSource) {
        if (entity.sent && [entity.applicantUsername isEqualToString:username]) {
            [toRemove addObject:entity];
        }
    }
    if (toRemove.count == 0) {
        return;
    }
    for (ApplyEntity *entity in toRemove) {
        [self.dataSource removeObject:entity];
        [[InvitationManager sharedInstance] removeInvitation:entity loginUser:[self loginUsername]];
    }
    [self.tableView reloadData];
}

- (void)removeSentApplyForGroupId:(NSString *)groupId
{
    if (groupId.length == 0) {
        return;
    }
    NSMutableArray *toRemove = [NSMutableArray array];
    for (ApplyEntity *entity in self.dataSource) {
        if (entity.sent && [entity.groupId isEqualToString:groupId]) {
            [toRemove addObject:entity];
        }
    }
    if (toRemove.count == 0) {
        return;
    }
    for (ApplyEntity *entity in toRemove) {
        [self.dataSource removeObject:entity];
        [[InvitationManager sharedInstance] removeInvitation:entity loginUser:[self loginUsername]];
    }
    [self.tableView reloadData];
}

- (void)clear
{
    [_dataSource removeAllObjects];
    [self.tableView reloadData];
}
-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUntreatedApplyCount" object:nil];
     [[NSNotificationCenter defaultCenter] postNotificationName:@"UntreatedApplyCount" object:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"userInfo" object:nil];
}
@end
