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

#import "AddFriendViewController.h"

#import "ApplyViewController.h"
#import "AddFriendCell.h"
#import "InvitationManager.h"
#import "MyAPI.h"
#import "PeoPleInfo.h"
#import "CWTXLCell.h"
#import "AdressBookVC.h"
#import "SweepViewController.h"
@import Contacts;

@interface AddFriendViewController ()<UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate>

@property (strong, nonatomic) UITableView *tableView;
@property (strong, nonatomic) NSMutableArray *dataSource;

@property (strong, nonatomic) UIView *headerView;
@property (strong, nonatomic) UITextField *textField;
@property (strong, nonatomic) NSIndexPath *selectedIndexPath;
@property (strong,nonatomic)ZCZPeopleHXModel *model;
@property (nonatomic,assign)BOOL isCtr;

@end

@interface PhoneContactsViewController : BaseViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic,strong) UITableView *tableView;
@property (nonatomic,strong) NSArray *dataSource;
@end

@implementation AddFriendViewController


- (void)viewDidLoad
{
    [super viewDidLoad];
    self.isCtr = NO;
    // Do any additional setup after loading the view.
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        [self setEdgesForExtendedLayout:UIRectEdgeNone];
    }
    self.title = @"添加好友";
    self.view.backgroundColor = DH_UIColorFromRGB(0xF5F5F5);
    
    self.headerView = [[UIView alloc]init];
    [self.view addSubview:self.headerView];
    [self.headerView mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(10);
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(160);
    }];
    [self createUI];
    
    self.dataSource = [NSMutableArray array];
    
    self.tableView = [[UITableView alloc] init];//WithFrame:CGRectMake(0, CGRectGetMaxY(self.headerView.frame), self.view.frame.size.width, self.view.frame.size.height - CGRectGetMaxY(self.headerView.frame)) style:UITableViewStylePlain]
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = DH_UIColorFromRGB(0xF5F5F5);
    [self.tableView registerNib:[UINib nibWithNibName:@"CWTXLCell" bundle:nil] forCellReuseIdentifier:@"CWTXLCell"];
    [self.view addSubview:self.tableView];
    self.tableView.separatorColor = DH_UIColorFromRGB(0xededed);
    self.tableView.separatorInset = UIEdgeInsetsMake(0, 60, 0, 0);
    [self.tableView mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom).offset(10);
        make.left.right.bottom.equalTo(self.view);
    }];
    
    UIView *footerView = [[UIView alloc] init];
    footerView.backgroundColor = [UIColor colorWithRed:0.88 green:0.88 blue:0.88 alpha:1.0];
    self.tableView.tableFooterView = footerView;
    
  
}

