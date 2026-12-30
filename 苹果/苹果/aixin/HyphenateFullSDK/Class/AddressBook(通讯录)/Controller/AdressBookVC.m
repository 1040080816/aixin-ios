//
//  AdressBookVC.m
//  hongbao
//
//  Created by luoping on 2017/1/23.
//  Copyright © 2017年 luoping. All rights reserved.
//
#import "AdressBookVC.h"
#import "MJRefresh.h"
#import "AddFriendViewController.h"
#import "ApplyViewController.h"
#import "ServiceViewController.h"
#import "RealtimeSearchUtil.h"
#import "ChatViewController.h"
#import "UserProfileManager.h"
#import "BaseTableViewCell.h"
#import "MyAPI.h"
#import "UserRoomViewController.h"
@interface AdressBookVC ()<UISearchBarDelegate, UIActionSheetDelegate, EaseUserCellDelegate, EMSearchControllerDelegate,UITextFieldDelegate>
{
    NSIndexPath *_currentLongPressIndex;
}
@property (nonatomic) NSInteger unapplyCount;

@property (nonatomic) NSIndexPath *indexPath;
@property (strong, nonatomic) NSMutableArray *sectionTitles;
@property (strong, nonatomic) NSMutableArray *contactsSource;
@property(strong,nonatomic)NSMutableArray *nickNameArray;
@property (strong,nonatomic)NSDictionary *dic;
//避免重复点击
@property (nonatomic, assign) BOOL isSelect;

@property (nonatomic,strong) NSString *searchTextStr;

@end
@implementation NSString (search)

//根据用户昵称进行搜索
- (NSString*)showName
{
    return [[UserProfileManager sharedInstance] getNickNameWithUsername:self];
}
@end
@implementation AdressBookVC

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        [self friendInfo];
        [self loaDate];
    }
    return self;
}
-(NSMutableArray *)nickNameArray{
    if (_nickNameArray == nil) {
        _nickNameArray = [NSMutableArray array];
    }
    return _nickNameArray;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    _contactsSource = [NSMutableArray array];
    _sectionTitles = [NSMutableArray array];
    
    self.title = @"通讯录";
    
    [self config];
    // 环信UIdemo中有用到Parse, 加载用户好友个人信息
    [[UserProfileManager sharedInstance] loadUserProfileInBackgroundWithBuddy:self.contactsSource saveToLoacal:YES completion:NULL];
    self.isSelect = NO;
    
    [self initTableHeadView];
}

-(void)initTableHeadView{
  
    self.tableView.tableHeaderView = ({
        UIView *tableHeadView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, 50)];
        tableHeadView.backgroundColor = main_BGColor;
        
        UIView *contentView = [[UIView alloc]initWithFrame:CGRectMake(10, 10, CGRectGetWidth(tableHeadView.frame)-20, CGRectGetHeight(tableHeadView.frame)-15)];
        contentView.backgroundColor = [UIColor whiteColor];
        contentView.layer.masksToBounds = YES;
        contentView.layer.cornerRadius = 4;
        [tableHeadView addSubview:contentView];
        
        UIImageView *indexIV = ({
            UIImageView *imageView = [[UIImageView alloc]init];
            imageView.frame = CGRectMake(8, 6, 23, 23);
            
            [imageView setImage:[UIImage imageNamed:@"img_search"]];
            [imageView setContentMode:UIViewContentModeScaleAspectFit];
            imageView;
        });
        [contentView addSubview:indexIV];

        UITextField *searchTF = ({
            UITextField *textField = [[UITextField alloc]initWithFrame:CGRectMake(40, 0, CGRectGetWidth(contentView.frame)-40, CGRectGetHeight(contentView.frame))];
            textField.placeholder = @"搜索";
            textField.backgroundColor = [UIColor whiteColor];
            textField.textColor = RGBJ(113);
                        textField.delegate = self;
            textField.textAlignment = NSTextAlignmentLeft;
            textField;
        });
        [contentView addSubview:searchTF];
        
        tableHeadView;
    });
}

