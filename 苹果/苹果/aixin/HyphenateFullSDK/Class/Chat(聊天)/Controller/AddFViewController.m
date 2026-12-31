//
//  AddFViewController.m
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "AddFViewController.h"
#import "MJRefresh.h"
#import "AddFriendViewController.h"
#import "ApplyViewController.h"
#import "ServiceViewController.h"
#import "RealtimeSearchUtil.h"
#import "ChatViewController.h"
#import "UserProfileManager.h"
#import "BaseTableViewCell.h"
#import "DuiCell.h"
#import "MyAPI.h"
@interface AddFViewController ()<UIActionSheetDelegate, EaseUserCellDelegate>
{
    NSIndexPath *_currentLongPressIndex;
}
@property (nonatomic) NSInteger unapplyCount;

@property (nonatomic) NSIndexPath *indexPath;
@property (strong, nonatomic) NSMutableArray *sectionTitles;
@property (strong, nonatomic) NSMutableArray *contactsSource;
@property (strong, nonatomic) NSMutableArray *cellDataSource;
@property(strong,nonatomic)NSMutableArray *nickNameArray;
@property (strong,nonatomic)NSDictionary *dic;
@end

@implementation AddFViewController
-(NSMutableArray *)cellDataSource{
    if (_cellDataSource == nil) {
        _cellDataSource = [NSMutableArray array];
    }
    return _cellDataSource;
}
-(NSMutableArray *)nickNameArray{
    if (_nickNameArray == nil) {
        _nickNameArray = [NSMutableArray array];
    }
    return _nickNameArray;
}
- (void)viewDidLoad {
    [super viewDidLoad];
     [self.tableView registerNib:[UINib nibWithNibName:@"DuiCell" bundle:nil] forCellReuseIdentifier:@"duicell"];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = @"选择联系人";
    UIButton *addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 50, 20)];
    [addButton setTitle:@"添加"  forState:UIControlStateNormal];
    [addButton addTarget:self action:@selector(addFriendAction) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *addFriendItem = [[UIBarButtonItem alloc] initWithCustomView:addButton];
    self.navigationItem.rightBarButtonItems = @[addFriendItem];
    _contactsSource = [NSMutableArray array];
    _sectionTitles = [NSMutableArray array];
    // 环信UIdemo中有用到Parse, 加载用户好友个人信息
    [[UserProfileManager sharedInstance] loadUserProfileInBackgroundWithBuddy:self.contactsSource saveToLoacal:YES completion:NULL];
    self.tableView.sectionIndexColor = [UIColor colorWithRed:48/255.0 green:48/255.0 blue:48/255.0 alpha:1.0];
    self.tableView.sectionIndexBackgroundColor = [UIColor clearColor];
}
-(void)loaDate{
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
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            NSArray *arr = [retmodel.retData isKindOfClass:[NSArray class]] ? retmodel.retData : @[];
            NSMutableDictionary *dic1 = [NSMutableDictionary dictionary];
            for (NSDictionary *item in arr) {
                NSString *uid = [NSString stringWithFormat:@"%@", item[@"userid"]];
                if (uid.length > 0) {
                    NSDictionary *info = @{@"nickName": item[@"nickname"] ?: @"", @"head": item[@"headImg"] ?: @""};
                    dic1[uid] = info;
                    dic1[[NSString stringWithFormat:@"%@-aixin", uid]] = info;
                }
                NSString *nick = item[@"nickname"];
                if (nick.length > 0) {
                    dic1[nick] = @{@"nickName": nick, @"head": item[@"headImg"] ?: @""};
                }
            }
            weakself.dic = dic1;
            for (int i=0; i<weakself.nickNameArray.count; i++) {
                NSString *key = weakself.nickNameArray[i];
                NSDictionary *info = dic1[key];
                if (!info) {
                    NSString *plain = [key stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
                    info = dic1[plain];
                }
                [MyTool SetInfoWith:[NSString stringWithFormat:@"%@nickName", key] AndValue:info[@"nickName"]];
                [MyTool SetInfoWith:[NSString stringWithFormat:@"%@head", key] AndValue:info[@"head"]];
            }
            [weakself.cellDataSource removeAllObjects];
            [weakself reloadDataSource];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {

    }];
    
}

