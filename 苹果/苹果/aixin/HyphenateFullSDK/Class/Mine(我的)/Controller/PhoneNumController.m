//
//  PhoneNumController.m
//  danche
//
//  Created by luoping on 2017/1/9.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "PhoneNumController.h"
#import "UIView+Util.h"
#import "NavView.h"
#import "MoblieNumController.h"
@interface PhoneNumController ()

@end

@implementation PhoneNumController

- (void)viewDidLoad {
    [super viewDidLoad];
    
  
    [self configUI];
}
-(void)configUI{
      self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    self.navigationItem.title = @"手机号";
    self.view.backgroundColor = [UIColor colorWithRed:242/255.0 green:242/255.0 blue:242/255.0 alpha:1.0];
    self.phoneNunLab.text = [NSString stringWithFormat:@"你当前手机号为：%@",self.userModel.phone];
    self.btn1.layer.cornerRadius=10;
    self.btn1.layer.masksToBounds = YES;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(notiAction:) name:@"infoSet" object:nil];
}
-(void)notiAction:(NSNotification *)not{
    NSMutableString * str1 = [NSMutableString stringWithString:not.userInfo[@"value"]];
    self.phoneNunLab.text = [NSString stringWithFormat:@"你当前手机号为：%@",str1];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
- (IBAction)changeIphone:(UIButton *)sender {
    MoblieNumController *vc = [MoblieNumController new];
    WS(weakSelf)
    vc.moblieNumControllerBlock_reloadUsermodel = ^{
        if (weakSelf.phoneNumControllerBlock_reloadUserModel) {
            weakSelf.phoneNumControllerBlock_reloadUserModel();
        }
    };
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)backBtn:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