#pragma -mark textFleid
-(BOOL)textFieldShouldEndEditing:(UITextField *)textField{
    _searchTextStr = textField.text;
    [self reloadDataSource];
    return YES;
}

- (void)addContactAction
{
    AddFriendViewController *addController = [[AddFriendViewController alloc] init];
    [self.navigationController pushViewController:addController animated:YES];
}

-(void)config{
    self.showRefreshHeader = YES;
//    self.title = @"通讯录";
    self.tabBarController.tabBar.backgroundColor = [UIColor whiteColor];
    
    self.tableView.frame = CGRectMake(0, 0,self.view.frame.size.width, self.view.frame.size.height);
    self.tableView.sectionIndexColor = [UIColor colorWithRed:48/255.0 green:48/255.0 blue:48/255.0 alpha:1.0];
    self.tableView.sectionIndexBackgroundColor = [UIColor clearColor];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(UntreatedApplyCount) name:@"UntreatedApplyCount" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(userInfo) name:@"userInfo" object:nil];
}
-(void)userInfo{
    [self loaDate];
    [self.tableView reloadData];
}
-(void)UntreatedApplyCount{
    [self reloadApplyView];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
   
}

#pragma mark - 上拉刷新
-(void)loaDate{
    //保存所有好友数据
    [self saveAllFriendMsg];
}

#pragma mark - 保存所有好友信息
-(void)saveAllFriendMsg{
    {
        NSArray *idsArr = [[EMClient sharedClient].contactManager getContacts];
        
        if ([MyTool isObjectNULL:idsArr] || idsArr.count == 0) {
            
        }else{
            NSString *ids = nil;
            
            
            [self.nickNameArray removeAllObjects];
            [self.nickNameArray addObjectsFromArray:idsArr];
            
            for (int i = 0; i<idsArr.count; i++) {
                if (i == 0) {
                    ids = idsArr[0];
                }else{
                    ids = [NSString stringWithFormat:@"%@,%@",ids,idsArr[i]];
                }
            }
            WS(weakSelf)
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
                        if (![MyTool isNULL:weakSelf.searchTextStr]) {
                            if (![model.nickname containsString:weakSelf.searchTextStr]) {
                                [weakSelf.contactsSource removeObject:model.userid];
                            }
                        }
                    }];
                    [weakSelf.tableView reloadData];
                    [weakSelf _sortDataArray:self.contactsSource];
                }else{
                    
                    [MBProgressHUD showError:message];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                
            }];
        }
    }
}

-(void)friendsSortAction{
    for (int i =0; i<self.dataArray.count; i++) {
        NSArray *userSection = [self.dataArray objectAtIndex:(i)];
        for (int j =0; j<userSection.count; j++) {
            EaseUserModel *model = [userSection objectAtIndex:j];
            
            [self.nickNameArray addObject:model.nickname];
        }
        
    }
    
    NSString *data2 = [MyTool arrayToJson:self.nickNameArray];
    
    
    __weak typeof(self) weakself = self;
    [MyAPI AppgetNickNamesWithNames:data2 WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSLog(@"====%@",dic);
        NSDictionary *dic1 = [MyTool DictionaryWithJsonString: dic[@"data"]];
        self.dic = dic1;
        for (int i=0; i<self.nickNameArray.count; i++) {
            [MyTool SetInfoWith:[NSString stringWithFormat:@"%@nickName",weakself.nickNameArray[i]] AndValue:dic1[weakself.nickNameArray[i]][@"nickName"]];
            [MyTool SetInfoWith:[NSString stringWithFormat:@"%@head",weakself.nickNameArray[i]] AndValue:dic1[weakself.nickNameArray[i]][@"head"]];
        }
        
        [weakself.tableView reloadData];
        [weakself _sortDataArray:self.contactsSource];
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        
    }];
}

