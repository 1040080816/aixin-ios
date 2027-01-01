//
//  CWCurrencyViewController.m
//  hongbao
//
//  Created by admin on 2019/3/12.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "CWCurrencyViewController.h"

@interface CWCurrencyViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    UITableView* _tabView;
    
    NSArray* _dataArr;
}
@end

@implementation CWCurrencyViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"通用";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    _dataArr=@[];
    
    [self createTabView];
    
    UILabel *emptyLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 100, SCREEN_WIDTH, 30)];
    emptyLabel.text = @"暂无可设置项";
    emptyLabel.textAlignment = NSTextAlignmentCenter;
    emptyLabel.textColor = RGBA(150, 150, 150, 1);
    emptyLabel.font = [MyTool FONT:15];
    [self.view addSubview:emptyLabel];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_TabBarHeight-SCREEN_NavigationBarHeight)];
    _tabView.backgroundColor=[UIColor clearColor];
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.separatorStyle=NO;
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
    UIView* vv=[[UIView alloc] initWithFrame:CGRectZero];
    vv.backgroundColor=[UIColor clearColor];
    return vv;
}

-   (UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* strID=@"cellid";
    
    UITableViewCell* cell=[tableView dequeueReusableCellWithIdentifier:nil];
    if (cell==nil) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:strID];
    }
    cell.selectionStyle=NO;
    if (indexPath.section==5) {
        cell.accessoryType=NO;
        
        UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame=CGRectMake(0, 0, SCREEN_WIDTH, 50);
        btn.backgroundColor=[UIColor whiteColor];
        [btn setTitle:@"清除聊天记录" forState:UIControlStateNormal];
        [btn setTitleColor:RGBA(70, 70, 70, 1) forState:UIControlStateNormal];
        [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
        [cell.contentView addSubview:btn];
    }
    else
    {
        cell.textLabel.text=_dataArr[indexPath.section][indexPath.row];
        cell.textLabel.textColor=RGBA(70, 70, 70, 1);
        
        cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
        
        if (indexPath.section==1) {
            if (indexPath.row!=3) {
                UIView* line=[[UIView alloc] initWithFrame:CGRectMake(0, 49, SCREEN_WIDTH, 0.5)];
                line.backgroundColor=RGBA(242, 242, 242, 1);
                [cell.contentView addSubview:line];
            }
        }
        else if (indexPath.section==3||indexPath.section==4)
        {
            if (indexPath.row==0) {
                UIView* line=[[UIView alloc] initWithFrame:CGRectMake(0, 49, SCREEN_WIDTH, 0.5)];
                line.backgroundColor=RGBA(242, 242, 242, 1);
                [cell.contentView addSubview:line];
            }
        }
    }
    
    return cell;
}

-   (void)btnAct:(UIButton*)btn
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
