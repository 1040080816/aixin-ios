//
//  CWWalletViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWWalletViewController.h"
#import "CWCZJLViewController.h"
#import "CWZZJLViewController.h"
#import "CWTXJLViewController.h"
#import "ZCZRedRecordController.h"

@interface CWWalletViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    UITableView* _tabView;
}
@end

@implementation CWWalletViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"我的钱包";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    [self createView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight)];
    _tabView.backgroundColor=[UIColor whiteColor];
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 4;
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
    
    if (indexPath.row==0) {
        cell.textLabel.text=@"充值记录";
    }
    else if (indexPath.row==1)
    {
        cell.textLabel.text=@"转账记录";
    }
    else if (indexPath.row==2)
    {
        cell.textLabel.text=@"提现记录";
    }
    else
    {
        cell.textLabel.text=@"红包记录";
    }
    cell.textLabel.font=[UIFont systemFontOfSize:15.0f];
    
    return cell;
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row==0) {
        CWCZJLViewController* cz=[[CWCZJLViewController alloc] init];
        [self.navigationController pushViewController:cz animated:YES];
    }
    else if (indexPath.row==1)
    {
        CWZZJLViewController* cz=[[CWZZJLViewController alloc] init];
        [self.navigationController pushViewController:cz animated:YES];
    }
    else if (indexPath.row==2)
    {
        CWTXJLViewController* cz=[[CWTXJLViewController alloc] init];
        [self.navigationController pushViewController:cz animated:YES];
    }
    else
    {
        ZCZRedRecordController *vc = [[ZCZRedRecordController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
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
