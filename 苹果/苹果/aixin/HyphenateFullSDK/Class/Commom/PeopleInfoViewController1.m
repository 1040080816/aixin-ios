//
//  PeopleInfoViewController1.m
//  hongbao
//
//  Created by luoping on 2017/3/31.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "PeopleInfoViewController1.h"
#import "MyAPI.h"
#import "PeoPleInfo.h"
#import "ChatViewController.h"
@interface PeopleInfoViewController1 ()

@property (nonatomic,copy)NSString *nickname;
@property (nonatomic,strong) ZCZPeopleHXModel *peopleModel;

@end

@implementation PeopleInfoViewController1

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"详细资料";
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    if ([self.username isEqualToString:self.userModel.userid]) {
        [self.btn1 setHidden:YES];
    }
    self.btn1.layer.cornerRadius = 10;
    self.btn1.layer.masksToBounds = YES;
    self.tousuBtn.layer.cornerRadius = 10;
    self.tousuBtn.layer.masksToBounds = YES;
//    [self configUI];
    [self loadData];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)loadData{
    
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:self.username]];
    
    _peopleModel = peopleModel;
    
    if ([peopleModel.proxy isEqualToString:@"11"]) {
        //头像
        [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"icon"]];
    }else{
        //头像
        [self.iconImage sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    }

    NSString *phoneStr = [peopleModel.phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
    self.usernameLabel.text = [NSString stringWithFormat:@"用户名：%@",phoneStr];
    //昵称
    self.nicknameLabel.text = [NSString stringWithFormat:@"昵    称：%@",peopleModel.nickname];
    
}

-(void)configUI{
    
    //登录名
//     self.usernameLabel.text = [NSString stringWithFormat:@"用户名:%@",self.username];
//    if (self.isSelf) {
//        [self.btn1 removeFromSuperview];
//        [self.tousuBtn removeFromSuperview];
//    }
    
}
- (IBAction)btnClick:(UIButton *)sender {
    if ([self.chatType isEqualToString:@"chat"]) {
        [self.navigationController popViewControllerAnimated:YES];
    }else{
    ChatViewController *chatController = nil;
    chatController = [[ChatViewController alloc] initWithConversationChatter:_peopleModel.userid conversationType:EMConversationTypeChat];
    chatController.title = _peopleModel.nickname;
    chatController.titleName = _peopleModel.userid;
    chatController.nickName = _peopleModel.nickname;
    chatController.peopleModel = _peopleModel;
    [self.navigationController pushViewController:chatController animated:YES];
    }
}


- (IBAction)tousuClick:(UIButton *)sender {
    ComplaintsViewController *vc = [[ComplaintsViewController alloc]init];
    vc.username  =self.username;
    [self.navigationController pushViewController:vc animated:YES];
}
@end
