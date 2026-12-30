//
//  NcknameViewController.m
//  danche
//
//  Created by luoping on 2017/1/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "NcknameViewController.h"
#import "UIView+Util.h"
#import "NavView.h"
#import "MyTool.h"
#import "MBProgressHUD+Add.h"
#import <Masonry/Masonry.h>
#import "MyAPI.h"
@interface NcknameViewController ()

@end

@implementation NcknameViewController
-(UITextField *)nckNameTF{
    if (nil == _nckNameTF){
        _nckNameTF = [[UITextField alloc]initWithFrame:CGRectMake(10, 0, self.view.width, 55)];
        _nckNameTF.backgroundColor = [UIColor colorWithRed:248/255.0 green:248/255.0 blue:248/255.0 alpha:1.0];
    }
    return _nckNameTF;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    
    
    [self config];
}
-(void)config{
    self.navigationItem.title = @"修改昵称";
    self.view.backgroundColor  = [UIColor whiteColor];
    UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(10, 0, self.view.width-10, 45)];
    label1.text =@"给自己取个好听的名字吧!";
    label1.font = [UIFont systemFontOfSize:14.0];
    label1.textColor = [UIColor colorWithRed:179/255.0 green:179/255.0 blue:179/255.0 alpha:1.0];
    [self.view addSubview:label1];
    self.nckNameTF.placeholder = @"请输入昵称";
    self.nckNameTF.font = [UIFont systemFontOfSize:15];
    [self.nckNameTF becomeFirstResponder];
    self.nckNameTF.text =  dAppManager.currentUser.nickName;
    UIView *view1 = [[UIView alloc]initWithFrame:CGRectMake(0, 45, self.view.width, 55)];
    view1.backgroundColor = [UIColor colorWithRed:248/255.0 green:248/255.0 blue:248/255.0 alpha:1.0];
    [self.view addSubview:view1];
    [view1 addSubview: self.nckNameTF];
    UIButton *btn1 = [[UIButton alloc]init];
    [btn1 addTarget:self action:@selector(clearTF) forControlEvents:UIControlEventTouchUpInside];
    [btn1 setImage:[UIImage imageNamed:@"icon-28"] forState:UIControlStateNormal];
    [self.view addSubview:btn1];
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(45+20);
        make.right.equalTo(self.view).offset(-15);
        make.width.height.mas_equalTo(15);
    }];
    UIBarButtonItem *addFriendItem = [[UIBarButtonItem alloc] init];
    addFriendItem.title = @"保存";
    addFriendItem.target = self;
    addFriendItem.action = @selector(completeClick);
    self.navigationItem.rightBarButtonItem = addFriendItem;
}
//清除按钮
-(void)clearTF{
    self.nckNameTF.text = nil;
}
-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
}
-(void)completeClick{
     [self showHudInView:self.view hint:@"正在修改..."];
    __weak typeof(self) weakself = self;
    [MyAPI AppChangeNickName:self.nckNameTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakself hideHud];
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [SVProgressHUD showSuccessWithStatus:@"修改成功"];
            dAppManager.currentUser.nickName = weakself.nckNameTF.text;
            [dAppManager saveToUSERDEFAULT];
            [weakself.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
//        NSDictionary *dic = (NSDictionary *)json;
//        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
//        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
//        NSLog(@"---------%@",dic);
//        if ([result isEqualToString:@"0"]){
//            ZCZUserModel *userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
//            userModel.nickName = weakself.nckNameTF.text;
//            [MyTool saveUserModel:userModel];
//
//            ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
//            peopleModel.avatarUrl = userModel.avatarUrl;
//            peopleModel.userid = userModel.userid;
//            peopleModel.nickname = userModel.nickName;
//            peopleModel.phone = [MyTool isNULL:userModel.phone]?@"客服":userModel.phone;
//            peopleModel.proxy = userModel.proxy;
//            [MyTool savePeopleMsg:peopleModel AndHomeId:peopleModel.userid];
//
//            [[NSNotificationCenter defaultCenter] postNotificationName:mainNoti_RaloadUserModel_Main object:nil userInfo:nil];
//
//            [weakself showHint:message];
//            [weakself.navigationController popViewControllerAnimated:YES];
//        }else{
//            [weakself hideHud];
//            [MBProgressHUD showError:message];
//        }
    } WithFailure:^(NSError * _Nonnull error) {
        [weakself hideHud];
        [SVProgressHUD showErrorWithStatus:@"修改失败，请稍后重试"];
    }];
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
