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
    UIStackView *statsView = [[UIStackView alloc] init];
    statsView.axis = UILayoutConstraintAxisHorizontal;
    statsView.spacing = 12.0;
    statsView.alignment = UIStackViewAlignmentCenter;
    statsView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:statsView];

    self.sendMoneyLB = [[UILabel alloc] init];
    self.sendMoneyLB.font = [MyTool FONT:12];
    self.sendMoneyLB.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    self.sendMoneyLB.text = @"今日收益 ¥0.00";
    self.sendMoneyLB.textAlignment = NSTextAlignmentRight;
    [statsView addArrangedSubview:self.sendMoneyLB];

    self.grabMoneyLB = [[UILabel alloc] init];
    self.grabMoneyLB.font = [MyTool FONT:12];
    self.grabMoneyLB.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    self.grabMoneyLB.text = @"今日抢包 ¥0.00";
    self.grabMoneyLB.textAlignment = NSTextAlignmentRight;
    [statsView addArrangedSubview:self.grabMoneyLB];

    for (NSLayoutConstraint *constraint in self.view.constraints) {
        if ((constraint.firstItem == self.moneyLB && constraint.firstAttribute == NSLayoutAttributeTrailing) ||
            (constraint.secondItem == self.moneyLB && constraint.secondAttribute == NSLayoutAttributeTrailing)) {
            constraint.active = NO;
            break;
        }
    }
    [NSLayoutConstraint activateConstraints:@[
        [statsView.centerYAnchor constraintEqualToAnchor:self.moneyLB.centerYAnchor],
        [statsView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-10.0],
        [statsView.heightAnchor constraintEqualToConstant:20.0],
        [self.moneyLB.trailingAnchor constraintLessThanOrEqualToAnchor:statsView.leadingAnchor constant:-8.0],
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
                self.sendMoneyLB.text = [NSString stringWithFormat:@"今日收益 ¥%0.2f", [send floatValue]];
                self.grabMoneyLB.text = [NSString stringWithFormat:@"今日抢包 ¥%0.2f", [grab floatValue]];
            }
        }
    } WithFailure:^(NSError *error) {
    }];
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
