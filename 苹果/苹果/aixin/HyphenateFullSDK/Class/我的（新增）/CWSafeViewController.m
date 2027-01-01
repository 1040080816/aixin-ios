//
//  CWSafeViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWSafeViewController.h"
#import "ChangePassWordVC.h"
#import "ZCZSettingPayPsdController.h"
#import "ZCZRegisterViewController.h"

@interface CWSafeViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    UITableView* _tabView;
    
    NSArray* _dataArr;
    
    UILabel* _nameLabel;
    
    UILabel* _phoneLabel;

}

@end

@implementation CWSafeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"账号与安全";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    _dataArr=@[@[@"找回密码"]];
    
    _nameLabel=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 15, SCREEN_WIDTH/2-30, 20)];
    _nameLabel.text=dAppManager.currentUser.nickName;
    _nameLabel.textColor=[UIColor grayColor];
    _nameLabel.textAlignment=NSTextAlignmentRight;
    
    _phoneLabel=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 15, SCREEN_WIDTH/2-30, 20)];
    _phoneLabel.text=dAppManager.currentUser.phone;
    _phoneLabel.textAlignment=NSTextAlignmentRight;
    _phoneLabel.textColor=[UIColor grayColor];
    
    [self createTabView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 380)];
    _tabView.backgroundColor=[UIColor clearColor];
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.separatorStyle=NO;
    _tabView.bounces=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
    
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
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
    UITableViewCell* cell=[tableView dequeueReusableCellWithIdentifier:strID];
    if (cell==nil) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:strID];
    }
    cell.selectionStyle=UITableViewCellSelectionStyleDefault;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    cell.textLabel.text=_dataArr[indexPath.section][indexPath.row];
    cell.textLabel.textColor=RGBA(70, 70, 70, 1);
    return cell;
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0 && indexPath.row == 0) {
        ZCZRegisterViewController *vc = [[ZCZRegisterViewController alloc] init];
        vc.type = 2;
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
        nav.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:nav animated:YES completion:nil];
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
