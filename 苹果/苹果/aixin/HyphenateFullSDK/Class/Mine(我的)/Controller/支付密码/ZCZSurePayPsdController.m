//
//  ZCZSurePayPsdController.m
//  hongbao
//
//  Created by admin on 2017/11/16.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZSurePayPsdController.h"
#import "ZCZChangePayPSDController.h"

@interface ZCZSurePayPsdController ()

@end

@implementation ZCZSurePayPsdController

- (IBAction)nextAction:(UIButton *)sender {
    if ([MyTool isNULL:_surePayPsdTF.text]) {
        [self showHint:@"请输入支付密码"];
        return;
    }else{
        
        if (_surePayPsdTF.text.length != 6) {
             [self showHint:@"请输入正确格式的支付密码"];
        }
        
        ZCZChangePayPSDController *vc = [[ZCZChangePayPSDController alloc]init];
        vc.isAddPsd = 1;
        vc.oldPayPsdStr = _surePayPsdTF.text;
        [self.navigationController pushViewController:vc animated:YES];
    }
}


- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"修改密码";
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
