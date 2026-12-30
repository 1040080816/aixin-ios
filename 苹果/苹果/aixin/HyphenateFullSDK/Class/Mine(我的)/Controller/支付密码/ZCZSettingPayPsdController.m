//
//  ZCZSettingPayPsdController.m
//  hongbao
//
//  Created by admin on 2017/11/16.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZSettingPayPsdController.h"
#import "ForgetPdViewController.h"

#import "ZCZChangePayPSDController.h"
#import "ZCZSurePayPsdController.h"

@interface ZCZSettingPayPsdController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray *dataSource;

@end

@implementation ZCZSettingPayPsdController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"支付密码";
    
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    
    [self initTableViewUI];
}

-(void)initTableViewUI{
    _dataSource = [NSMutableArray arrayWithObjects:@"修改支付密码",@"忘记支付密码",nil];
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.bounces = NO;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    UIView * bgview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, kScreen_Height)];
    bgview.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];
    _tableView.backgroundView = bgview;
}


#pragma -mark TableView
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if(_dataSource==nil||_dataSource.count==0){
        return 0;
    }

    return _dataSource.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 60;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{

    float cellHeight = 60;
    
    static NSString *reuseIdentifier = @"cell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuseIdentifier];
    if (!cell)
    {
        cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:reuseIdentifier];
    }
    cell.backgroundColor = [UIColor whiteColor];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    cell.textLabel.text = _dataSource[indexPath.row];

    cell.accessoryView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"icon_right_gray"]];
    cell.accessoryView.hidden = NO;
    cell.backgroundColor = [UIColor whiteColor];
    
    if (indexPath.row != (_dataSource.count-1)) {
        UILabel * line = [[UILabel alloc]initWithFrame:CGRectMake(15, cellHeight-0.5, MainScreenSize_WIDTH-15, 0.5)];
        line.backgroundColor = DH_Color_UIColorFromRGB(0xe0e0e0);
        [cell addSubview:line];
    }
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    switch (indexPath.row) {
        case 0:
        {
            ZCZSurePayPsdController *vc = [[ZCZSurePayPsdController alloc]init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case 1:
        {
            ForgetPdViewController *vc = [[ForgetPdViewController alloc]init];
            vc.isPayPsd = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        default:
            break;
    }
}

@end
