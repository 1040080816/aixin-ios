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
    
    _dataArr=@[];
    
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
    
    UILabel *emptyLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 100, SCREEN_WIDTH, 30)];
    emptyLabel.text = @"暂无可设置项";
    emptyLabel.textAlignment = NSTextAlignmentCenter;
    emptyLabel.textColor = RGBA(150, 150, 150, 1);
    emptyLabel.font = [MyTool FONT:15];
    [self.view addSubview:emptyLabel];
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 0;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 0;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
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
    
    cell.textLabel.text=_dataArr[indexPath.section][indexPath.row];
    cell.textLabel.textColor=RGBA(70, 70, 70, 1);
    
    if (indexPath.section==0) {
        if (indexPath.row==0) {
            [cell.contentView addSubview:_nameLabel];
            
            UIView* line=[[UIView alloc] initWithFrame:CGRectMake(0, 49, SCREEN_WIDTH, 0.5)];
            line.backgroundColor=RGBA(242, 242, 242, 1);
            [cell.contentView addSubview:line];
        }
        else
        {
            [cell.contentView addSubview:_phoneLabel];
        }
    }
    else if (indexPath.section==1)
    {
        UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 15, SCREEN_WIDTH/2-30, 20)];
        label.textAlignment=NSTextAlignmentRight;
        label.textColor=[UIColor grayColor];
        [cell.contentView addSubview:label];
        if (indexPath.row==0) {
            label.text=@"已设置";
            
            UIView* line=[[UIView alloc] initWithFrame:CGRectMake(0, 49, SCREEN_WIDTH, 0.5)];
            line.backgroundColor=RGBA(242, 242, 242, 1);
            [cell.contentView addSubview:line];
        }
        else
        {
            label.text=@"未设置";
        }
    }
    else
    {
        if (indexPath.row!=2) {
            UIView* line=[[UIView alloc] initWithFrame:CGRectMake(0, 49, SCREEN_WIDTH, 0.5)];
            line.backgroundColor=RGBA(242, 242, 242, 1);
            [cell.contentView addSubview:line];
        }
    }
    
    return cell;
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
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
