//
//  ZCZApplyRecordController.m
//  hongbao
//
//  Created by admin on 2018/1/2.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZApplyRecordController.h"
#import "ZCZApplyListCell.h"
#import "ZCZApplyListModel.h"
#import "NSString+Size.h"

@interface ZCZApplyRecordController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZApplyListModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZApplyRecordController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"申请记录";
    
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
     ZCZApplyListModel *model  = [ZCZApplyListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    if ([model.status isEqualToString:@"2"]) {
        NSString *contentStr = model.content;
        CGFloat f = contentStr.length>0 ?[contentStr heightWithFont:[UIFont systemFontOfSize:14.0f] constrainedToWidth:((kScreen_Width - 109) )] : 0;
        return 122 + f - 10;
      
    }else{
         return 88;
    }
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ZCZApplyListModel *model  = [ZCZApplyListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    
    static NSString *CellIdentifier = @"ZCZApplyListCell";
   ZCZApplyListCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    
    cell.cellTimeLb.text = model.createTime;
    if ([model.applyProxy isEqualToString:@"1"]) {
        cell.cellLevelLb.text = @"一级代理";
    }else{
        cell.cellLevelLb.text = @"二级代理";
    }
    [cell setCellStatusLbShowWithStatus:model.status];
    
      float cellheight = 0;
    
    if ([model.status isEqualToString:@"2"]) {
        [cell.cellRefusalReasonLb setHidden:NO];
        [cell.cellRefusalPromptLb setHidden:NO];
        cell.cellRefusalReasonLb.text = model.content;
        NSString *contentStr = model.content;
        CGFloat f = contentStr.length>0 ?[contentStr heightWithFont:[UIFont systemFontOfSize:14.0f] constrainedToWidth:((kScreen_Width - 109) )] : 0;
        float height =  f-4 ;
        
//        CGRect frame = cell.cellRefusalReasonLb.frame;
//        frame.size.height += height/2;
//        cell.cellRefusalReasonLb.frame = frame;
        
        cellheight = 122 + f-10;
    }else{
        cellheight = 88;
        [cell.cellRefusalReasonLb setHidden:YES];
        [cell.cellRefusalPromptLb setHidden:YES];
    }
    
 
    
  
    UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, cellheight - 0.5, kScreen_Width,0.5)];
    lineLabel.backgroundColor = RGBJ(212);
    [cell addSubview:lineLabel];
    
//    cell.cellMoneyLb.text = [NSString stringWithFormat:@"获得%@趣币",model.money];
//    cell.cellTimeLb.text = model.createTime;
//    cell.cellDetailMsgLb.text = [NSString stringWithFormat:@"使用%@积分",model.credit];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}



#pragma mark - 代理列表
-(void)getListData:(NSInteger)status{
    
    
    WS(weakSelf)
    [MyAPI AppApplyAgencyListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] withType:_type WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
            NSArray<ZCZApplyListModel *>  *dataArr = [ZCZApplyListModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:@"obj"]];
            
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
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}


@end
