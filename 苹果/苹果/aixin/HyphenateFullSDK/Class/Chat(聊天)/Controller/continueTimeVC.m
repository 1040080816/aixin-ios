//
//  continueTimeVC.m
//  hongbao
//
//  Created by luoping on 2017/3/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "continueTimeVC.h"
#import "MyAPI.h"
#import "RoomCardModelDetail.h"
#import "ContinueCell.h"
#import "PeoPleInfo.h"
@interface continueTimeVC ()<UITableViewDelegate,UITableViewDataSource>
@property(nonatomic,strong)UITableView *tableView;
@property (nonatomic,strong)NSMutableArray *dataArray;
@end

@implementation continueTimeVC
-(UITableView *)tableView{
    if (nil == _tableView){
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height) style:UITableViewStylePlain];
        _tableView.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:242.0/255];
    }
    return _tableView;
}
-(NSMutableArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray  =[NSMutableArray array];
    }
    return _dataArray;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    [self configUI];
    [self loaData];
    [self loadData1];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(notClick) name:@"roomCard" object:nil];
}
-(void)notClick{
    [self.dataArray removeAllObjects];
    [self loaData];
    [self.tableView reloadData];
}
-(void)loaData{
   
    [MyAPI AppUserRoomCardWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [self hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        if ([result boolValue] == YES){
            NSArray *arr1 = [retmodel.retData isKindOfClass:[NSArray class]] ? retmodel.retData : @[];
            for (NSDictionary *dic1 in arr1) {
                
                RoomCardModelDetail *model = [[RoomCardModelDetail alloc] initWithDictionary:dic1 error:nil];
                [self.dataArray addObject:model];
            }
            [self.tableView reloadData];
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [self hideHud];
        [MBProgressHUD showError:@"连接超时"];
    }];

}
-(void)loadData1{
    [self showHudInView:self.view hint:@"正在加载"];
    [MyAPI AppPeopleCenterWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [self hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        if ([result boolValue] == YES){
            id retData = retmodel.retData ?: @{};
            PeoPleInfo *model = [[PeoPleInfo alloc] initWithString:[MyTool dictionaryToJson:retData] error:nil];
            
            self.gold = model.gold;
            
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [self hideHud];
        [MBProgressHUD showError:@"连接超时"];
    }];
    
}

-(void)configUI{
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = @"请选择房卡";
    UIButton *addButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 100, 25)];
    [addButton setTitle:@"购买房卡"  forState:UIControlStateNormal];
//    [addButton addTarget:self action:@selector(addFriendAction) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *addFriendItem = [[UIBarButtonItem alloc] initWithCustomView:addButton];
    self.navigationItem.rightBarButtonItems = @[addFriendItem];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerNib:[UINib nibWithNibName:@"ContinueCell" bundle:nil] forCellReuseIdentifier:@"ContinueCell"];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.view addSubview:self.tableView];

}
//购买点击事件
-(void)addFriendAction{
//    CreateRoomViewController *vc = [[CreateRoomViewController alloc]init];
//    vc.gold = self.gold;
//    [self.navigationController pushViewController:vc animated:YES];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.dataArray.count;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 80;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    ContinueCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"ContinueCell" forIndexPath:indexPath];
    if(cell == nil){
        cell = [[ContinueCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ContinueCell"];
    }
    RoomCardModelDetail *model = self.dataArray[indexPath.row];
    cell.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:242.0/255];
    cell.label1.text = [NSString stringWithFormat:@"房卡序列号: %@",model.cardNum] ;
    cell.label2.text = model.title;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    return cell;
    
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    ContinueCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    cell.btn1.selected = YES;
     RoomCardModelDetail *model = self.dataArray[indexPath.row];
    NSLog(@"%@房间类型",self.type);
    __weak typeof(self) weakself = self;
    if ([self.type isEqualToString:homeName_CL]) {
        [self showHudInView:self.view hint:@"正在加载"];
        [MyAPI AppChangeRoomThunderWithName:@"" WithBagAmount:@"" WithMoney:@"" WithMultiple:@"" WithCardNum:model.cardNum WithId:self.roomId WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            [weakself hideHud];
            NSDictionary *dic = (NSDictionary *)json;
            DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
            NSString *result = retmodel.retSuccess ? @"1" : @"0";
            NSString *message = retmodel.retMsg;
            if ([result boolValue] == YES){
                
                [[NSNotificationCenter defaultCenter]postNotificationName:@"newtime1" object:@{@"time":model.cardTime}];
                [weakself.navigationController popViewControllerAnimated:YES];
                
            }else{
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
            [weakself hideHud];
            [MBProgressHUD showError:@"连接超时"];
        }];

    }else{
        [MyAPI AppRenewWithRoomId:self.roomId WithCardNun:model.cardNum WithType:self.type  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        NSString *result = retmodel.retSuccess ? @"1" : @"0";
        NSString *message = retmodel.retMsg;
        if ([result boolValue] == YES){
            [weakself.navigationController popViewControllerAnimated:YES];
             [[NSNotificationCenter defaultCenter]postNotificationName:@"newtime1" object:@{@"time":model.cardTime}];
            
        }else{
            [MBProgressHUD showError:message];
        }

    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        
    }];
    }
}

@end
