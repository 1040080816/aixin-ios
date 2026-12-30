//
//  CWSetViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWSetViewController.h"
#import "CWSafeViewController.h"
#import "AppDelegate.h"
#import "ZCZLoginViewController.h"
#import "CWCurrencyViewController.h"

@interface CWSetViewController ()<UITableViewDelegate,UITableViewDataSource,UIApplicationDelegate>
{
    UITableView* _tabView;
}

@end

@implementation CWSetViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"设置";
    
    self.view.backgroundColor = DH_UIColorFromRGB(0xF5F5F5);
    
    [self createTabView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 230)];
    _tabView.backgroundColor = DH_UIColorFromRGB(0xF5F5F5);
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.bounces= NO;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    _tabView.separatorColor = DH_UIColorFromRGB(0xF5F5F5);
    _tabView.separatorInset = UIEdgeInsetsMake(0, 0, 0, 0);
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
    
    UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame=CGRectMake(0, 280, SCREEN_WIDTH, 50);
    btn.backgroundColor=[UIColor whiteColor];
    [btn setTitle:@"退出登录" forState:UIControlStateNormal];
    [btn setTitleColor:RGBA(70, 70, 70, 1) forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
}

-   (void)btnAct:(UIButton*)btn
{
    WS(weakSelf)
    [self showHudInView:self.view hint:NSLocalizedString(@"setting.logoutOngoing", @"loging out...")];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        EMError *error = [[EMClient sharedClient] logout:YES];
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf hideHud];
            if (error != nil) {
                [weakSelf showHint:error.errorDescription];
            }
            else{
                AppDelegate *appDele = [UIApplication sharedApplication].delegate;
                appDele.window.rootViewController = [[UINavigationController alloc]initWithRootViewController:[ZCZLoginViewController new]];
                
                [MyTool SetInfoWith:@"username" AndValue:nil];
                [MyTool SetInfoWith:@"phone" AndValue:nil];
                [MyTool SetInfoWith:@"password" AndValue:nil];
                [MyTool SetInfoWith:@"userid" AndValue:nil];
                [MyTool removeUserModel];
            }
        });
    });
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 3;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section==0) {
        return 2;
    }
    return 1;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 10;
}

-   (UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView* vv=[[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 10)];
    vv.backgroundColor=[UIColor clearColor];
    return vv;
}

-   (UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* strID=@"cellID";
    
    UITableViewCell* cell=[tableView dequeueReusableCellWithIdentifier:nil];
    if (cell==nil) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:strID];
    }
    cell.selectionStyle=NO;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    
    if (indexPath.section==0) {
        if (indexPath.row==0) {
            cell.textLabel.text=@"账号与安全";
        }
        else if (indexPath.row==1)
        {
            cell.textLabel.text=@"通用";
        }
    }
    else if (indexPath.section==1)
    {
        cell.textLabel.text=@"声音设置";
        
        cell.accessoryType = NO;
        
        UISwitch* swich=[[UISwitch alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-15-51, 12, 0, 0)];
        NSString *switc = [MyTool GetInfoWith:@"switch"];
        if ([switc isEqualToString:@"off"]) {
            swich.on = NO;
        }else{
            swich.on = YES;
        }
//        swich.onTintColor=DH_Color_UIColorFromRGB(0xf13d27);
        [swich addTarget:self action:@selector(valueChanged:) forControlEvents:(UIControlEventValueChanged)];
        [cell.contentView addSubview:swich];
    }
    else
    {
        cell.textLabel.text=@"关于爱信";
    }
    cell.textLabel.textColor=RGBA(70, 70, 70, 1);
    
    return cell;
}

-   (void)valueChanged:(UISwitch*)swich
{
    if (swich.on) {
        [MyTool SetInfoWith:@"switch" AndValue:@"on"];
        
        EMPushOptions *options = [[EMClient sharedClient] pushOptions];
        options.noDisturbStatus = EMPushNoDisturbStatusClose;
        options.noDisturbingStartH = 0;
        options.noDisturbingEndH = 24;
        [[EMClient sharedClient] updatePushNotificationOptionsToServerWithCompletion:^(EMError *aError) {
            NSLog(@"===guanbi:%@",aError);
        }];
    }
    else
    {
        EMPushOptions *options = [[EMClient sharedClient] pushOptions];
        options.noDisturbStatus = EMPushNoDisturbStatusDay;
        options.noDisturbingStartH = 0;
        options.noDisturbingEndH = 24;
        [[EMClient sharedClient] updatePushNotificationOptionsToServerWithCompletion:^(EMError *aError) {
            NSLog(@"===dakai:%@",aError);
        }];
        [MyTool SetInfoWith:@"switch" AndValue:@"off"];
    }
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    if (indexPath.section==0) {
        if (indexPath.row==0) {
            CWSafeViewController* cs=[[CWSafeViewController alloc] init];
            [self.navigationController pushViewController:cs animated:YES];
        }
        else
        {
            [self.navigationController pushViewController:[CWCurrencyViewController new] animated:YES];
        }
    }
    else
    {
        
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
