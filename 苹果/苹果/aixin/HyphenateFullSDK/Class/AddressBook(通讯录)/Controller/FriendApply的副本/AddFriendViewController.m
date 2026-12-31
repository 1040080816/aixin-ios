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

@interface AddFriendViewController ()<UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIAlertViewDelegate>

@property (strong, nonatomic) UITableView *tableView;
@property (strong, nonatomic) NSMutableArray *dataSource;

@property (strong, nonatomic) UIView *headerView;
@property (strong, nonatomic) UITextField *textField;
@property (strong, nonatomic) NSIndexPath *selectedIndexPath;
@property (strong,nonatomic)ZCZPeopleHXModel *model;
@property (nonatomic,assign)BOOL isCtr;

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
        make.top.equalTo(self.view).offset(5);
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(154);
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
    
    UIButton *searchButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 60, 44)];
    searchButton.accessibilityIdentifier = @"search_contact";
    [searchButton setTitle:@"搜索" forState:UIControlStateNormal];
    [searchButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [searchButton setTitleColor:[UIColor grayColor] forState:UIControlStateHighlighted];
    [searchButton addTarget:self action:@selector(searchAction) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationItem setRightBarButtonItem:[[UIBarButtonItem alloc] initWithCustomView:searchButton]];
  
}

-(void)createUI{
    UIView * headview1 = [[UIView alloc]init];
    headview1.backgroundColor = [UIColor whiteColor];
    [self.headerView addSubview:headview1];
    [headview1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.headerView);
        make.height.mas_equalTo(64);
    }];
    
    UIImageView * img = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"sousuo"]];
    [headview1 addSubview:img];
    [img mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headview1).offset(24);
        make.left.equalTo(self.view).offset(23);
        make.height.width.mas_equalTo(16);
    }];
    
    UIView * lineV = [[UIView alloc]init];
    lineV.backgroundColor = DH_UIColorFromRGB(0xFE575D);
    [headview1 addSubview:lineV];
    [lineV mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headview1).offset(49);
        make.left.equalTo(headview1).offset(23);
        make.right.equalTo(headview1).offset(-23);
        make.height.mas_equalTo(0.5);
    }];
    
    self.textField = [[UITextField alloc]init];
    self.textField.font = [UIFont systemFontOfSize:12];
    self.textField.textColor = DH_UIColorFromRGB(0x333333);
    self.textField.placeholder = @"账号/手机号";
    [headview1 addSubview:self.textField];
    [self.textField mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headview1).offset(11);
        make.left.equalTo(headview1).offset(50);
        make.right.equalTo(headview1).offset(-70);
        make.height.mas_equalTo(42);
    }];
    
    UIButton * btn = [[UIButton alloc]init];
    [btn setTitle:@"搜索" forState:0];
    [btn setTitleColor:DH_UIColorFromRGB(0xFE575D) forState:0];
    btn.titleLabel.font = [UIFont systemFontOfSize:12.0];
    btn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    btn.contentEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 10);
    [btn addTarget:self action:@selector(searchMethod) forControlEvents:UIControlEventTouchUpInside];
    [headview1 addSubview:btn];
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headview1).offset(11);
        make.right.equalTo(headview1).offset(-10);
        make.height.mas_equalTo(42);
        make.width.mas_equalTo(43);
    }];
    
    
    UIView * headView2 = [[UIView alloc]init];
    headView2.backgroundColor = [UIColor whiteColor];
    [self.headerView addSubview:headView2];
    [headView2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headview1.mas_bottom).offset(10);
        make.left.right.equalTo(self.headerView);
        make.height.mas_equalTo(80);
    }];
    
    UIControl * ctrl1 = [[UIControl alloc]init];
    ctrl1.tag = 100;
    [ctrl1 addTarget:self action:@selector(ctrlMethod:) forControlEvents:UIControlEventTouchUpInside];
    [headView2 addSubview:ctrl1];
    [ctrl1 mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(headView2);
        make.height.mas_equalTo(40);
    }];
    
    UIControl * ctrl2 = [[UIControl alloc]init];
    ctrl2.tag = 101;
    [ctrl2 addTarget:self action:@selector(ctrlMethod:) forControlEvents:UIControlEventTouchUpInside];
    [headView2 addSubview:ctrl2];
    [ctrl2 mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(40);
        make.left.right.equalTo(headView2);
        make.height.mas_equalTo(40);
    }];
    
    UIImageView * img1 = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"saoysao"]];
    [ctrl1 addSubview:img1];
    [img1 mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(ctrl1).offset(25);
        make.centerY.equalTo(ctrl1);
        make.height.width.mas_equalTo(24);
    }];
    
    UILabel * lab1 = [[UILabel alloc]init];
    lab1.text = @"扫一扫";
    lab1.textColor = DH_UIColorFromRGB(0x333333);
    lab1.font = [UIFont systemFontOfSize:12];
    [ctrl1 addSubview:lab1];
    [lab1 mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(ctrl1).offset(65);
        make.centerY.equalTo(ctrl1);
    }];
    
    UIImageView * img2 = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"sjlxr"]];
    [ctrl2 addSubview:img2];
    [img2 mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(ctrl2).offset(25);
        make.centerY.equalTo(ctrl2);
        make.height.width.mas_equalTo(24);
    }];
    
    UILabel * lab2 = [[UILabel alloc]init];
    lab2.text = @"手机联系人";
    lab2.textColor = DH_UIColorFromRGB(0x333333);
    lab2.font = [UIFont systemFontOfSize:12];
    [ctrl2 addSubview:lab2];
    [lab2 mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(ctrl2).offset(65);
        make.centerY.equalTo(ctrl2);
    }];
    
    UIView * lineV2 = [[UIView alloc]init];
    lineV2.backgroundColor = DH_UIColorFromRGB(0xEDEDED);
    [headView2 addSubview:lineV2];
    [lineV2 mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(40);
        make.left.equalTo(headView2).offset(25);
        make.right.equalTo(headView2);
        make.height.mas_equalTo(0.5);
    }];
}
-(void)ctrlMethod:(UIControl *)ctrl{
    if (ctrl.tag == 100) {
        [self.navigationController pushViewController:[SweepViewController new] animated:YES];
    }else{
        [self.navigationController pushViewController:[AdressBookVC new] animated:YES];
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
    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:title
                                                        message:message
                                                       delegate:nil
                                              cancelButtonTitle:NSLocalizedString(@"ok", @"OK")
                                              otherButtonTitles:nil, nil];
    [alertView show];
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
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil
                                                    message:NSLocalizedString(@"saySomething", @"say somthing")
                                                   delegate:self
                                          cancelButtonTitle:NSLocalizedString(@"cancel", @"Cancel")
                                          otherButtonTitles:NSLocalizedString(@"ok", @"OK"), nil];
    
 
    
    [alert setAlertViewStyle:UIAlertViewStylePlainTextInput];
    [alert show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex{
    if ([alertView cancelButtonIndex] != buttonIndex) {
        if ([alertView cancelButtonIndex] != buttonIndex) {
            UITextField *messageTextField = [alertView textFieldAtIndex:0];
            
            
           
            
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
            }
            else{
                messageStr = [NSString stringWithFormat:NSLocalizedString(@"friend.somebodyInvite", @"%@ invite you as a friend"), username];
            }
            [self sendFriendApplyAtIndexPath:self.selectedIndexPath
                                     message:messageStr];
        }
    }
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