-(void)createUI{
    UIView *searchCard = [[UIView alloc] init];
    searchCard.backgroundColor = [UIColor whiteColor];
    searchCard.layer.cornerRadius = 10;
    searchCard.layer.masksToBounds = YES;
    [self.headerView addSubview:searchCard];
    [searchCard mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView);
        make.left.equalTo(self.headerView).offset(10);
        make.right.equalTo(self.headerView).offset(-10);
        make.height.mas_equalTo(50);
    }];

    UIView *searchBox = [[UIView alloc] init];
    searchBox.backgroundColor = DH_UIColorFromRGB(0xF0F0F0);
    searchBox.layer.cornerRadius = 8;
    searchBox.layer.masksToBounds = YES;
    [searchCard addSubview:searchBox];
    [searchBox mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(searchCard).offset(10);
        make.top.equalTo(searchCard).offset(7);
        make.height.mas_equalTo(36);
        make.right.equalTo(searchCard).offset(-70);
    }];

    UIImageView *img = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"sousuo"]];
    [searchBox addSubview:img];
    [img mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(searchBox).offset(10);
        make.centerY.equalTo(searchBox);
        make.height.width.mas_equalTo(16);
    }];

    self.textField = [[UITextField alloc] init];
    self.textField.font = [MyTool FONT:14];
    self.textField.textColor = DH_UIColorFromRGB(0x333333);
    self.textField.placeholder = @"微信号/手机号";
    self.textField.delegate = self;
    self.textField.returnKeyType = UIReturnKeySearch;
    self.textField.clearButtonMode = UITextFieldViewModeWhileEditing;
    [searchBox addSubview:self.textField];
    [self.textField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(searchBox).offset(32);
        make.right.equalTo(searchBox).offset(-8);
        make.centerY.equalTo(searchBox);
        make.height.mas_equalTo(36);
    }];

    UIButton *btn = [[UIButton alloc] init];
    [btn setTitle:@"搜索" forState:0];
    [btn setTitleColor:DH_UIColorFromRGB(0xFE575D) forState:0];
    btn.titleLabel.font = [MyTool FONT:14];
    [btn addTarget:self action:@selector(searchMethod) forControlEvents:UIControlEventTouchUpInside];
    [searchCard addSubview:btn];
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(searchCard).offset(-10);
        make.centerY.equalTo(searchCard);
        make.height.mas_equalTo(36);
        make.width.mas_equalTo(52);
    }];

    UIView *optionsCard = [[UIView alloc] init];
    optionsCard.backgroundColor = [UIColor whiteColor];
    optionsCard.layer.cornerRadius = 10;
    optionsCard.layer.masksToBounds = YES;
    [self.headerView addSubview:optionsCard];
    [optionsCard mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(searchCard.mas_bottom).offset(10);
        make.left.equalTo(self.headerView).offset(10);
        make.right.equalTo(self.headerView).offset(-10);
        make.height.mas_equalTo(100);
    }];

    for (int i = 0; i < 2; i++) {
        UIControl *ctrl = [[UIControl alloc] init];
        ctrl.tag = 100 + i;
        [ctrl addTarget:self action:@selector(ctrlMethod:) forControlEvents:UIControlEventTouchUpInside];
        [optionsCard addSubview:ctrl];
        [ctrl mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(optionsCard).offset(i * 50);
            make.left.right.equalTo(optionsCard);
            make.height.mas_equalTo(50);
        }];

        UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:(i == 0 ? @"saoysao" : @"sjlxr")]];
        [ctrl addSubview:icon];
        [icon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(ctrl).offset(16);
            make.centerY.equalTo(ctrl);
            make.height.width.mas_equalTo(24);
        }];

        UILabel *label = [[UILabel alloc] init];
        label.text = (i == 0 ? @"扫一扫" : @"手机联系人");
        label.textColor = DH_UIColorFromRGB(0x333333);
        label.font = [MyTool FONT:15];
        [ctrl addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(ctrl).offset(52);
            make.centerY.equalTo(ctrl);
        }];

        UILabel *arrow = [[UILabel alloc] init];
        arrow.text = @"›";
        arrow.textColor = DH_UIColorFromRGB(0xC7C7CC);
        arrow.font = [UIFont systemFontOfSize:22];
        arrow.textAlignment = NSTextAlignmentRight;
        [ctrl addSubview:arrow];
        [arrow mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(ctrl).offset(-16);
            make.centerY.equalTo(ctrl);
        }];

        if (i == 0) {
            UIView *line = [[UIView alloc] init];
            line.backgroundColor = DH_UIColorFromRGB(0xEDEDED);
            [optionsCard addSubview:line];
            [line mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(optionsCard).offset(50);
                make.left.equalTo(optionsCard).offset(52);
                make.right.equalTo(optionsCard);
                make.height.mas_equalTo(0.5);
            }];
        }
    }
}

-(void)ctrlMethod:(UIControl *)ctrl{
    if (ctrl.tag == 100) {
        [self.navigationController pushViewController:[SweepViewController new] animated:YES];
    }else{
        [self.navigationController pushViewController:[PhoneContactsViewController new] animated:YES];
    }
}

-(void)searchMethod{
    [self searchAction];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(void)loadData{
    
    self.model = nil;
    [self.dataSource removeAllObjects];
    [self.tableView reloadData];
    [self showHudInView:self.view hint:@"正在查找..."];
    
    [MyAPI AppCheckUserInfoWithName:_textField.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [self hideHud];
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:retmodel.retData];
            [MyTool savePeopleMsg:model AndHomeId:model.userid];
            self.model = model;
            [self beginSearch];
        } else {
            [MBProgressHUD showError:retmodel.retMsg];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [self hideHud];
    }];
}

- (NSString *)buddyUsername
{
    NSString *buddyName = self.model.userid;
    if (buddyName.length > 0 && ![buddyName hasSuffix:@"-aixin"]) {
        buddyName = [NSString stringWithFormat:@"%@-aixin", buddyName];
    }
    return buddyName;
}

- (BOOL)isSelfBuddy:(NSString *)buddyName
{
    NSString *loginUsername = [[EMClient sharedClient] currentUsername];
    return loginUsername.length > 0 && [buddyName isEqualToString:loginUsername];
}

