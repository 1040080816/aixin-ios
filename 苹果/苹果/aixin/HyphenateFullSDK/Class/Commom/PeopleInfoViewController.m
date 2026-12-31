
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

@end

@implementation PeopleInfoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"详细资料";
    [self configUI];
    [self loadData];
}
-(void)loadData{
    
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:self.username]];
    _peopleModel = peopleModel;
    
    if ([self.username isEqualToString:@"admin"]) {
        //头像
        [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"icon"]];
        self.usernameLabel.text = self.username;
        //昵称
        self.nicknameLabel.text = self.username;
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
            self.usernameLabel.text = [NSString stringWithFormat:@"用户名：%@",phoneStr];
        }
        
        //昵称
        self.nicknameLabel.text = [NSString stringWithFormat:@"昵    称：%@",peopleModel.nickname];
    }
}
-(void)configUI{
    self.btn1.layer.cornerRadius = 10;
    self.btn1.layer.masksToBounds = YES;
    self.tousuBtn.layer.cornerRadius = 10;
    self.tousuBtn.layer.masksToBounds = YES;
    //登录名

    self.usernameLabel.text = [NSString stringWithFormat:@"用户名:%@",self.username];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}


- (IBAction)btnClick:(UIButton *)sender {
    if (sender.tag == 0) {
        NSString *buddyName = self.username;
        if ([self didBuddyExist:buddyName]) {
            NSString *message = [NSString stringWithFormat:NSLocalizedString(@"friend.repeat", @"'%@'has been your friend!"), buddyName];
            
            [EMAlertView showAlertWithTitle:message
                                    message:nil
                            completionBlock:nil
                          cancelButtonTitle:NSLocalizedString(@"ok", @"OK")
                          otherButtonTitles:nil];
            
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