//初始化的时候加载好友信息
-(void)friendInfo{
    EMError *error = nil;
     __weak typeof(self) weakself = self;
    dispatch_queue_t queue = dispatch_queue_create("isFriend", DISPATCH_QUEUE_CONCURRENT);
    dispatch_async(queue, ^{
        EMError *error = nil;
         weakself.nickNameArray = [[EMClient sharedClient].contactManager getContactsFromServerWithError:&error];
        
    });

   
}
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return [self.dataArray count] + 1;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section == 0) {
//        NSString *check = [MyTool GetInfoWith:@"check"];
//        if ([check isEqualToString:@"1"]) {
//            return 3;
//        }else{
//            return 2;
//
//        }
        return 0;
    }
    return [[self.dataArray objectAtIndex:(section - 1)] count];
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 0 && indexPath.row == 1) {
        return 0;
    }
    return 45;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 0) {
        
        if (indexPath.row == 1) {
            static NSString *cellIdentifier = @"cellIdentifier";
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
            if (cell == nil)
            {
                cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                              reuseIdentifier:cellIdentifier];
            }
            return cell;
        }
        
        
        if (indexPath.row == 0) {
            NSString *CellIdentifier = @"addFriend";
            EaseUserCell *cell = (EaseUserCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
            if (cell == nil) {
                cell = [[EaseUserCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
            }
            cell.avatarView.image = [UIImage imageNamed:@"em_new_friends_icon"];
            cell.titleLabel.text = @"申请和通知";
            cell.avatarView.badge = self.unapplyCount;
            cell.avatarView.imageCornerRadius = 5;
            return cell;
        }
        
        NSString *CellIdentifier = @"commonCell";
        EaseUserCell *cell = (EaseUserCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[EaseUserCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        }
        
        if (indexPath.row == 1) {
            cell.avatarView.image = [UIImage imageNamed:@"img_services"];
            cell.titleLabel.text = @"系统客服";
        }
        
        NSString *check = [MyTool GetInfoWith:@"check"];
        if ([check isEqualToString:@"1"]) {
        if (indexPath.row == 2) {
            cell.avatarView.image = [UIImage imageNamed:@"em_groups_icon@2x"];
            cell.titleLabel.text = @"我的群组";
        }
        }
        cell.avatarView.backgroundColor  =[UIColor clearColor];
        cell.avatarView.imageCornerRadius = 5;
        return cell;
    } else{
        
        NSString *CellIdentifier = [EaseUserCell cellIdentifierWithModel:nil];
        EaseUserCell *cell = (EaseUserCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        
        
        if (cell == nil) {
            cell = [[EaseUserCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        }
        
        NSArray *userSection = [self.dataArray objectAtIndex:(indexPath.section - 1)];
        EaseUserModel *model = [userSection objectAtIndex:indexPath.row];
        UserProfileEntity *profileEntity = [[UserProfileManager sharedInstance] getUserProfileByUsername:model.buddy];
        if (profileEntity) {
            model.avatarURLPath = profileEntity.imageUrl;
            model.nickname = profileEntity.nickname == nil ? profileEntity.username : profileEntity.nickname;
        }
        cell.indexPath = indexPath;
        cell.delegate = self;
        cell.model = model;
        NSLog(@"%@",model.nickname);
        ZCZPeopleHXModel *propleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:model.nickname]];
        cell.titleLabel.text = propleModel.nickname;
        [cell.avatarView.imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(propleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        cell.avatarView.imageCornerRadius = 5;
        return cell;
    }
    return [UITableViewCell new];
}
#pragma mark - Table view delegate
//索引
- (NSArray *)sectionIndexTitlesForTableView:(UITableView *)tableView
{
    return self.sectionTitles;
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if (section == 0)
    {
        return 0;
    }
    else{
        return 22;
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    if (section == 0)
    {
        return nil;
    }
    
    UIView *contentView = [[UIView alloc] init];
    [contentView setBackgroundColor:[UIColor colorWithRed:236/255.0 green:236/255.0 blue:244/255.0 alpha:1.0]];
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, 100, 22)];
    label.backgroundColor = [UIColor clearColor];
    label.textColor = [UIColor colorWithRed:134/255.0 green:134/255.0 blue:134/255.0 alpha:1.0];
    [label setText:[self.sectionTitles objectAtIndex:(section - 1)]];
    [contentView addSubview:label];
    return contentView;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    NSInteger section = indexPath.section;
    NSInteger row = indexPath.row;
    if (section == 0) {
        if (row == 0) {
           
//            [self.navigationController pushViewController:[ApplyViewController shareController] animated:YES];
            ApplyViewController *vc = [ApplyViewController shareController];
        [self.navigationController pushViewController:vc animated:YES];
          
        }
        else if (row == 1)
        {
            
            ServiceViewController *vc = [[ServiceViewController alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
           
        }else{
            NSString *check = [MyTool GetInfoWith:@"check"];
            if ([check isEqualToString:@"1"]) {
            //群组的点击事件
            UserRoomViewController *vc = [[UserRoomViewController alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
            }
        }
    }else{
        if (self.isSelect == NO) {
            
            self.isSelect = YES;

        EaseUserModel *model = [[self.dataArray objectAtIndex:(section - 1)] objectAtIndex:row];
//            PeopleInfoViewController1 *vc= [[PeopleInfoViewController1 alloc]init];
//            vc.username = model.buddy;
//            vc.isSelf = NO;
//            [self.navigationController pushViewController:vc animated:YES];
        self.isSelect = NO;
        }
    }
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    if (indexPath.section == 0) {
        return NO;
    }
    return NO;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        NSString *loginUsername = [[EMClient sharedClient] currentUsername];
        EaseUserModel *model = [[self.dataArray objectAtIndex:(indexPath.section - 1)] objectAtIndex:indexPath.row];
        if ([model.buddy isEqualToString:loginUsername]) {
            UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"prompt", @"Prompt") message:NSLocalizedString(@"friend.notDeleteSelf", @"can't delete self") delegate:nil cancelButtonTitle:NSLocalizedString(@"ok", @"OK") otherButtonTitles:nil, nil];
            [alertView show];
            
            return;
        }
        
        self.indexPath = indexPath;
        UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"prompt", @"Prompt") message:@"删除联系人" delegate:self cancelButtonTitle:NSLocalizedString(@"cancel", @"Cancel") otherButtonTitles:NSLocalizedString(@"ok", @"OK"), nil];
        [alertView show];
    }
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (self.indexPath == nil)
    {
        return;
    }
    
    NSIndexPath *indexPath = self.indexPath;
    EaseUserModel *model = [[self.dataArray objectAtIndex:(indexPath.section - 1)] objectAtIndex:indexPath.row];
    self.indexPath = nil;
    
    if (buttonIndex == alertView.cancelButtonIndex)
    {
        EMError *error = [[EMClient sharedClient].contactManager deleteContact:model.buddy isDeleteConversation:NO];
        if (!error) {
            [self.tableView beginUpdates];
            [[self.dataArray objectAtIndex:(indexPath.section - 1)] removeObjectAtIndex:indexPath.row];
            [self.contactsSource removeObject:model.buddy];
            [self.tableView  deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
            [self.tableView endUpdates];
        }
        else{
            [self showHint:[NSString stringWithFormat:NSLocalizedString(@"deleteFailed", @"Delete failed:%@"), error.errorDescription]];
            [self.tableView reloadData];
        }
    }
    else
    {
        EMError *error = [[EMClient sharedClient].contactManager deleteContact:model.buddy isDeleteConversation:YES];
        if (!error) {
            [[EMClient sharedClient].chatManager deleteConversation:model.buddy isDeleteMessages:YES completion:nil];
            
            [self.tableView beginUpdates];
            [[self.dataArray objectAtIndex:(indexPath.section - 1)] removeObjectAtIndex:indexPath.row];
            [self.contactsSource removeObject:model.buddy];
            [self.tableView  deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
            [self.tableView endUpdates];
        }
        else{
            [self showHint:[NSString stringWithFormat:NSLocalizedString(@"deleteFailed", @"Delete failed:%@"), error.errorDescription]];
            [self.tableView reloadData];
        }
    }
}

#pragma mark - UIActionSheetDelegate

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (buttonIndex == actionSheet.cancelButtonIndex || _currentLongPressIndex == nil) {
        return;
    }
    NSIndexPath *indexPath = _currentLongPressIndex;
    EaseUserModel *model = [[self.dataArray objectAtIndex:(indexPath.section - 1)] objectAtIndex:indexPath.row];
    _currentLongPressIndex = nil;
    EMError *error = [[EMClient sharedClient].contactManager deleteContact:model.buddy isDeleteConversation:YES];
    if (!error) {
        [[EMClient sharedClient].chatManager deleteConversation:model.buddy isDeleteMessages:YES completion:nil];
        
        [self.tableView beginUpdates];
        [[self.dataArray objectAtIndex:(indexPath.section - 1)] removeObjectAtIndex:indexPath.row];
        [self.contactsSource removeObject:model.buddy];
        [self.tableView  deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
        [self.tableView endUpdates];
    }else{
        [self showHint:[NSString stringWithFormat:NSLocalizedString(@"deleteFailed", @"Delete failed:%@"), error.errorDescription]];
        [self.tableView reloadData];
    }
}

#pragma mark - EaseUserCellDelegate

- (void)cellLongPressAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 0 && indexPath.row >= 1) {
        return;
    }
    _currentLongPressIndex = indexPath;
    UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:NSLocalizedString(@"cancel", @"Cancel") destructiveButtonTitle:@"删除联系人" otherButtonTitles:nil, nil];
    [actionSheet showInView:[[UIApplication sharedApplication] keyWindow]];
}

#pragma mark - EMSearchControllerDelegate

- (void)cancelButtonClicked
{
    [[RealtimeSearchUtil currentUtil] realtimeSearchStop];
}

- (void)searchTextChangeWithString:(NSString *)aString
{
    __weak typeof(self) weakSelf = self;
    [[RealtimeSearchUtil currentUtil] realtimeSearchWithSource:self.contactsSource searchText:aString collationStringSelector:@selector(showName) resultBlock:^(NSArray *results) {
        if (results) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakSelf.resultController.displaySource removeAllObjects];
                [weakSelf.resultController.displaySource addObjectsFromArray:results];
                [weakSelf.resultController.tableView reloadData];
            });
        }
    }];
}

