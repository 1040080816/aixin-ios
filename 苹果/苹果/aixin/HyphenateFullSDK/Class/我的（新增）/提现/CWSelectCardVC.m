//
//  CWSelectCardVC.m
//  hongbao
//
//  Created by Apple on 2019/1/28.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "CWSelectCardVC.h"

@interface CWSelectCardVC ()

@end

@implementation CWSelectCardVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    self.title = @"选择提现方式";
    
    self.view.backgroundColor = DH_UIColorFromRGB(0xf5f5f5);
    
    NSInteger orgy = 5;
    
    if (dAppManager.currentUser.alipay && dAppManager.currentUser.alipay.length > 0){
        UIControl * ctrl = [[UIControl alloc]initWithFrame:CGRectMake(0, orgy, kScreen_Width, 60)];
        ctrl.tag = 101;
        ctrl.backgroundColor = [UIColor whiteColor];
        [ctrl addTarget:self action:@selector(ctrlMethod:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:ctrl];
        
        UILabel * lab = [[UILabel alloc]initWithFrame:CGRectMake(15, 0, kScreen_Width-30, 60)];
        lab.text = [NSString stringWithFormat:@"支付宝(%@)",dAppManager.currentUser.alipay];;
        lab.font = [UIFont systemFontOfSize:15.0];
        lab.textColor = DH_UIColorFromRGB(0x333333);
        lab.numberOfLines = 2;
        [ctrl addSubview:lab];
        
        orgy+=65;
    }
    
    if (dAppManager.currentUser.bankName && dAppManager.currentUser.bankName.length > 0) {
        UIControl * ctrl = [[UIControl alloc]initWithFrame:CGRectMake(0, orgy, kScreen_Width, 60)];
        ctrl.tag = 102;
        ctrl.backgroundColor = [UIColor whiteColor];
        [ctrl addTarget:self action:@selector(ctrlMethod:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:ctrl];
        
        UILabel * lab = [[UILabel alloc]initWithFrame:CGRectMake(15, 0, kScreen_Width-30, 60)];
        lab.text = [NSString stringWithFormat:@"%@(%@)",dAppManager.currentUser.bankName,dAppManager.currentUser.bankNumber];
        lab.font = [UIFont systemFontOfSize:15.0];
        lab.textColor = DH_UIColorFromRGB(0x333333);
        lab.numberOfLines = 2;
        [ctrl addSubview:lab];
    }
    
}

-(void)ctrlMethod:(UIControl *)ctrl{
    if (self.block) {
        self.block(ctrl.tag-100);
    }
    [self.navigationController popViewControllerAnimated:YES];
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
