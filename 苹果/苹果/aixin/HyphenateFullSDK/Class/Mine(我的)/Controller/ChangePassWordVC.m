//
//  ChangePassWordVC.m
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ChangePassWordVC.h"
#import "MyAPI.h"
#import "MBProgressHUD+Add.h"
#import "AppDelegate.h"
#import "ZCZLoginViewController.h"
@interface ChangePassWordVC ()

@end

@implementation ChangePassWordVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = @"修改密码";
    self.btn1.layer.cornerRadius=8;
    self.btn1.layer.masksToBounds = YES;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
   
}

- (IBAction)sureChange:(UIButton *)sender {
    if([MyTool JudgeIsEmpty:self.oldPdTF.text]){
        [MBProgressHUD showError:@"请输入原密码"];
             return;
    }
    if (self.npdTF.text.length < 6 || self.npdTF.text.length > 16){
        [MBProgressHUD showError:@"请输入6-16位新密码"];
             return;
    }
    if (![self.npdTF.text isEqualToString:self.anpdTf.text]){
          [MBProgressHUD showError:@"两次新密码输入不一致"];
             return;
    }
    __weak typeof (self) weakself  =self;
    [SVProgressHUD showWithStatus:nil];
    [MyAPI AppChangeNewPassWord:self.npdTF.text WithOldPassWord:self.oldPdTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [SVProgressHUD showSuccessWithStatus:@"修改成功"];
            [weakself.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"密码设置超时，请稍后重试"];
    }];
}
-(void)backLogin{
    AppDelegate *appDele = [UIApplication sharedApplication].delegate;
    appDele.window.rootViewController = [[UINavigationController alloc]initWithRootViewController:[ZCZLoginViewController new]];
    EMError *error = [[EMClient sharedClient] logout:YES];
    if (!error) {
        NSLog(@"退出成功");
    }
    [MyTool SetInfoWith:@"username" AndValue:nil];
    [MyTool SetInfoWith:@"phone" AndValue:nil];
    [MyTool SetInfoWith:@"password" AndValue:nil];
    [MyTool SetInfoWith:@"userid" AndValue:nil];
}
- (IBAction)backClick:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
