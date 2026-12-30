//
//  ZCZCreateHomeMainController.m
//  hongbao
//
//  Created by admin on 2017/12/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZCreateHomeMainController.h"
#import "ZCZCreateJLHomeController.h"
#import "ZCZCreateCLHomeController.h"

@interface ZCZCreateHomeMainController ()

@end

@implementation ZCZCreateHomeMainController

- (IBAction)startJLAction:(UIButton *)sender {
    ZCZCreateJLHomeController *vc = [ZCZCreateJLHomeController new];
    vc.type = homeType_DZ;
    [self.navigationController pushViewController:vc animated:YES];
}


- (IBAction)startCLAction:(UIButton *)sender {
    ZCZCreateCLHomeController *vc = [ZCZCreateCLHomeController new];
    vc.type = homeType_CL;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"创建房间类型";
    
    self.JLBtn.layer.masksToBounds = YES;
    self.JLBtn.layer.cornerRadius = 8;
    
    self.CLBtn.layer.masksToBounds = YES;
    self.CLBtn.layer.cornerRadius = 8;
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
