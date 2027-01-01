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
#import "CreateRoomAll.h"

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

    UIButton *welfareBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    welfareBtn.frame = CGRectMake(22, 283, self.view.bounds.size.width - 44, 66);
    welfareBtn.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    welfareBtn.backgroundColor = [UIColor colorWithRed:1 green:0.4706 blue:0 alpha:1];
    welfareBtn.titleLabel.font = [UIFont systemFontOfSize:26];
    [welfareBtn setTitle:@"福利房" forState:UIControlStateNormal];
    [welfareBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    welfareBtn.layer.masksToBounds = YES;
    welfareBtn.layer.cornerRadius = 8;
    [welfareBtn addTarget:self action:@selector(startWelfareAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:welfareBtn];
}

- (void)startWelfareAction:(UIButton *)sender {
    CreateRoomAll *vc = [CreateRoomAll new];
    vc.customTitle = @"福利房";
    [self.navigationController pushViewController:vc animated:YES];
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
