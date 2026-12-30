//
//  ZCZAuditAgencyController.m
//  hongbao
//
//  Created by admin on 2018/1/4.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZAuditAgencyController.h"
#import "ZCZAduitAgencyCell.h"
#import "ZCZApplyListModel.h"
#import "ZCZStartApplyController.h"

@interface ZCZAuditAgencyController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray<ZCZApplyListModel *> *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@end

@implementation ZCZAuditAgencyController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    if ([_type isEqualToString:type_auditList]) {
        self.title = @"我的审核";
    }else{
       self.title = @"申请记录";
    }
    
    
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
    
    ZCZApplyListModel *model  = [ZCZApplyListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    
    ZCZApplyListModel *saveModel = [ZCZApplyListModel mj_objectWithKeyValues:[MyTool getApplyMsgFromApplyId:model.id]];
    model = saveModel;
    
    static NSString *CellIdentifier = @"ZCZAduitAgencyCell";
    ZCZAduitAgencyCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }

//    if (saveModel.isRead) {
        cell.cellTitleLb.text = @"审核通知";
//    }else{
//        NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"  %@",@"审核通知"]];
//        UIImage *img = [UIImage imageNamed:@"img_newMsg"];
//        NSTextAttachment *textAttach = [[NSTextAttachment alloc]init];
//        textAttach.image = img;
//        textAttach.bounds = CGRectMake(0, 0, 14, 14);
//        NSAttributedString * strA =[NSAttributedString attributedStringWithAttachment:textAttach];
//        [attri insertAttributedString:strA atIndex:0];// 插入某个位置
//        cell.cellTitleLb.attributedText = attri;
//    }
    
    cell.cellTimeLb.text = model.createTime;
    cell.cellDetailLb.text = [NSString stringWithFormat:@"%@发来一条审核通知,点击查看详情",model.nickname];
    if ([model.status isEqualToString:@"1"]) {
        [cell.cellIV setHidden:NO];
        [cell.cellIV setHighlighted:YES];
    }else if ([model.status isEqualToString:@"2"]) {
        [cell.cellIV setHidden:NO];
        [cell.cellIV setHighlighted:NO];
    }else if ([model.status isEqualToString:@"3"]) {
        [cell.cellIV setHidden:YES];
    }
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
     ZCZApplyListModel *model  = [ZCZApplyListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    ZCZStartApplyController *vc = [ZCZStartApplyController new];
    vc.isAudit = YES;
    vc.applyListModel = model;
    [self.navigationController pushViewController:vc animated:YES];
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
            
            [dataArr enumerateObjectsUsingBlock:^(ZCZApplyListModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                ZCZApplyListModel *model = [ZCZApplyListModel mj_objectWithKeyValues:obj];
                
             ZCZApplyListModel *saveModel = [ZCZApplyListModel mj_objectWithKeyValues:[MyTool getApplyMsgFromApplyId:model.id]];
                if ([MyTool isObjectNULL:saveModel] || [MyTool isNULL:saveModel.id]) {
                    model.isRead = NO;
                    [MyTool saveApplyMsg:model AndApplyId:model.id];
                }else{
                    model.isRead = saveModel.isRead;
                    [MyTool saveApplyMsg:model AndApplyId:model.id];
                }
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
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

@end
