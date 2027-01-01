
//
//  PeopleInfoViewController.m
//  hongbao
//
//  Created by luoping on 2017/3/23.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "PeopleInfoViewController.h"
#import "MyAPI.h"
#import "PeoPleInfo.h"
#import "ChatViewController.h"
@interface PeopleInfoViewController ()

@property (nonatomic,copy)NSString *nickname;
@property (nonatomic,strong) ZCZPeopleHXModel *peopleModel;
@property (nonatomic,assign) BOOL isFriend;

@end

@implementation PeopleInfoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"详细资料";
    [self setupScrollContainer];
    [self configUI];
    [self loadData];
}

- (void)setupScrollContainer {
    UIView *oldRoot = self.view;
    UIView *newRoot = [[UIView alloc] initWithFrame:oldRoot.bounds];
    newRoot.backgroundColor = oldRoot.backgroundColor ?: [UIColor whiteColor];
    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    scrollView.showsVerticalScrollIndicator = NO;
    scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [newRoot addSubview:scrollView];
    [NSLayoutConstraint activateConstraints:@[
        [scrollView.topAnchor constraintEqualToAnchor:newRoot.topAnchor],
        [scrollView.leadingAnchor constraintEqualToAnchor:newRoot.leadingAnchor],
        [scrollView.trailingAnchor constraintEqualToAnchor:newRoot.trailingAnchor],
        [scrollView.bottomAnchor constraintEqualToAnchor:newRoot.bottomAnchor],
    ]];
    oldRoot.translatesAutoresizingMaskIntoConstraints = NO;
    [scrollView addSubview:oldRoot];
    [NSLayoutConstraint activateConstraints:@[
        [oldRoot.topAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.topAnchor],
        [oldRoot.leadingAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.leadingAnchor],
        [oldRoot.trailingAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.trailingAnchor],
        [oldRoot.widthAnchor constraintEqualToAnchor:scrollView.frameLayoutGuide.widthAnchor],
    ]];
    UIView *lastButton = self.tousuBtn ?: self.btn1;
    if (lastButton) {
        [oldRoot.bottomAnchor constraintEqualToAnchor:lastButton.bottomAnchor constant:30].active = YES;
    } else {
        [oldRoot.bottomAnchor constraintEqualToAnchor:scrollView.contentLayoutGuide.bottomAnchor].active = YES;
    }
    self.view = newRoot;
}
- (void)updateProfileUI {
    ZCZPeopleHXModel *peopleModel = self.peopleModel;
    NSString *plainUsername = [self.username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
    //头像
    if ([self.username isEqualToString:@"admin"] || [peopleModel.proxy isEqualToString:@"11"]) {
        [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"icon"]];
    }else{
        [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    }

    NSString *phone = peopleModel.phone ?: @"";
    NSString *displayPhone = phone.length > 0 ? phone : plainUsername;
    NSString *nickname = peopleModel.nickname.length > 0 ? peopleModel.nickname : plainUsername;
    self.nickname = nickname;
    self.usernameLabel.text = [NSString stringWithFormat:@"用户名称：%@", nickname];
    self.nicknameLabel.text = [NSString stringWithFormat:@"爱信号：%@", displayPhone];

    NSString *sexText = @"未知";
    if (peopleModel.sex != nil) {
        NSInteger sexValue = [peopleModel.sex integerValue];
        if (sexValue == 0) {
            sexText = @"男";
        } else if (sexValue == 1) {
            sexText = @"女";
        } else if (sexValue == 2) {
            sexText = @"未知";
        }
    }
    self.phone.text = [NSString stringWithFormat:@"性别：%@", sexText];

    NSString *area = peopleModel.area.length > 0 ? peopleModel.area : @"未设置";
    self.areaLabel.text = [NSString stringWithFormat:@"地区：%@", area];
    NSString *signature = peopleModel.signature.length > 0 ? peopleModel.signature : @"未设置";
    self.signatureLabel.text = [NSString stringWithFormat:@"个性签名：%@", signature];
}

-(void)loadData{

    NSString *plainUsername = [self.username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:plainUsername]];
    _peopleModel = peopleModel;

    [self updateProfileUI];

    __weak typeof(self) weakSelf = self;
    [MyAPI AppSeeOtherCustomerWithLoginName:self.username WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess && [ret.retData isKindOfClass:[NSDictionary class]]) {
            NSDictionary *dict = ret.retData;
            ZCZPeopleHXModel *fresh = [ZCZPeopleHXModel mj_objectWithKeyValues:dict];
            fresh.userid = [NSString stringWithFormat:@"%@", dict[@"id"] ?: @""];
            fresh.nickname = dict[@"nickName"] ?: fresh.nickname;
            fresh.avatarUrl = dict[@"headImg"] ?: fresh.avatarUrl;
            fresh.userType = [NSString stringWithFormat:@"%@", dict[@"userType"] ?: @""];
            if ([fresh.userType integerValue] == 3) {
                fresh.proxy = @"11";
            }
            if (fresh.userid.length == 0) {
                fresh.userid = weakSelf.peopleModel.userid;
            }
            if (fresh.nickname.length == 0) {
                fresh.nickname = weakSelf.peopleModel.nickname;
            }
            if (fresh.phone.length == 0) {
                fresh.phone = weakSelf.peopleModel.phone;
            }
            if (fresh.area.length == 0) {
                fresh.area = weakSelf.peopleModel.area;
            }
            if (fresh.signature.length == 0) {
                fresh.signature = weakSelf.peopleModel.signature;
            }
            weakSelf.peopleModel = fresh;
            [MyTool savePeopleMsg:fresh AndHomeId:fresh.userid];
            [weakSelf updateProfileUI];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
    }];

    self.isFriend = [self didBuddyExist:self.username];
    [self applyFriendState];
    [self checkBackendFriend];
}