- (BOOL)hasIncomingBuddyRequest:(NSString *)buddyName
{
    for (ApplyEntity *entity in [[ApplyViewController shareController] dataSource]) {
        if (!entity.sent && [entity.style intValue] == ApplyStyleFriend && [entity.applicantUsername isEqualToString:buddyName]) {
            return YES;
        }
    }
    return NO;
}

- (void)showAlertWithTitle:(NSString *)title message:(NSString *)message
{
    UIAlertController *alertView = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [alertView addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"ok", @"OK") style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alertView animated:YES completion:nil];
}

- (void)clearSearchResult
{
    self.model = nil;
    [self.dataSource removeAllObjects];
    [self.tableView reloadData];
}

- (void)configureAddButtonForCell:(CWTXLCell *)cell
{
    NSString *buddyName = [self buddyUsername];
    if (buddyName.length == 0) {
        return;
    }
    if ([self isSelfBuddy:buddyName]) {
        [cell.addBtn setTitle:@"自己" forState:UIControlStateNormal];
        cell.addBtn.enabled = NO;
    } else if ([self didBuddyExist:buddyName]) {
        [cell.addBtn setTitle:@"已是好友" forState:UIControlStateNormal];
        cell.addBtn.enabled = NO;
    } else if ([self hasSendBuddyRequest:buddyName]) {
        [cell.addBtn setTitle:@"已发送" forState:UIControlStateNormal];
        cell.addBtn.enabled = NO;
    } else if ([self hasIncomingBuddyRequest:buddyName]) {
        [cell.addBtn setTitle:@"待同意" forState:UIControlStateNormal];
        cell.addBtn.enabled = YES;
    } else {
        [cell.addBtn setTitle:@"添加好友" forState:UIControlStateNormal];
        cell.addBtn.enabled = YES;
    }
}

- (void)handleAddFriendAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    NSString *buddyName = [self buddyUsername];
    if (buddyName.length == 0) {
        return;
    }
    if ([self isSelfBuddy:buddyName]) {
        [self showAlertWithTitle:NSLocalizedString(@"prompt", @"Prompt")
                         message:NSLocalizedString(@"friend.notAddSelf", @"can't add yourself as a friend")];
        return;
    }
    if ([self didBuddyExist:buddyName]) {
        NSString *message = [NSString stringWithFormat:NSLocalizedString(@"friend.repeat", @"'%@'has been your friend!"), buddyName];
        [self showAlertWithTitle:message message:nil];
        return;
    }
    if ([self hasSendBuddyRequest:buddyName]) {
        NSString *message = [NSString stringWithFormat:NSLocalizedString(@"friend.repeatApply", @"you have send fridend request to '%@'!"), buddyName];
        [self showAlertWithTitle:message message:nil];
        return;
    }
    if ([self hasIncomingBuddyRequest:buddyName]) {
        NSString *message = [NSString stringWithFormat:NSLocalizedString(@"friend.repeatInvite", @"%@ have sent the application to you"), buddyName];
        [self showAlertWithTitle:NSLocalizedString(@"prompt", @"Prompt") message:message];
        return;
    }
    self.selectedIndexPath = indexPath;
    [self showMessageAlertView];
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
    CWTXLCell * cell = [CWTXLCell cellShareInstnce:tableView with:indexPath];
    cell.idx = indexPath;
    if (self.model != nil) {
        NSString *name = self.model.nickname;
        if ([MyTool JudgeIsEmpty:name]) {
            name = self.model.userid;
        }
        cell.titleLB.text = name;
        if (![MyTool JudgeIsEmpty:self.model.avatarUrl]) {
            [cell.icon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        } else {
            cell.icon.image = [UIImage imageNamed:@"defaoutUser"];
        }
    } else {
        cell.titleLB.text = self.dataSource.count > indexPath.row ? self.dataSource[indexPath.row] : @"";
        cell.icon.image = [UIImage imageNamed:@"defaoutUser"];
    }
    __weak typeof(self) weakSelf = self;
    cell.block = ^(NSIndexPath *idx) {
        weakSelf.selectedIndexPath = idx;
        [weakSelf handleAddFriendAtIndexPath:idx];
    };
    [self configureAddButtonForCell:cell];
    return cell;
    
//    static NSString *CellIdentifier = @"AddFriendCell";
//    AddFriendCell *cell = (AddFriendCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
//    if (cell == nil) {
//        cell = [[AddFriendCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
//    }
//    cell.imageView.image = [UIImage imageNamed:@"defaoutUser"];
//    cell.textLabel.text = [self.dataSource objectAtIndex:indexPath.row];
//    if (self.model != nil) {
//      [cell.imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
//        cell.textLabel.text = self.model.nickname;
//    }
//    return cell;
}
#pragma mark - Table view delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [self handleAddFriendAtIndexPath:indexPath];
}

