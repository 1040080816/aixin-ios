//
//  DHZJJLVC.m
//  hongbao
//
//  Created by Apple on 2019/1/26.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "DHZJJLVC.h"
#import "MyAPI.h"
#import "DHResultModel.h"
#import "UINavigationController+FDFullscreenPopGesture.h"

#import "CWCZJLViewController.h"
#import "CWZZJLViewController.h"
#import "CWTXJLViewController.h"
#import "ZCZRedRecordController.h"

@interface DHZJJLVC ()

@property (nonatomic,assign) NSInteger selectIdx;
@property (nonatomic,strong) UILabel *sendMoneyLB;
@property (nonatomic,strong) UILabel *grabMoneyLB;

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
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(loadTodayStats) name:@"RedPacketRecordDidReload" object:nil];
    [self setupTodayStatsView];
    self.scrollView.delegate = self;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.moneyLB.text = [NSString stringWithFormat:@"¥%0.2f",[dAppManager.currentUser.money floatValue]];
    [self loadTodayStats];
}

-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void)setupTodayStatsView{
    UIView *statsView = [[UIView alloc] init];
    statsView.translatesAutoresizingMaskIntoConstraints = NO;
    statsView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:statsView];

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"今日收益";
    title.font = [MyTool FONT:14];
    title.textColor = [UIColor colorWithWhite:0.25 alpha:1.0];
    [statsView addSubview:title];

    UILabel *sendTitle = [[UILabel alloc] init];
    sendTitle.translatesAutoresizingMaskIntoConstraints = NO;
    sendTitle.text = @"今日发包";
    sendTitle.font = [MyTool FONT:12];
    sendTitle.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    [statsView addSubview:sendTitle];

    UILabel *grabTitle = [[UILabel alloc] init];
    grabTitle.translatesAutoresizingMaskIntoConstraints = NO;
    grabTitle.text = @"今日抢包";
    grabTitle.font = [MyTool FONT:12];
    grabTitle.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    [statsView addSubview:grabTitle];

    self.sendMoneyLB = [[UILabel alloc] init];
    self.sendMoneyLB.translatesAutoresizingMaskIntoConstraints = NO;
    self.sendMoneyLB.text = @"¥0.00";
    self.sendMoneyLB.font = [MyTool BOLD_FONT:18];
    self.sendMoneyLB.textColor = [UIColor colorWithWhite:0.15 alpha:1.0];
    [statsView addSubview:self.sendMoneyLB];

    self.grabMoneyLB = [[UILabel alloc] init];
    self.grabMoneyLB.translatesAutoresizingMaskIntoConstraints = NO;
    self.grabMoneyLB.text = @"¥0.00";
    self.grabMoneyLB.font = [MyTool BOLD_FONT:18];
    self.grabMoneyLB.textColor = [UIColor colorWithWhite:0.15 alpha:1.0];
    [statsView addSubview:self.grabMoneyLB];

    UIView *line = [[UIView alloc] init];
    line.translatesAutoresizingMaskIntoConstraints = NO;
    line.backgroundColor = [UIColor colorWithWhite:0.92 alpha:1.0];
    [statsView addSubview:line];

    for (NSLayoutConstraint *constraint in self.view.constraints) {
        if (constraint.firstItem == self.titleView && constraint.firstAttribute == NSLayoutAttributeTop) {
            constraint.active = NO;
        }
    }

    [NSLayoutConstraint activateConstraints:@[
        [statsView.topAnchor constraintEqualToAnchor:self.moneyLB.bottomAnchor],
        [statsView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [statsView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [statsView.heightAnchor constraintEqualToConstant:70.0],
        [self.titleView.topAnchor constraintEqualToAnchor:statsView.bottomAnchor],

        [title.topAnchor constraintEqualToAnchor:statsView.topAnchor constant:8.0],
        [title.leadingAnchor constraintEqualToAnchor:statsView.leadingAnchor constant:12.0],
        [sendTitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:4.0],
        [sendTitle.leadingAnchor constraintEqualToAnchor:statsView.leadingAnchor constant:12.0],
        [self.sendMoneyLB.topAnchor constraintEqualToAnchor:sendTitle.bottomAnchor constant:2.0],
        [self.sendMoneyLB.leadingAnchor constraintEqualToAnchor:statsView.leadingAnchor constant:12.0],
        [grabTitle.topAnchor constraintEqualToAnchor:sendTitle.topAnchor],
        [grabTitle.leadingAnchor constraintEqualToAnchor:statsView.centerXAnchor constant:8.0],
        [self.grabMoneyLB.topAnchor constraintEqualToAnchor:grabTitle.bottomAnchor constant:2.0],
        [self.grabMoneyLB.leadingAnchor constraintEqualToAnchor:grabTitle.leadingAnchor],

        [line.leadingAnchor constraintEqualToAnchor:statsView.leadingAnchor],
        [line.trailingAnchor constraintEqualToAnchor:statsView.trailingAnchor],
        [line.bottomAnchor constraintEqualToAnchor:statsView.bottomAnchor],
        [line.heightAnchor constraintEqualToConstant:0.5],
    ]];
}

-(void)loadTodayStats{
    [MyAPI AppTodayRedPacketStatsWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess) {
            NSDictionary *dict = ret.retData;
            if ([dict isKindOfClass:[NSDictionary class]]) {
                id send = dict[@"sendMoney"] ?: dict[@"sendmoney"];
                id grab = dict[@"grabMoney"] ?: dict[@"grabmoney"];
                self.sendMoneyLB.text = [NSString stringWithFormat:@"¥%0.2f", [send floatValue]];
                self.grabMoneyLB.text = [NSString stringWithFormat:@"¥%0.2f", [grab floatValue]];
            }
        }
    } WithFailure:^(NSError *error) {
    }];
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    self.scrollView.contentSize = CGSizeMake(kScreen_Width*4, kScreen_Height-SCREEN_NavigationBarHeight-210-SCREEN_TabBarFootHeight);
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
