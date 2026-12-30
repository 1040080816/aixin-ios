//
//  ZCZHomeListTableView.m
//  hongbao
//
//  Created by admin on 2017/12/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZHomeListTableView.h"
#import "ZCZHomeListModel.h"
#import "RoomListCell.h"
#import "ZCZUserModel.h"
#import <objc/message.h>

@interface ZCZHomeListTableView ()<UITableViewDelegate,UITableViewDataSource>{
    NSMutableArray * _dataSource;
    
}

@property (nonatomic,copy) NSString *type;

@property (nonatomic,assign) NSInteger pageIndex;


@end

@implementation ZCZHomeListTableView

-(id)initWithCGRect:(CGRect)rect withType:(NSString *)type{
    if(self = [super initWithFrame:rect]){
        self.frame = rect;
        self.backgroundColor = [UIColor whiteColor];
        _type = type;
        [self initContentView];
    }
    return self;
}

-(void)initContentView{
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    WS(weakSelf)
    self.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        [weakSelf getListData:1];
    }];
    self.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
        [weakSelf getListData:weakSelf.pageIndex+1];
    }];
    [self.mj_header beginRefreshing];
}



-(void)initTableViewUI{
    
    self.dataSource = self;
    self.delegate = self;
    self.bounces = YES;
    self.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.backgroundColor = [UIColor whiteColor];
    self.separatorStyle = UITableViewCellSeparatorStyleNone;
    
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

    return 70;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ZCZHomeListModel *model  = [ZCZHomeListModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
//    model = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:model.huanxinGroupId]];
    
    static NSString *CellIdentifier = @"RoomListCell";
    RoomListCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    if ([model.type isEqualToString:homeType_DZ]) {
        cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
    }else{
        cell.label1.text = [NSString stringWithFormat:@"%@",model.name];
    }
    
    if ([model.type isEqualToString:@"3"]) {
        cell.label2.text = @"";
        cell.icon.image=[UIImage imageNamed:@"logo"];
    }else{
        cell.label2.text = @"";//[NSString stringWithFormat:@"%@个包(倍率为:%.1f)",model.amount,[model.odds floatValue]];
        [cell.icon sd_setImageWithURL:[NSURL URLWithString:model.roomUrl] placeholderImage:[UIImage imageNamed:@"logo"]];
    }
    cell.label2.font = [MyTool FONT:15];
    
    
    if ([MyTool isNULL:model.password]) {
        [cell.suoImg setHidden:YES];
    }else{
        [cell.suoImg setHidden:NO];
    }

    if ([model.userId isEqualToString:dAppManager.currentUser.userid]) {
        cell.label1.textColor = [UIColor redColor];
    }else{
        cell.label1.textColor = [UIColor blackColor];
    }
    return cell;
}


-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    ZCZHomeListModel *model = _dataSource[indexPath.row];
    if (_homeListTableViewBlock_enterChatVC) {
        _homeListTableViewBlock_enterChatVC(model);
    }
}

-(void)reloadStartData{
    [self.mj_header beginRefreshing];
}

#pragma mark - 获取数据
-(void)getListData:(NSInteger)status{
    NSString *personal = nil;
//    if ([_type isEqualToString:homeType_CL]) {
//        personal = [MyTool getObjectValueWithObject:mainObject_homePersonal_left];
//    }else{
//        personal = [MyTool getObjectValueWithObject:mainObject_homePersonal_right];
//    }
    WS(weakSelf)
    [MyAPI AppGetHomeListDataWithPage:[NSString stringWithFormat:@"%ld",(long)_pageIndex] WithType:_type WithPersonal:personal WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf.mj_header endRefreshing];
        [weakSelf.mj_footer endRefreshing];
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            DHObjectListModel * obj = retmodel.retData;
            if (status == 1) {
                _dataSource = [ZCZHomeListModel mj_objectArrayWithKeyValuesArray:obj.list];
            }else{
                [_dataSource addObjectsFromArray:[ZCZHomeListModel mj_objectArrayWithKeyValuesArray:obj.list]];
            }
            if (obj.isLastPage) {
                [weakSelf.mj_footer endRefreshingWithNoMoreData];
            }
            weakSelf.pageIndex = status;
            [weakSelf reloadData];
            
            if (obj.list && obj.list.count > 0) {
                // 保存房间数据
                [obj.list enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:obj];
                    NSLog(@"-----%@",model.huanxinGroupId);
                    [MyTool saveHomeMsg:model AndHomeId:model.huanxinGroupId];
                }];
            }
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [weakSelf.mj_header endRefreshing];
        [weakSelf.mj_footer endRefreshing];
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
    }];
}

@end
