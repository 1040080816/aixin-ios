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
@property (nonatomic,strong) UILabel *walletMoneyLB;

- (UILabel *)makeAmountLabel;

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
    self.walletMoneyLB.text = self.moneyLB.text;
    [self loadTodayStats];
}

-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void)setupTodayStatsView{
    self.walletTitleLB.hidden = YES;
    self.moneyLB.hidden = YES;

    UIStackView *headerStack = [[UIStackView alloc] init];
    headerStack.axis = UILayoutConstraintAxisHorizontal;
    headerStack.distribution = UIStackViewDistributionFillEqually;
    headerStack.alignment = UIStackViewAlignmentTop;
    headerStack.spacing = 10.0;
    headerStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:headerStack];

    NSArray *titles = @[@"我的钱包（金）", @"今日收益", @"今日抢包"];
    self.walletMoneyLB = [self makeAmountLabel];
    self.sendMoneyLB = [self makeAmountLabel];
    self.grabMoneyLB = [self makeAmountLabel];
    self.walletMoneyLB.text = self.moneyLB.text.length > 0 ? self.moneyLB.text : @"¥0.00";
    self.sendMoneyLB.text = @"¥0.00";
    self.grabMoneyLB.text = @"¥0.00";
    NSArray *amounts = @[self.walletMoneyLB, self.sendMoneyLB, self.grabMoneyLB];

    for (NSInteger i = 0; i < titles.count; i++) {
        UIStackView *column = [[UIStackView alloc] init];
        column.axis = UILayoutConstraintAxisVertical;
        column.alignment = UIStackViewAlignmentLeading;
        column.spacing = 4.0;
        column.translatesAutoresizingMaskIntoConstraints = NO;

        UILabel *titleLabel = [[UILabel alloc] init];
        titleLabel.text = titles[i];
        titleLabel.font = [MyTool FONT:13];
        titleLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
        titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [column addArrangedSubview:titleLabel];
        [column addArrangedSubview:amounts[i]];

        [headerStack addArrangedSubview:column];
    }

    [NSLayoutConstraint activateConstraints:@[
        [headerStack.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:10.0],
        [headerStack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:10.0],
        [headerStack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-10.0],
        [headerStack.heightAnchor constraintEqualToConstant:70.0],
    ]];
}

- (UILabel *)makeAmountLabel {
    UILabel *label = [[UILabel alloc] init];
    label.font = [MyTool FONT:20];
    label.textColor = [UIColor colorWithWhite:0.2 alpha:1.0];
    label.textAlignment = NSTextAlignmentLeft;
    label.translatesAutoresizingMaskIntoConstraints = NO;
    return label;
}

-(void)loadTodayStats{
    [MyAPI AppTodayRedPacketStatsWithHuanxinGroupId:self.huanxinGroupId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
