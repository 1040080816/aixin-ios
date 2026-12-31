//
//  SetRoomNameVC.m
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "SetRoomNameVC.h"
#import "MyAPI.h"
@interface SetRoomNameVC ()<UITextFieldDelegate>

@end

@implementation SetRoomNameVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = @"修改房间名称";
    UIButton *addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 50, 18)];
    [addButton setTitle:@"保存"  forState:UIControlStateNormal];
    [addButton addTarget:self action:@selector(addFriendAction) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *addFriendItem = [[UIBarButtonItem alloc] initWithCustomView:addButton];
    self.navigationItem.rightBarButtonItems = @[addFriendItem];
    self.tf1.delegate = self;
    self.tf1.text = self.titleName;
    [self.tf1 becomeFirstResponder];
}
//保存按钮点击事件
-(void)addFriendAction{
    __weak typeof(self) weakself = self;
    if ([self.roomType isEqualToString:homeName_CL]) {
        [self showHudInView:self.view hint:@"正在修改"];
        
        [MyAPI AppChageRoomThunderNameInfoWithRoomId:self.chatroomId WithName:self.tf1.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [self hideHud];
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"1" : @"0";
            NSString *message = retmodel.retMsg;
            if ([result boolValue] == YES){
                [weakself.navigationController popViewControllerAnimated:YES];
                [[NSNotificationCenter defaultCenter]postNotificationName:@"setroomname" object:nil userInfo:@{@"value":weakself.tf1.text}];
            }else{
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakself hideHud];
            [MBProgressHUD showError:@"修改失败，请稍后重试"];
        }];

    }else{
        [self showHudInView:self.view hint:@"正在修改"];
        [MyAPI AppChageRoomNameInfoWithRoomId:self.chatroomId WithName:self.tf1.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [weakself hideHud];
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"1" : @"0";
            NSString *message = retmodel.retMsg;
            if ([result boolValue] == YES){
                [weakself.navigationController popViewControllerAnimated:YES];
                [[NSNotificationCenter defaultCenter]postNotificationName:@"setroomname" object:nil userInfo:@{@"value":weakself.tf1.text}];
            }else{
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakself hideHud];
            [MBProgressHUD showError:@"修改失败，请稍后重试"];
        }];

    }
  }
-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [self.view endEditing:YES];
    return YES;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


@end