- (void)applyFriendState {
    self.remarkView.hidden = !self.isFriend;
    self.remarkHeightConstraint.constant = self.isFriend ? 40 : 0;
    [self.btn1 setTitle:(self.isFriend ? @"发消息" : @"添加好友") forState:UIControlStateNormal];
}

- (void)checkBackendFriend {
    NSString *targetId = self.peopleModel.userid;
    if (targetId.length == 0) {
        targetId = [self.username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
    }
    if (targetId.length == 0) {
        return;
    }
    WS(weakSelf)
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/userfriendship/list",mainUrl_Base] Param:nil Result:^(id _Nullable responseObject, NSError * _Nonnull error) {
        NSDictionary *dict = error;
        if ([dict[@"code"] integerValue] == 200) {
            NSArray *array = dict[@"data"];
            if ([array isKindOfClass:[NSArray class]]) {
                for (NSDictionary *item in array) {
                    NSString *uid = [NSString stringWithFormat:@"%@", item[@"id"] ?: @""];
                    if (uid.length > 0 && [uid isEqualToString:targetId]) {
                        weakSelf.isFriend = YES;
                        [weakSelf applyFriendState];
                        break;
                    }
                }
            }
        }
    }];
}
-(void)configUI{
    self.btn1.layer.cornerRadius = 10;
    self.btn1.layer.masksToBounds = YES;
    self.tousuBtn.layer.cornerRadius = 10;
    self.tousuBtn.layer.masksToBounds = YES;
    //登录名

    self.usernameLabel.text = @"用户名称：";
    self.nicknameLabel.text = @"爱信号：";
    self.phone.text = @"性别：";
    self.areaLabel.text = @"地区：未设置";
    self.signatureLabel.text = @"个性签名：未设置";
    self.usernameLabel.font = [MyTool FONT:17];
    self.nicknameLabel.font = [MyTool FONT:16];
    self.phone.font = [MyTool FONT:16];
    self.usernameLabel.textColor = DH_UIColorFromRGB(0x333333);
    self.nicknameLabel.textColor = DH_UIColorFromRGB(0x333333);
    self.phone.textColor = DH_UIColorFromRGB(0x333333);
    self.areaLabel.numberOfLines = 0;
    self.areaLabel.lineBreakMode = NSLineBreakByWordWrapping;
    self.signatureLabel.numberOfLines = 0;
    self.signatureLabel.lineBreakMode = NSLineBreakByWordWrapping;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}


