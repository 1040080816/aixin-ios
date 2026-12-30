//
//  ZCZAgencyMemberController.m
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZAgencyMemberController.h"

#import "ZCZAgencyMemberCell.h"
#import "ZCZAgencyMemberModel.h"
#import "ZCZAgencyMemberNowCell.h"

@interface ZCZAgencyMemberController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZAgencyMemberModel *> *dataSource;
@property (nonatomic,assign) NSInteger currentIndex;

@end

@implementation ZCZAgencyMemberController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"我的推荐";
    
    [self configUI];
}

-(void)configUI{
    self.dataSource = [[NSMutableArray alloc]init];
    self.tableVIew.dataSource = self;
    self.tableVIew.delegate = self;
    [self.tableVIew registerNib:[UINib nibWithNibName:@"ZCZAgencyMemberNowCell" bundle:nil] forCellReuseIdentifier:@"ZCZAgencyMemberNowCell"];
    self.tableVIew.estimatedRowHeight = 379.0f;
    self.tableVIew.rowHeight = UITableViewAutomaticDimension;
    self.tableVIew.tableFooterView = [[UIView alloc]init];
    if ([self.tableVIew respondsToSelector:@selector(setSeparatorInset:)]) {
        [self.tableVIew setSeparatorInset:UIEdgeInsetsZero];
    }
    if ([self.tableVIew respondsToSelector:@selector(setLayoutMargins:)]) {
        [self.tableVIew setLayoutMargins:UIEdgeInsetsZero];
    }
    __weak typeof(self) weakSelf = self;
    self.tableVIew.mj_header = [MJRefreshHeader headerWithRefreshingBlock:^{
        [weakSelf getListData:0];
    }];
    
    //下拉刷新
    self.tableVIew.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        [weakSelf getListData:weakSelf.currentIndex++];
    }];
    [self getListData:0];
}



#pragma -mark TableView
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.dataSource.count;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ZCZAgencyMemberModel *model  = self.dataSource[indexPath.row];
    static NSString *CellIdentifier = @"ZCZAgencyMemberNowCell";
    ZCZAgencyMemberNowCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[ZCZAgencyMemberNowCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ZCZAgencyMemberNowCell"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }

    [cell.icon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    cell.nameLB.text = model.nickname;
    cell.phoneLB.text = [model.phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
    cell.timeLB.text = [NSString stringWithFormat:@"%@ 注册",model.createTime];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}



#pragma mark - 会员列表
-(void)getListData:(NSInteger)status{

    WS(weakSelf)
    [MyAPI AppProxyAndUserDataWithPage:[NSString stringWithFormat:@"%ld",status] WithProxy:nil  withSearch:@"" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf.tableVIew.mj_header endRefreshing];
        [weakSelf.tableVIew.mj_footer endRefreshing];
        
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"推荐-------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            weakSelf.currentIndex = status;
            NSArray<ZCZAgencyMemberModel *>  *dataArr = [ZCZAgencyMemberModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
            if (status == 0) {
                weakSelf.dataSource = [NSMutableArray arrayWithArray:dataArr];
                weakSelf.tableVIew.tableHeaderView = dataArr.count == 0 ? weakSelf.tableHeadView : nil;
            }else{
                [weakSelf.dataSource addObjectsFromArray:dataArr];
            }
            if ([MyTool isObjectNULL:dataArr]||dataArr.count==0) {
                [weakSelf.tableVIew.mj_footer endRefreshingWithNoMoreData];
            }
            [weakSelf.tableVIew reloadData];
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [weakSelf.tableVIew.mj_header endRefreshing];
        [weakSelf.tableVIew.mj_footer endRefreshing];
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}


@end
