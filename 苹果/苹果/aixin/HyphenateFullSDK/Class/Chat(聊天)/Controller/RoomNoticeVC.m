//
//  RoomNoticeVC.m
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RoomNoticeVC.h"
#import "MyAPI.h"
@interface RoomNoticeVC ()<UITextViewDelegate>
@property (copy,nonatomic)NSString *contentValue;
@property (nonatomic,strong)UILabel *label1;

@property (nonatomic,strong) ZCZPeopleHXModel *peopleModel;
@end

@implementation RoomNoticeVC
-(UILabel *)label1{
    if (nil == _label1) {
        _label1 = [[UILabel alloc]initWithFrame:CGRectMake(30, 164, self.view.width, 30)];
        _label1.textColor = [UIColor grayColor];
        
    }
    return  _label1;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = @"房间公告";

    _peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:_homeListModel.userId]];
    
    [self.icon1 sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    self.name.text = self.peopleModel.nickname;
    self.time.text = self.homeListModel.createTime;

    NSString *ownerId = self.homeListModel.roomBossId;
    if (ownerId.length == 0 && self.homeListModel.roomBossDTOList.count > 0) {
        NSDictionary *boss = self.homeListModel.roomBossDTOList.firstObject;
        ownerId = [NSString stringWithFormat:@"%@", boss[@"id"] ?: @""];
    }
    BOOL canEdit = [_peopleModel.userid isEqualToString:self.userModel.userid] || [ownerId isEqualToString:self.userModel.userid] || [self.userModel.proxy isEqualToString:@"11"];
    self.editTipLabel.hidden = canEdit;

    if (canEdit) {
        UIButton *addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 50, 20)];
        [addButton setTitle:@"确认修改"  forState:UIControlStateNormal];
        [addButton addTarget:self action:@selector(updateNotice) forControlEvents:UIControlEventTouchUpInside];
        UIBarButtonItem *addFriendItem = [[UIBarButtonItem alloc] initWithCustomView:addButton];
            self.navigationItem.rightBarButtonItems = @[addFriendItem];
    }
    
    [self.view addSubview:self.label1];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(endEditing1)];
    [self.view addGestureRecognizer:tap];
    if (![MyTool JudgeIsEmpty:_homeListModel.notice]) {
        self.notice.text = _homeListModel.notice;
        self.label1.text = @"";
    }else{
         self.label1.text = @"请输入公告";
    }
    self.label.layer.cornerRadius  = 5;
    self.label.layer.masksToBounds = YES;
    _notice.delegate = self;

    if(canEdit){
        [self.notice setEditable:YES];
    }else{
        [self.notice setEditable:NO];
        if ([MyTool isNULL:_homeListModel.notice]) {
            _label1.text = @"暂无公告";
        }
    }
}


#pragma mark - 修改群公告
-(void)updateNotice{
    if ([MyTool isNULL:_notice.text]) {
        [MBProgressHUD showMessage:@"请输入公告"];
        return;
    }
    WS(weakself)
    [MyAPI AppChangeRoomWithNotice:_notice.text withHuanxinGroupId:_homeListModel.huanxinGroupId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {

        [self hideHud];
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [weakself showHint:@"修改公告成功"];
            weakself.homeListModel.notice = weakself.notice.text;

            [MyTool saveHomeMsg:weakself.homeListModel AndHomeId:weakself.homeListModel.huanxinGroupId];
            
            [weakself.navigationController popViewControllerAnimated:YES];
        }else{
            [weakself hideHud];
            [MBProgressHUD showError:retmodel.retMsg];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [weakself hideHud];
        [MBProgressHUD showError:@"连接超时"];
    }];
}

-(void)endEditing1{
    [self.view endEditing:YES];
}
//保存按钮点击事件
-(void)addFriendAction{
    __weak typeof(self) weakself = self;
     NSString *username = [MyTool GetInfoWith:@"username"];
    if(![self.roomName isEqualToString:username]){
       [self.navigationController popViewControllerAnimated:YES];
    }else{
        if ([self.roomType isEqualToString:homeName_CL]) {
            [self showHudInView:self.view hint:@"正在修改"];
            [MyAPI AppChageRoomThunderNoticeInfoWithRoomId:self.chatroomId WithName:self.titleName WithNotice:self.notice.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                [weakself hideHud];
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                if (retmodel.retSuccess) {
                    [weakself.navigationController popViewControllerAnimated:YES];
                    [[NSNotificationCenter defaultCenter]postNotificationName:@"notice" object:nil userInfo:@{@"value":self.notice.text}];
                }else{
                    [MBProgressHUD showError:retmodel.retMsg];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                [weakself hideHud];
                [MBProgressHUD showError:@"修改失败，请稍后重试"];
            }];

        }else{
            [self showHudInView:self.view hint:@"正在修改"];
            [MyAPI AppChageRoomNoticeInfoWithRoomId:self.chatroomId WithName:self.titleName WithNotice:self.notice.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                [weakself hideHud];
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                if (retmodel.retSuccess) {
                    [weakself.navigationController popViewControllerAnimated:YES];
                    [[NSNotificationCenter defaultCenter]postNotificationName:@"notice" object:nil userInfo:@{@"value":self.notice.text}];
                }else{
                    [MBProgressHUD showError:retmodel.retMsg];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                [weakself hideHud];
                [MBProgressHUD showError:@"修改失败，请稍后重试"];
            }];

        }
        
    }

}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark UITextView代理方法
- (BOOL)textViewShouldBeginEditing:(UITextView *)textView{
    [self.label1 removeFromSuperview];
    self.label1 = nil;
    return YES;
}


@end
