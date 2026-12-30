//
//  ZCZPlatformNoticeController.m
//  hongbao
//
//  Created by admin on 2018/1/10.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZPlatformNoticeController.h"
#import "ZCZAduitAgencyCell.h"
#import "ZCZPlatformNoticeModel.h"
#import "ZCZPlatformNoticDetailController.h"

@interface ZCZPlatformNoticeController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZPlatformNoticeModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZPlatformNoticeController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"平台公告";
    
    _dataSource = [NSMutableArray array];
    
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    
    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
    __weak typeof(self) weakSelf = self;
    [header setRefreshingBlock:^(void){
        _pageIndex = 1;
        [weakSelf getListData:0];
    }];
    
    self.tableView.mj_header = header;
    
    //下拉刷新
    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        _pageIndex ++;
        [weakSelf getListData:1];
    }];
    
    [_tableView.mj_header beginRefreshing];
    
}


-(void)initTableViewUI{
    
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.bounces = YES;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.backgroundColor = [UIColor whiteColor];
    
    
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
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
    
    return 88;
    
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ZCZPlatformNoticeModel *model  = [ZCZPlatformNoticeModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    
    ZCZPlatformNoticeModel *saveModel = [ZCZPlatformNoticeModel mj_objectWithKeyValues:[MyTool getPlatformNoticeMsgFromPlatformNoticeId:model.id]];
    model = saveModel;
    
    static NSString *CellIdentifier = @"ZCZAduitAgencyCell";
    ZCZAduitAgencyCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = main_BGSelected_style;
    }
    
    if ([saveModel.status isEqualToString:@"1"]) {
        cell.cellTitleLb.text = model.title;
    }else{
        NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"  %@",model.title]];
        UIImage *img = [UIImage imageNamed:@"img_notice_noRead"];
        NSTextAttachment *textAttach = [[NSTextAttachment alloc]init];
        textAttach.image = img;
        textAttach.bounds = CGRectMake(0, -2, 34, 18);
        NSAttributedString * strA =[NSAttributedString attributedStringWithAttachment:textAttach];
        [attri insertAttributedString:strA atIndex:0];// 插入某个位置
        cell.cellTitleLb.attributedText = attri;
    }
    
    cell.cellTimeLb.text = model.createTime;
    cell.cellDetailLb.text = model.content;
  
    [cell.cellIV setHidden:YES];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    ZCZPlatformNoticeModel *model  = [ZCZPlatformNoticeModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    ZCZPlatformNoticDetailController *vc = [ZCZPlatformNoticDetailController new];
    vc.platformNoticeModel = model;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - 代理列表
-(void)getListData:(NSInteger)status{
    
    WS(weakSelf)
    [MyAPI AppPlatformNoticeListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf.tableView.mj_header endRefreshing];
        [weakSelf.tableView.mj_footer endRefreshing];
        
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            if (status == 0) {
                [weakSelf.dataSource removeAllObjects];
            }
            NSArray<ZCZPlatformNoticeModel *>  *dataArr = [ZCZPlatformNoticeModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:@"obj"]];
            
            [dataArr enumerateObjectsUsingBlock:^(ZCZPlatformNoticeModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                ZCZPlatformNoticeModel *model = [ZCZPlatformNoticeModel mj_objectWithKeyValues:obj];
                [MyTool savePlatformNoticeMsg:model AndPlatformNoticeId:model.id];
            }];
            
            if ([MyTool isObjectNULL:dataArr]||dataArr.count==0) {
                if (weakSelf.dataSource.count == 0) {
                    weakSelf.tableView.tableHeaderView = weakSelf.tableHeadView;
                }else{
                    weakSelf.tableView.tableHeaderView = nil;
                }
                [weakSelf.tableView.mj_footer endRefreshingWithNoMoreData];
            }else{
                weakSelf.tableView.tableHeaderView = nil;
                [weakSelf.dataSource addObjectsFromArray:dataArr];
            }
            
            [weakSelf.tableView reloadData];
        }else{
            [MBProgressHUD showError:message];
        }
        
    } WithFailure:^(NSError * _Nonnull error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

@end
