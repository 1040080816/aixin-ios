//
//  DHRealNameVC.m
//  hongbao
//
//  Created by Apple on 2019/1/25.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "DHRealNameVC.h"

@interface DHRealNameVC ()

@end

@implementation DHRealNameVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    self.title = @"真实姓名";
    
    self.realNameTF.text=self.userModel.realname;
}

- (IBAction)submitMethod:(id)sender {
    if (self.realNameTF.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入真实姓名"];
        return;
    }
    __weak typeof(self) weakSelf = self;
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/updateRealName",mainUrl_Base] Param:@{@"realName":self.realNameTF.text} Result:^(id obj, id  _Nullable responseObject) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            [SVProgressHUD showSuccessWithStatus:@"设置成功"];
            dAppManager.currentUser.realname = weakSelf.realNameTF.text;
            [dAppManager saveToUSERDEFAULT];
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"设置失败"];
    }];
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