#pragma mark - action
- (void)_sortDataArray:(NSArray *)buddyList
{
    [self.dataArray removeAllObjects];
    [self.sectionTitles removeAllObjects];
    NSMutableArray *contactsSource = [NSMutableArray array];
    
    //从获取的数据中剔除黑名单中的好友
    NSArray *blockList = [[EMClient sharedClient].contactManager getBlackList];
    for (NSString *buddy in buddyList) {
        if (![blockList containsObject:buddy]) {
            [contactsSource addObject:buddy];
        }
    }
    
    if (![MyTool isNULL:_searchTextStr]) {
        
    }
    
    //建立索引的核心, 返回27，是a－z和＃
    UILocalizedIndexedCollation *indexCollation = [UILocalizedIndexedCollation currentCollation];
    [self.sectionTitles addObjectsFromArray:[indexCollation sectionTitles]];
    
    NSInteger highSection = [self.sectionTitles count];
    NSMutableArray *sortedArray = [NSMutableArray arrayWithCapacity:highSection];
    for (int i = 0; i < highSection; i++) {
        NSMutableArray *sectionArray = [NSMutableArray arrayWithCapacity:1];
        [sortedArray addObject:sectionArray];
    }
    
    //按首字母分组
    for (NSString *buddy in contactsSource) {
        EaseUserModel *model = [[EaseUserModel alloc] initWithBuddy:buddy];
        if (model) {
            model.avatarImage = [UIImage imageNamed:@"EaseUIResource.bundle/user"];
            model.nickname = [[UserProfileManager sharedInstance] getNickNameWithUsername:buddy];
            
            
            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:buddy]];
            NSString *firstLetter = peopleModel.nickname;

            NSInteger section;
            if (firstLetter.length > 0) {
                section = [indexCollation sectionForObject:[firstLetter substringToIndex:1] collationStringSelector:@selector(uppercaseString)];
            } else {
                section = [sortedArray count] - 1;
            }
            
            NSMutableArray *array = [sortedArray objectAtIndex:section];
            [array addObject:model];
        }
    }
    
    //每个section内的数组排序
    for (int i = 0; i < [sortedArray count]; i++) {
        NSArray *array = [[sortedArray objectAtIndex:i] sortedArrayUsingComparator:^NSComparisonResult(EaseUserModel *obj1, EaseUserModel *obj2) {
            ZCZPeopleHXModel *peopleModel1 = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:obj1.buddy]];
            NSString *firstLetter1 = peopleModel1.nickname;

            firstLetter1 = [[firstLetter1 substringToIndex:1] uppercaseString];
            
            NSString *firstLetter2 = peopleModel1.nickname;

            firstLetter2 = [[firstLetter2 substringToIndex:1] uppercaseString];
            
            return [firstLetter1 caseInsensitiveCompare:firstLetter2];
        }];
        [sortedArray replaceObjectAtIndex:i withObject:[NSMutableArray arrayWithArray:array]];
    }
    
    //去掉空的section
    for (NSInteger i = [sortedArray count] - 1; i >= 0; i--) {
        NSArray *array = [sortedArray objectAtIndex:i];
        if ([array count] == 0) {
            [sortedArray removeObjectAtIndex:i];
            [self.sectionTitles removeObjectAtIndex:i];
        }
    }
    
    [self.dataArray addObjectsFromArray:sortedArray];
    [self.tableView reloadData];
}

