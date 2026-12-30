//
//  CWAdministrationViewController.m
//  hongbao
//
//  Created by admin on 2019/3/12.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "CWAdministrationViewController.h"
#import "ChangePassWordVC.h"
#import "ZCZSettingPayPsdController.h"

@interface CWAdministrationViewController ()<UITableViewDelegate,UITableViewDataSource,UIApplicationDelegate>
{
    UITableView* _tabView;
}

@end

@implementation CWAdministrationViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"账号管理";
    
    self.view.backgroundColor = DH_UIColorFromRGB(0xF5F5F5);
    
    [self createTabView];
    
    // Do any additional setup after loading the view.
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 10, SCREEN_WIDTH, 150)];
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
    btn.frame=CGRectMake(0, 220, SCREEN_WIDTH, 50);
    btn.backgroundColor=[UIColor whiteColor];
    [btn setTitle:@"退出登录" forState:UIControlStateNormal];
    [btn setTitleColor:RGBA(70, 70, 70, 1) forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 3;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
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
    
    if (indexPath.row==0) {
        cell.textLabel.text=@"修改密码";
    }
    else if (indexPath.row==1)
    {
        cell.textLabel.text=@"支付密码";
    }
    else
    {
        cell.textLabel.text=@"切换账号";
    }
    
    return cell;
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row==0) {
        [self.navigationController pushViewController:[ChangePassWordVC new] animated:YES];
    }else if (indexPath.row == 1){
        [self.navigationController pushViewController:[ZCZSettingPayPsdController new] animated:YES];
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
