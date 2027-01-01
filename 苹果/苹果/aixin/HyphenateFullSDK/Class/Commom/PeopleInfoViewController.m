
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
@interface PeopleInfoViewController () <UIAlertViewDelegate>

@property (nonatomic,copy)NSString *nickname;
@property (nonatomic,strong) ZCZPeopleHXModel *peopleModel;

@end

@implementation PeopleInfoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"详细资料";
    [self configUI];
    [self loadData];
}
-(void)loadData{
    
    NSString *plainUsername = [self.username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:plainUsername]];
    _peopleModel = peopleModel;
    
    if ([self.username isEqualToString:@"admin"]) {
        //头像
        [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"icon"]];
        self.usernameLabel.text = self.username;
        //昵称
        self.nicknameLabel.text = self.username;
        self.phone.text = [NSString stringWithFormat:@"爱信号：%@", peopleModel.phone ?: @""];
    }else{
        //头像
        if ([peopleModel.proxy isEqualToString:@"11"]) {
            //头像
            [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"icon"]];
        }else{
            //头像
            [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        }

        if (peopleModel.phone.length==11) {
            NSString *phoneStr = [peopleModel.phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
            self.usernameLabel.text = [NSString stringWithFormat:@"爱信号：%@",phoneStr];
        }
        
        //昵称
        self.nicknameLabel.text = [NSString stringWithFormat:@"爱信号：%@",peopleModel.nickname];
        self.phone.text = [NSString stringWithFormat:@"爱信号：%@", peopleModel.phone ?: @""];
    }
}
-(void)configUI{
    self.btn1.layer.cornerRadius = 10;
    self.btn1.layer.masksToBounds = YES;
    self.tousuBtn.layer.cornerRadius = 10;
    self.tousuBtn.layer.masksToBounds = YES;
    //登录名

    self.usernameLabel.text = [NSString stringWithFormat:@"爱信号:%@",self.username];
    self.usernameLabel.font = [MyTool FONT:17];
    self.nicknameLabel.font = [MyTool FONT:16];
    self.phone.font = [MyTool FONT:16];
    self.usernameLabel.textColor = DH_UIColorFromRGB(0x333333);
    self.nicknameLabel.textColor = DH_UIColorFromRGB(0x333333);
    self.phone.textColor = DH_UIColorFromRGB(0x333333);
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}


- (IBAction)btnClick:(UIButton *)sender {
    if (sender.tag == 0) {
        NSString *buddyName = self.username;
        if ([self didBuddyExist:buddyName]) {
            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"已是好友"
                                                            message:@"是否删除该好友？"
                                                           delegate:self
                                                  cancelButtonTitle:@"取消"
                                                  otherButtonTitles:@"删除好友", nil];
            alert.tag = 9002;
            [alert show];
        }
        else if([self hasSendBuddyRequest:buddyName])
        {
            NSString *message = [NSString stringWithFormat:NSLocalizedString(@"friend.repeatApply", @"you have send fridend request to '%@'!"), buddyName];
            [EMAlertView showAlertWithTitle:message
                                    message:nil
                            completionBlock:nil
                          cancelButtonTitle:NSLocalizedString(@"ok", @"OK")
                          otherButtonTitles:nil];
            
        }else{
            [self showMessageAlertView];
        }

    }else{
        if ([self.chatType isEqualToString:@"chat"]) {
            [self.navigationController popViewControllerAnimated:YES];
        }else{
        ChatViewController *chatController = nil;
        chatController = [[ChatViewController alloc] initWithConversationChatter:self.username conversationType:EMConversationTypeChat];
        chatController.titleName =  self.username;
        if (![MyTool JudgeIsEmpty:self.nickname]) {
            chatController.nickName = self.nickname;
        }else{
             chatController.nickName = self.username;
        }
        [self.navigationController pushViewController:chatController animated:YES];
      }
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
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil
                                                    message:NSLocalizedString(@"saySomething", @"say somthing")
                                                   delegate:self
                                          cancelButtonTitle:NSLocalizedString(@"cancel", @"Cancel")
                                          otherButtonTitles:NSLocalizedString(@"ok", @"OK"), nil];
    [alert setAlertViewStyle:UIAlertViewStylePlainTextInput];
    [alert show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex{
    if (alertView.tag == 9002) {
        if (buttonIndex != alertView.cancelButtonIndex) {
            NSString *plain = [self.username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
            [MyAPI AppDeleteFriendWithFriendId:plain WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                if (retmodel.retSuccess) {
                    EMError *error = [[EMClient sharedClient].contactManager deleteContact:self.username];
                    if (!error) {
                        [MBProgressHUD showSuccess:@"已删除好友"];
                        [[NSNotificationCenter defaultCenter] postNotificationName:@"userInfo" object:nil];
                        [self.navigationController popViewControllerAnimated:YES];
                    } else {
                        [MBProgressHUD showError:@"删除失败"];
                    }
                } else {
                    [MBProgressHUD showError:retmodel.retMsg];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                [MBProgressHUD showError:@"网络异常"];
            }];
        }
        return;
    }
    if ([alertView cancelButtonIndex] != buttonIndex) {
        UITextField *messageTextField = [alertView textFieldAtIndex:0];
        
        NSString *messageStr = @"";
        NSString *username = [[EMClient sharedClient] currentUsername];
        NSString *plainId = [username stringByReplacingOccurrencesOfString:@"-aixin" withString:@""];
        ZCZPeopleHXModel *selfModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:plainId]];
        if (selfModel.nickname.length > 0) {
            username = selfModel.nickname;
        }
        if (messageTextField.text.length > 0) {
            messageStr = [NSString stringWithFormat:@"%@：%@", username, messageTextField.text];
        }
        else{
            messageStr = [NSString stringWithFormat:NSLocalizedString(@"friend.somebodyInvite", @"%@ invite you as a friend"), username];
        }
        [self sendFriendApplymessage:messageStr];
    }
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