#pragma mark - data

- (void)tableViewDidTriggerHeaderRefresh
{

    __weak typeof(self) weakself = self;
     dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        EMError *error = nil;
        NSArray *buddyList = [[EMClient sharedClient].contactManager getContactsFromServerWithError:&error];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self hideHud];
        });
        if (!error) {
            [[EMClient sharedClient].contactManager getBlackListFromServerWithError:&error];
            if (!error) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [weakself.contactsSource removeAllObjects];
                    
                    for (NSInteger i = (buddyList.count - 1); i >= 0; i--) {
                        NSString *username = [buddyList objectAtIndex:i];
                        [weakself.contactsSource addObject:username];
                    }
                    [weakself _sortDataArray:self.contactsSource];
                    [weakself loaDate];
                });
            }
        }
        else {
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakself showHint:NSLocalizedString(@"loadDataFailed", @"Load data failed.")];
                [weakself reloadDataSource];
            });
        }
        [weakself tableViewDidFinishTriggerHeader:YES reload:NO];
    });
}

#pragma mark - public

- (void)reloadDataSource
{
    [self.dataArray removeAllObjects];
    [self.contactsSource removeAllObjects];
    
    NSArray *buddyList = [[EMClient sharedClient].contactManager getContacts];
    
    for (NSString *buddy in buddyList) {
        [self.contactsSource addObject:buddy];
    }
    
    [self loaDate];
}

- (void)reloadApplyView
{
    NSInteger count = [[[ApplyViewController shareController] dataSource] count];
    self.unapplyCount = count;
    [self.tableView reloadData];
}

- (void)reloadGroupView
{
    [self reloadApplyView];
    
    if (_groupController) {
        [_groupController tableViewDidTriggerHeaderRefresh];
    }
}

- (void)addFriendAction
{
    AddFriendViewController *addController = [[AddFriendViewController alloc] init];
    
    [self.navigationController pushViewController:addController animated:YES];
}

@end