//保存按钮点击事件
-(void)addFriendAction{
    __weak typeof(self) weakself = self;
    NSMutableArray *array = [NSMutableArray array];
    BOOL ctr = NO;
    for (int i=0; i<self.cellDataSource.count; i++) {
        DuiCell *cell = self.cellDataSource[i];
        if (cell.isSelected) {
            ctr = YES;
            if([self.roomMasterName isEqualToString:cell.realname]){
                [MBProgressHUD showError:@"您已经在房间了"];
            }else{
                [array addObject:cell.realname];
            }
            
        }
    }

    NSString *data2 = [MyTool arrayToJson:array];
    [MyAPI AppBatchAddCustomerWithRoomId:self.chatroomId WithNames:data2 WithType:self.roomType WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary*)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        if ([result boolValue] == YES){
            [[NSNotificationCenter defaultCenter] removeObserver:self];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"addman" object:nil];
            [weakself.navigationController popViewControllerAnimated:YES];
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showError:@"连接超时"];
    }];

}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return [self.dataArray count] + 1;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section == 0) {
        return 0;
    }
    return [[self.dataArray objectAtIndex:(section - 1)] count];
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 0) {
        return 0;
    }
    return 60;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    DuiCell *cell = (DuiCell *)[tableView dequeueReusableCellWithIdentifier:@"duicell"];
    
    
    if (cell == nil) {
        cell = [[DuiCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"duicell"];
    }
    NSArray *userSection = [self.dataArray objectAtIndex:(indexPath.section - 1)];
    EaseUserModel *model = [userSection objectAtIndex:indexPath.row];
    UserProfileEntity *profileEntity = [[UserProfileManager sharedInstance] getUserProfileByUsername:model.buddy];
    if (profileEntity) {
        model.avatarURLPath = profileEntity.imageUrl;
        model.nickname = profileEntity.nickname == nil ? profileEntity.username : profileEntity.nickname;
    }
    cell.indexPath = indexPath;
    if (cell.isSelected) {
        cell.icon1.image = [UIImage imageNamed:@"dui1"];
    }else{
         cell.icon1.image = [UIImage imageNamed:@"dui2"];
    }
    cell.realname = model.buddy;
    cell.icon2.image = [UIImage imageNamed:@"defaoutUser"];
    cell.name.text = model.nickname;
    cell.isSelected = NO;
    cell.selectionStyle = main_BGSelected_style;
    [self.cellDataSource addObject:cell];
 
    
    
    if (self.dic != nil) {
        cell.name.text = self.dic[model.buddy][@"nickName"];
        NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,self.dic[model.buddy][@"head"]]];
        [cell.icon2 sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        
    }

    return cell;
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
    [label setText:[self.sectionTitles objectAtIndex:(section - 1)]];
    [contentView addSubview:label];
    return contentView;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    DuiCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    cell.isSelected = !cell.isSelected;
    if (cell.isSelected) {
        cell.icon1.image = [UIImage imageNamed:@"dui1"];
    }else{
        cell.icon1.image = [UIImage imageNamed:@"dui2"];
    }
    for (int i=0; i<self.cellDataSource.count; i++) {
        DuiCell *cell1 = self.cellDataSource[i];
        if ([cell1.realname isEqualToString:cell.realname]) {
            [self.cellDataSource replaceObjectAtIndex:i withObject:cell];
        }
    }
    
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
            
            NSString *firstLetter = [EaseChineseToPinyin pinyinFromChineseString:[[UserProfileManager sharedInstance] getNickNameWithUsername:buddy]];
            NSInteger section;
            if (self.dic != nil) {
                firstLetter = self.dic[buddy][@"nickName"];
                
                
            }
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
            NSString *firstLetter1 = [EaseChineseToPinyin pinyinFromChineseString:obj1.buddy];
            firstLetter1 = [[firstLetter1 substringToIndex:1] uppercaseString];
            
            NSString *firstLetter2 = [EaseChineseToPinyin pinyinFromChineseString:obj2.buddy];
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
    [self showHudInView:self.view hint:NSLocalizedString(@"loadData", @"Load data...")];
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
    [self _sortDataArray:self.contactsSource];
    
    [self.tableView reloadData];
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





@end
