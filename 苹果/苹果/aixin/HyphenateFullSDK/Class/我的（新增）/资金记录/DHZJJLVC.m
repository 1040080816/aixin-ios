//
//  DHZJJLVC.m
//  hongbao
//
//  Created by Apple on 2019/1/26.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "DHZJJLVC.h"
#import "UINavigationController+FDFullscreenPopGesture.h"

#import "CWCZJLViewController.h"
#import "CWZZJLViewController.h"
#import "CWTXJLViewController.h"
#import "ZCZRedRecordController.h"

@interface DHZJJLVC ()

@property (nonatomic,assign) NSInteger selectIdx;

@end

@implementation DHZJJLVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    self.title = @"资金记录";
    self.fd_interactivePopDisabled = YES;
    self.btn1.selected = YES;
    CGRect rect = self.btnLIne.frame;
    rect.size.width = kScreen_Width/4.0;
    self.btnLIne.center = CGPointMake(kScreen_Width/8.0, 39);
    
    self.moneyLB.text = [NSString stringWithFormat:@"¥%0.2f",[dAppManager.currentUser.money floatValue]];
    
    CWCZJLViewController *czVC = [[CWCZJLViewController alloc]init];
    [self addChildViewController:czVC];
    [self.scrollView addSubview:czVC.view];
    [czVC.view mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.left.width.height.equalTo(self.scrollView);
    }];
    
    CWZZJLViewController *zzVC = [[CWZZJLViewController alloc]init];
    [self addChildViewController:zzVC];
    [self.scrollView addSubview:zzVC.view];
    [zzVC.view mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.width.height.equalTo(self.scrollView);
        make.left.equalTo(self.scrollView).offset(kScreen_Width);
    }];
    
    CWTXJLViewController *txVC = [[CWTXJLViewController alloc]init];
    [self addChildViewController:txVC];
    [self.scrollView addSubview:txVC.view];
    [txVC.view mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.width.height.equalTo(self.scrollView);
        make.left.equalTo(self.scrollView).offset(kScreen_Width*2);
    }];
    
    ZCZRedRecordController *redVC = [[ZCZRedRecordController alloc]init];
    [self addChildViewController:redVC];
    [self.scrollView addSubview:redVC.view];
    [redVC.view mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.width.height.equalTo(self.scrollView);
        make.left.equalTo(self.scrollView).offset(kScreen_Width*3);
    }];
    
    self.scrollView.delegate = self;
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    self.scrollView.contentSize = CGSizeMake(kScreen_Width*4, kScreen_Height-SCREEN_NavigationBarHeight-140-SCREEN_TabBarFootHeight);
}

- (IBAction)btnMethod:(UIButton *)sender {
    if (sender.tag-100 != self.selectIdx) {
        UIButton * oldBtn = [self.titleView viewWithTag:100+self.selectIdx];
        [oldBtn setTitleColor:DH_UIColorFromRGB(0x333333) forState:0];
    
        [sender setTitleColor:DH_UIColorFromRGB(0xFE575D) forState:0];
        
        self.selectIdx = sender.tag-100;
        self.btnLIne.center = CGPointMake(sender.center.x, 39);
        self.scrollView.contentOffset = CGPointMake(kScreen_Width*self.selectIdx, 0);
    }
    
}


-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView == self.scrollView) {
        NSInteger selectTag = scrollView.contentOffset.x/kScreen_Width;
        if (selectTag != self.selectIdx) {
            UIButton * oldBtn = [self.titleView viewWithTag:100+self.selectIdx];
            [oldBtn setTitleColor:DH_UIColorFromRGB(0x333333) forState:0];
            
            UIButton * nowBtn = [self.titleView viewWithTag:100+selectTag];
            [nowBtn setTitleColor:DH_UIColorFromRGB(0xFE575D) forState:0];
            
            self.selectIdx = selectTag;
            self.btnLIne.center = CGPointMake(nowBtn.center.x, 39);
        }
    }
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
