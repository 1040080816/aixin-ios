//
//  CWPHBViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/18.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWPHBViewController.h"

@interface CWPHBViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    UITableView* _tabView;
    
    NSMutableArray* _dataArr;
    
    UIButton* _selectedBtn;
    
    UIView* _lineView;
    
    NSInteger _flag;
}
@end

@implementation CWPHBViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    self.title=@"排行榜";
    
    _dataArr=[NSMutableArray array];
    
    _flag=0;
    
    [self createView];
    
    [self createTabView];
    
    [self getDataSourse];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)getDataSourse
{
    [_dataArr removeAllObjects];
    
    NSString* url=@"";
    if (_flag==0) {
        url=[NSString stringWithFormat:@"%@/api/frontBase/DayRank/inviteDayList",mainUrl_Base];
    }
    else if (_flag==1)
    {
        url=[NSString stringWithFormat:@"%@/api/frontBase/DayRank/faBaoDayList",mainUrl_Base];
    }
    else
    {
        url=[NSString stringWithFormat:@"%@/api/frontBase/DayRank/getBaoDayList",mainUrl_Base];
    }
    [MyBaseAPI get:url params:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nonnull responseObject) {
        NSDictionary *dic = (NSDictionary *)responseObject;
        
        if ([dic[@"result"] integerValue]==0){
            NSArray* array=dic[@"obj"];
            if (array.count>0) {
                for (NSDictionary* dict in array) {
                    [_dataArr addObject:dict];
                }
            }
            
            [_tabView reloadData];
        }
    } failure:^(NSURLSessionDataTask * _Nonnull task, NSError * _Nonnull error) {
        [MBProgressHUD showError:[error description]];
    }];
}

-   (void)createView
{
    UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH/375*100)];
    iView.image=[UIImage imageNamed:@"phb_banner"];
    [self.view addSubview:iView];
    
    NSArray* array=[NSArray arrayWithObjects:@"今日直推",@"今日发包",@"今日抢包",nil];
    for (int i=0; i<3; i++) {
        UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame=CGRectMake(SCREEN_WIDTH/3*i, CGRectGetMaxY(iView.frame), SCREEN_WIDTH/3, 40);
        [btn setTitle:array[i] forState:UIControlStateNormal];
        [btn setTitleColor:DH_Color_UIColorFromRGB(0x333333) forState:UIControlStateNormal];
        btn.titleLabel.font=[UIFont systemFontOfSize:15.0f];
        [btn setTitleColor:DH_Color_UIColorFromRGB(0xFD7138) forState:UIControlStateSelected];
        if (i==0) {
            btn.selected=YES;
            _selectedBtn=btn;
        }
        btn.tag=500+i;
        [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:btn];
    }
    
    _lineView = [[UIView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/12, CGRectGetMaxY(iView.frame)+38, SCREEN_WIDTH/6, 2)];
    _lineView.backgroundColor = DH_Color_UIColorFromRGB(0xFD7138);
    [self.view addSubview:_lineView];
}

-   (void)btnAct:(UIButton*)btn
{
    _selectedBtn.selected=NO;
    btn.selected=YES;
    _selectedBtn=btn;
    
    _flag=btn.tag-500;
    
    [UIView animateWithDuration:0.2 animations:^{
        _lineView.frame=CGRectMake(SCREEN_WIDTH/12+SCREEN_WIDTH/3*(btn.tag-500), SCREEN_WIDTH/375*100+38, SCREEN_WIDTH/6, 2);
    }];
    
    [self getDataSourse];
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(_lineView.frame)+5, SCREEN_WIDTH, SCREEN_HEIGHT-CGRectGetMaxY(_lineView.frame)-5-SCREEN_NavigationBarHeight)];
    _tabView.backgroundColor=[UIColor clearColor];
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
    if (_dataArr.count>0) {
        return _dataArr.count;
    }
    return 0;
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
    
    if (_dataArr.count>0) {
        
        NSDictionary* dict=_dataArr[indexPath.row];
        
        UILabel* numLabel=[[UILabel alloc] initWithFrame:CGRectMake(20, 0, 20, 50)];
        numLabel.text=[NSString stringWithFormat:@"%ld",indexPath.row+1];
        numLabel.font=[UIFont systemFontOfSize:15.0f];
        [cell.contentView addSubview:numLabel];
        
        UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(45, 9, 32, 32)];
        iView.layer.cornerRadius=16.0f;
        iView.layer.masksToBounds=YES;
        [iView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%@",mainUrl_Base,dict[@"avatarUrl"]]]  placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        [cell.contentView addSubview:iView];
        
        UILabel* phoneLabel=[[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(iView.frame)+15, 15, SCREEN_WIDTH/2, 20)];
        phoneLabel.textColor=[UIColor grayColor];
        phoneLabel.font=[UIFont systemFontOfSize:13.0f];
        if (![dict[@"phone"] isEqualToString:@""]) {
            phoneLabel.text=[dict[@"phone"] stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
        }
        [cell.contentView addSubview:phoneLabel];
        
        UILabel* personLabel=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-100-15, 15, 100, 20)];
        if (_flag==0) {
            personLabel.text=[NSString stringWithFormat:@"%@人",dict[@"inviteCountToday"]];
        }
        else
        {
            personLabel.text=[NSString stringWithFormat:@"￥%@",dict[@"money"]];
        }
        personLabel.font=[UIFont systemFontOfSize:15.0f];
        personLabel.textAlignment=NSTextAlignmentRight;
        [cell.contentView addSubview:personLabel];
    }
    
    return cell;
}

@end