#pragma mark - UITextFieldDelegate

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    [self searchAction];
    return YES;
}

#pragma mark - action

- (void)searchAction
{
    [_textField resignFirstResponder];
    NSString *keyword = [_textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (keyword.length == 0) {
        [MBProgressHUD showError:@"请输入账号/手机号"];
        return;
    }
    _textField.text = keyword;
    [self loadData];
    
}
-(void)beginSearch{
    NSString *buddyName = [self buddyUsername];
    NSString *loginUsername = [[EMClient sharedClient] currentUsername];
    if (loginUsername == nil) {
        [MyTool loginHuanxin];
    }
    if (buddyName.length > 0 && [self isSelfBuddy:buddyName]) {
        [self showAlertWithTitle:NSLocalizedString(@"prompt", @"Prompt")
                         message:NSLocalizedString(@"friend.notAddSelf", @"can't add yourself as a friend")];
        [self clearSearchResult];
        return;
    }
    if (buddyName.length > 0 && [self hasIncomingBuddyRequest:buddyName]) {
        NSString *str = [NSString stringWithFormat:NSLocalizedString(@"friend.repeatInvite", @"%@ have sent the application to you"), buddyName];
        [self showAlertWithTitle:NSLocalizedString(@"prompt", @"Prompt") message:str];
        [self clearSearchResult];
        return;
    }
    if (_textField.text.length > 0) {
        [self.dataSource removeAllObjects];
        [self.dataSource addObject:_textField.text];
        [self.tableView reloadData];
    }
}

- (BOOL)hasSendBuddyRequest:(NSString *)buddyName
{
    for (ApplyEntity *entity in [[ApplyViewController shareController] dataSource]) {
        if (entity.sent && [entity.style intValue] == ApplyStyleFriend && [entity.applicantUsername isEqualToString:buddyName]) {
            return YES;
        }
    }
    return NO;
}

- (BOOL)didBuddyExist:(NSString *)buddyName
{
    NSArray *userlist = [[EMClient sharedClient].contactManager getContacts];
    for (NSString *username in userlist) {
        if ([username isEqualToString:buddyName]){
            return YES;
        }
    }
    return NO;
}

- (void)showMessageAlertView
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil message:NSLocalizedString(@"saySomething", @"say somthing") preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:nil];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"cancel", @"Cancel") style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"ok", @"OK") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        UITextField *messageTextField = alert.textFields.firstObject;
        NSString *messageStr = @"";
        NSString *username = [[EMClient sharedClient] currentUsername];
        ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:username]];
        if (peopleModel.nickname.length == 0) {
            NSString *plainId = [username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
            peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:plainId]];
        }
        username = peopleModel.nickname;
        if (username.length == 0) {
            username = [[MyTool getLastLoginUserName] length] > 0 ? [MyTool getLastLoginUserName] : @"我";
        }
        if (messageTextField.text.length > 0) {
            messageStr = [NSString stringWithFormat:@"%@", messageTextField.text];
        } else {
            messageStr = [NSString stringWithFormat:NSLocalizedString(@"friend.somebodyInvite", @"%@ invite you as a friend"), username];
        }
        [self sendFriendApplyAtIndexPath:self.selectedIndexPath message:messageStr];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)sendFriendApplyAtIndexPath:(NSIndexPath *)indexPath
                           message:(NSString *)message
{
    NSString *buddyName = [self buddyUsername];
    if (buddyName && buddyName.length > 0) {
        [self showHudInView:self.view hint:NSLocalizedString(@"friend.sendApply", @"sending application...")];
        EMError *error = [[EMClient sharedClient].contactManager addContact:buddyName message:message];
        
        [self hideHud];
        if (error) {
            [self showHint:NSLocalizedString(@"friend.sendApplyFail", @"send application fails, please operate again")];
        }
        else{
            [self showHint:NSLocalizedString(@"friend.sendApplySuccess", @"send successfully")];
            NSMutableDictionary *applyDic = [NSMutableDictionary dictionary];
            [applyDic setObject:(self.model.nickname.length > 0 ? self.model.nickname : buddyName) forKey:@"title"];
            [applyDic setObject:buddyName forKey:@"username"];
            [applyDic setObject:(message.length > 0 ? message : @"申请加为好友") forKey:@"applyMessage"];
            [applyDic setObject:[NSNumber numberWithInteger:ApplyStyleFriend] forKey:@"applyStyle"];
            [applyDic setObject:@YES forKey:@"sent"];
            [[ApplyViewController shareController] addNewApply:applyDic];
            [self.view endEditing:YES];
            [self.navigationController popViewControllerAnimated:YES];
        }
    }
}
-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self.view endEditing:YES];
}
@end