- (BOOL)canAddFriend
{
    if (![self.chatType isEqualToString:@"room"]) {
        return YES;
    }
    if (self.allowAddFriend) {
        return YES;
    }
    NSString *targetId = self.peopleModel.userid;
    if (targetId.length == 0) {
        targetId = [self.username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
    }
    if (targetId.length == 0) {
        return YES;
    }
    if ([targetId isEqualToString:self.roomBossId]) {
        return YES;
    }
    if ([targetId isEqualToString:self.roomFinanceId]) {
        return YES;
    }
    if ([self.peopleModel.userType integerValue] == 3) {
        return YES;
    }
    if ([self.peopleModel.proxy isEqualToString:@"11"]) {
        return YES;
    }
    return NO;
}

- (void)openChat {
    if ([self.chatType isEqualToString:@"chat"]) {
        [self.navigationController popViewControllerAnimated:YES];
        return;
    }
    ChatViewController *chatController = [[ChatViewController alloc] initWithConversationChatter:self.username conversationType:EMConversationTypeChat];
    chatController.titleName = self.username;
    if (![MyTool JudgeIsEmpty:self.nickname]) {
        chatController.nickName = self.nickname;
    } else {
        chatController.nickName = self.username;
    }
    [self.navigationController pushViewController:chatController animated:YES];
}

- (IBAction)btnClick:(UIButton *)sender {
    if (sender.tag == 0) {
        NSString *buddyName = self.username;
        if (self.isFriend) {
            [self openChat];
            return;
        }
        if([self hasSendBuddyRequest:buddyName])
        {
            NSString *message = [NSString stringWithFormat:NSLocalizedString(@"friend.repeatApply", @"you have send fridend request to '%@'!"), buddyName];
            [EMAlertView showAlertWithTitle:message
                                    message:nil
                            completionBlock:nil
                          cancelButtonTitle:NSLocalizedString(@"ok", @"OK")
                          otherButtonTitles:nil];
            
        }else if (![self canAddFriend]) {
            [self showHint:@"该群已禁止添加群友，只能添加群主、财务、客服"];
        }else{
            [self showMessageAlertView];
        }

    }else{
        [self openChat];
    }
}
- (BOOL)hasSendBuddyRequest:(NSString *)buddyName
{
    NSArray *userlist = [[EMClient sharedClient].contactManager getContacts];
    for (NSString *username in userlist) {
        if ([username isEqualToString:buddyName]) {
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
        NSString *plainId = [username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
        ZCZPeopleHXModel *selfModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:plainId]];
        if (selfModel.nickname.length > 0) {
            username = selfModel.nickname;
        }
        if (messageTextField.text.length > 0) {
            messageStr = [NSString stringWithFormat:@"%@：%@", username, messageTextField.text];
        } else {
            messageStr = [NSString stringWithFormat:NSLocalizedString(@"friend.somebodyInvite", @"%@ invite you as a friend"), username];
        }
        [self sendFriendApplymessage:messageStr];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)sendFriendApplymessage:(NSString *)message
{
    NSString *buddyName = self.username;
    if (buddyName && buddyName.length > 0) {
        [self showHudInView:self.view hint:NSLocalizedString(@"friend.sendApply", @"sending application...")];
        EMError *error = [[EMClient sharedClient].contactManager addContact:buddyName message:message];
        NSLog(@"---------------%@",error);
        [self hideHud];
        if (error) {
            [self showHint:NSLocalizedString(@"friend.sendApplyFail", @"send application fails, please operate again")];
        }
        else{
            [self showHint:NSLocalizedString(@"friend.sendApplySuccess", @"send successfully")];
            [self.navigationController popViewControllerAnimated:YES];
        }
    }
}

- (IBAction)tousuClick:(UIButton *)sender {
    ComplaintsViewController *vc = [[ComplaintsViewController alloc]init];
    vc.username  =self.username;
    [self.navigationController pushViewController:vc animated:YES];
}

@end