@implementation PhoneContactsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"手机联系人";
    self.view.backgroundColor = [UIColor whiteColor];
    self.dataSource = @[];

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.tableFooterView = [[UIView alloc] init];
    [self.view addSubview:self.tableView];

    [self requestContacts];
}

- (void)requestContacts {
    CNContactStore *store = [[CNContactStore alloc] init];
    __weak typeof(self) weakSelf = self;
    [store requestAccessForEntityType:CNEntityTypeContacts completionHandler:^(BOOL granted, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!granted) {
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"无法访问通讯录" message:@"请在系统设置中允许爱信访问通讯录" preferredStyle:UIAlertControllerStyleAlert];
                [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
                [weakSelf presentViewController:alert animated:YES completion:nil];
                return;
            }
            [weakSelf loadContactsWithStore:store];
        });
    }];
}

- (void)loadContactsWithStore:(CNContactStore *)store {
    CNContactFetchRequest *request = [[CNContactFetchRequest alloc] initWithKeysToFetch:@[CNContactGivenNameKey, CNContactFamilyNameKey, CNContactPhoneNumbersKey]];
    NSMutableArray *list = [NSMutableArray array];
    NSError *error = nil;
    [store enumerateContactsWithFetchRequest:request error:&error usingBlock:^(CNContact * _Nonnull contact, BOOL * _Nonnull stop) {
        NSString *name = [NSString stringWithFormat:@"%@%@", contact.familyName ?: @"", contact.givenName ?: @""];
        name = [name stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (name.length == 0) {
            name = @"未命名";
        }
        for (CNLabeledValue *phoneValue in contact.phoneNumbers) {
            CNPhoneNumber *phoneNumber = phoneValue.value;
            NSString *number = phoneNumber.stringValue;
            if (number.length > 0) {
                [list addObject:@{@"name": name, @"phone": number}];
                break;
            }
        }
    }];
    self.dataSource = list;
    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PhoneContactCell"];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"PhoneContactCell"];
    }
    NSDictionary *contact = self.dataSource[indexPath.row];
    cell.textLabel.text = contact[@"name"];
    cell.textLabel.font = [MyTool FONT:16];
    cell.detailTextLabel.text = contact[@"phone"];
    cell.detailTextLabel.font = [MyTool FONT:13];
    cell.detailTextLabel.textColor = [UIColor grayColor];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *contact = self.dataSource[indexPath.row];
    [self searchPhone:contact[@"phone"] name:contact[@"name"]];
}

- (void)searchPhone:(NSString *)phone name:(NSString *)name {
    [self showHudInView:self.view hint:@"正在查找..."];
    __weak typeof(self) weakSelf = self;
    [MyAPI AppCheckUserInfoWithName:phone WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess) {
            ZCZPeopleHXModel *model = [ZCZPeopleHXModel mj_objectWithKeyValues:ret.retData];
            [weakSelf showUser:model phone:phone name:name];
        } else {
            [MBProgressHUD showError:ret.retMsg];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [weakSelf hideHud];
        [MBProgressHUD showError:@"连接超时"];
    }];
}

- (void)showUser:(ZCZPeopleHXModel *)model phone:(NSString *)phone name:(NSString *)name {
    if (model.userid.length == 0) {
        [MBProgressHUD showError:@"该手机号未注册爱信"];
        return;
    }
    NSString *buddyName = [NSString stringWithFormat:@"%@-aixin", model.userid];
    if ([buddyName isEqualToString:[[EMClient sharedClient] currentUsername]]) {
        [MBProgressHUD showError:@"这是你自己的账号"];
        return;
    }
    if ([[[EMClient sharedClient].contactManager getContacts] containsObject:buddyName]) {
        [MBProgressHUD showError:@"对方已经是你的好友"];
        return;
    }
    NSString *nickName = model.nickname.length > 0 ? model.nickname : name;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nickName message:[NSString stringWithFormat:@"手机号：%@", phone] preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"添加好友" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        EMError *error = [[EMClient sharedClient].contactManager addContact:buddyName message:@"通过手机联系人添加好友"];
        if (error) {
            [MBProgressHUD showError:error.errorDescription];
        } else {
            [MBProgressHUD showSuccess:@"已发送好友申请"];
        }
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
