//
//  RedPackageDetail.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RedPackageDetail.h"
#import "RPHeadCell.h"
#import "RPDetailCell.h"
#import "RPDetail1Cell.h"
#import "AllCell.h"
#import "MyAPI.h"
#import "ZCZRedDetailModel.h"

@interface RedPackageDetail ()<UITableViewDelegate,UITableViewDataSource>
@property(nonatomic,strong)UITableView *tableView;
@property (nonatomic,strong)UIImageView *tableHeadView;

@property (nonatomic,strong) ZCZRedDetailModel *redDetailModel;
@property (nonatomic,strong) NSArray<ZCZRedDetailPeopleModel *> *dataArray;

@property (nonatomic,strong) ZCZPeopleHXModel *peopleModel;


@property (nonatomic,strong) NSMutableArray * redMax;
@property (nonatomic,strong) NSMutableArray * redMin;
@property (nonatomic,strong) NSMutableArray * redLei;
@property (nonatomic,assign) BOOL showLei;
@end

@implementation RedPackageDetail

-(NSArray<ZCZRedDetailPeopleModel *> *)dataArray{
    if (!_dataArray) {
        _dataArray  = [NSArray array];
    }
    return _dataArray;
}

-(UITableView *)tableView{
    if (nil == _tableView){
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, SCREEN_NavigationBarHeight, self.view.width, SCREEN_HEIGHT-SCREEN_NavigationBarHeight) style:UITableViewStylePlain];
        _tableView.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:242.0/255];
    }
    return _tableView;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.modalPresentationStyle = UIModalPresentationFullScreen;
    self.title = @"红包详情";
    self.peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:_homeListModel.huanxinGroupId]];
    self.view.backgroundColor = [UIColor whiteColor];
    
    _redLei = [NSMutableArray array];
    _redMax = [NSMutableArray array];
    _redMin = [NSMutableArray array];
    [self config];
    [self loadData];
}

-(void)loadData{
    if (self.isLoadData == YES) {
        WS(weakself)
        if (![self.type isEqualToString:@"basiccrowdcbag"]) {
            [MyAPI AppRabGetDetailWithRedBagId:_redMsgModel.redpacketid WithloginName:nil WithType:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                DHResultModel * retmodel = [ZCZRedDetailModel dh_setModelByData:json];
                if (retmodel.retSuccess) {
                    weakself.redDetailModel = retmodel.retData;
                    weakself.dataArray = weakself.redDetailModel.redPacketNumberList;
                    [weakself chulizhonglei];
                }else{
                    [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
                }
            } WithFailure:^(NSError * _Nonnull error) {
                [SVProgressHUD showErrorWithStatus:@"连接超时"];
            }];
            
        }else{
            [MyAPI AppNoPushQunRedPackageRabFilterrWithRedBagId:self.redPackageId WithLoginName:self.name WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                NSDictionary *dic = (NSDictionary *)json;
                DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
                NSString *result = retmodel.retSuccess ? @"1" : @"0";
                NSString *message = retmodel.retMsg;
                
                NSLog(@"---------%@",dic);
                
                if ([result boolValue] == YES){
                    [weakself hideHud];
                    //                HBFilterModel *model = [[HBFilterModel alloc]initWithString:dic[@"data"] error:nil];
                    //
                    //                weakself.model1 = model;
                    //                weakself.dataArray = model.rabs;
                    //                [weakself.tableView reloadData];
                }else{
                    [weakself hideHud];
                    [MBProgressHUD showError:message];
                }
                
                
                
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                
            }];
            
        }
    }
}

-(void)chulizhonglei{
    self.redMax = [NSMutableArray array];
    self.redMin = [NSMutableArray array];
    NSString * thunderPoint = [NSString stringWithFormat:@"%@",self.redDetailModel.thunderPoint];
    self.redLei = [thunderPoint componentsSeparatedByString:@","];
    CGFloat maxPrice = -100000000.0;
    CGFloat minPrice = 100000000.0;
    NSMutableArray * hasLei = [NSMutableArray array];
    for (int idx = 0; idx<self.dataArray.count; idx++) {
        ZCZRedDetailPeopleModel * obj = self.dataArray[idx];
        
        if ([self.redDetailModel.amount integerValue] == self.dataArray.count) {
            //最佳
            if ([obj.money floatValue] > maxPrice) {
                maxPrice = [obj.money floatValue];
                self.redMax = [NSMutableArray arrayWithObjects:[NSString stringWithFormat:@"%d",idx], nil];
            }else if ([obj.money floatValue] == maxPrice){
                [self.redMax addObject:[NSString stringWithFormat:@"%d",idx]];
            }
            
            //最差
            if ([obj.money floatValue] < minPrice) {
                minPrice = [obj.money floatValue];
                self.redMin = [NSMutableArray arrayWithObjects:[NSString stringWithFormat:@"%d",idx], nil];
            }else if ([obj.money floatValue] == minPrice){
                [self.redMin addObject:[NSString stringWithFormat:@"%d",idx]];
            }
        }
        
        //雷点
        NSString * money = [NSString stringWithFormat:@"%0.2f",[obj.money floatValue]];
        NSString * pLast = [money substringFromIndex:money.length-1];
        [hasLei addObject:pLast];
    }
    self.showLei = YES;
    for (NSString * str in self.redLei) {
        if (![hasLei containsObject:str]) {
            self.showLei = NO;
            self.redLei = [NSMutableArray array];
            break;
        }
    }
    [self.tableView reloadData];
}



-(void)config{
    
    self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageNamed:@"矩形-lp2"]];
    UIImageView *view1 = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, SCREEN_NavigationBarHeight)];
    view1.image = [UIImage imageNamed:@"矩形-lp2"];
    [self.view addSubview:view1];
    UIButton *btn1 = [[UIButton alloc]init];
    [btn1 setImage:[UIImage imageNamed:@"back"] forState:UIControlStateNormal];
    [btn1 addTarget:self action:@selector(back1) forControlEvents:UIControlEventTouchUpInside];
    
    [view1 addSubview:btn1];
    btn1.userInteractionEnabled = YES;
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(view1).offset(5);
        make.top.equalTo(view1).offset(SCREEN_StatuBarHeight+2);
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(20);
        
    }];
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = @"返回";
    label1.textColor = [UIColor whiteColor];
    label1.font = [UIFont systemFontOfSize:16.0f];
    [view1 addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(btn1.mas_right).offset(5);
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(40);
        make.centerY.equalTo(btn1.mas_centerY);
    }];
    
    
    UILabel *titleLb = ({
        UILabel *label = [[UILabel alloc]init];
        label.text = @"红包详情";
        label.font = [UIFont systemFontOfSize:17.0f];
        label.textColor = [UIColor whiteColor];
        label;
    });
    [view1 addSubview:titleLb];
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(view1);
        make.height.mas_equalTo(30);
        make.width.mas_equalTo(80);
        make.centerY.equalTo(btn1.mas_centerY);
    }];
    
    UIButton *btn2 = [[UIButton alloc]init];
    
    [btn2 addTarget:self action:@selector(back1) forControlEvents:UIControlEventTouchUpInside];
    view1.userInteractionEnabled = YES;
    [view1 addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(view1);
        make.height.mas_equalTo(64);
        make.width.mas_equalTo(100);
    }];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerNib:[UINib nibWithNibName:@"RPHeadCell" bundle:nil] forCellReuseIdentifier:@"RPheadCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"RPDetail1Cell" bundle:nil] forCellReuseIdentifier:@"RPDetail1Cell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"RPDetailCell" bundle:nil] forCellReuseIdentifier:@"RPDetailCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"AllCell" bundle:nil] forCellReuseIdentifier:@"allcell"];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    self.automaticallyAdjustsScrollViewInsets = NO;
    if (@available(iOS 11.0, *)) {
        self.tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
    [self.view addSubview:self.tableView];
    self.tableHeadView = [[UIImageView alloc]initWithFrame:CGRectMake(0, SCREEN_NavigationBarHeight, SWidth, 0)];
    self.tableHeadView .image = [UIImage imageNamed:@"矩形-lp2"];
    [self.view addSubview:self.tableHeadView];
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
-(void)back1{
    
    [self dismissViewControllerAnimated:YES completion:nil];
}
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
    
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.dataArray.count + 2;
    
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    CGFloat width = CGRectGetWidth(tableView.bounds);
    if (indexPath.row == 0) {
        return [RPHeadCell cw_heightForWidth:width];
    }else if (indexPath.row == 1){
        return [AllCell cw_rowHeightForWidth:width];
    }else {
        return [RPDetail1Cell cw_rowHeightForWidth:width];
    }
}


-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        RPHeadCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"RPheadCell" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[RPHeadCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RPheadCell"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
//        isPunish
        
        if ([self.type isEqualToString:@"basiccrowdcbag"]) {
            cell.userName.text = [NSString stringWithFormat:@"%@的红包",self.redMsgModel.nickname];;
        }else{
            cell.userName.text = [NSString stringWithFormat:@"%@的红包",self.redMsgModel.nickname];
        }
        
        [cell.iconImg sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.redMsgModel.headImg)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    
        if (self.dataArray.count > 0) {
            for (int i = 0; i<self.dataArray.count; i++) {
                ZCZRedDetailPeopleModel *model = self.dataArray[i];
                if ([model.userName isEqualToString:self.userModel.nickName]) {
                    float money = model.money.floatValue;
                    NSString *strOfMoney = [NSString stringWithFormat:@"%.2f%@",money,moneyStr_normal];
                    NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:strOfMoney];
                    NSRange range = [strOfMoney rangeOfString:moneyStr_normal];
                    [str addAttribute:NSFontAttributeName value:[UIFont fontWithName:@"Arial" size:15.0 * MIN(MAX(SCREEN_WIDTH / 375.0f, 0.85f), 1.3f)] range:range];
                    [str addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithRed:76/255.0 green:76/255.0 blue:76/255.0 alpha:1.0] range:range];
                    cell.money.attributedText = str;
                    
                    if ([MyTool isNULL:model.welfareType]) {
                        cell.label1.text = @"红包已经存入您的账号";
                    }else{
                        cell.label1.text = [NSString stringWithFormat:@"恭喜您获得福利包%@%@，已存入您的账户",model.welfare,moneyStr_normal];
                    }
//                    if (money == 0.00 ) {
//                        cell.label1.text = @"";
//                        cell.money.text = @"";
//                    }
                }
                if ([model.userId isEqualToString:dAppManager.currentUser.userid]) {
                    cell.money.text = [NSString stringWithFormat:@"%0.2f元",[model.money floatValue]];
                }
            }
        }else{
            cell.label1.text = @"";
            cell.money.text = @"";
        }
     
        return  cell;
    }else if (indexPath.row == 1){
        AllCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"allcell" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[AllCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"allcell"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        NSInteger amount = self.dataArray.count;
        NSInteger allAmount = [self.redDetailModel.amount integerValue];
        
        __block float alreadyRobbedAmount = 0;
        [self.dataArray enumerateObjectsUsingBlock:^(ZCZRedDetailPeopleModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            ZCZRedDetailPeopleModel *model = [ZCZRedDetailPeopleModel mj_objectWithKeyValues:obj];
            alreadyRobbedAmount += [model.money floatValue];
        }];
        NSString *alreadyRobbedAmountStr = [NSString stringWithFormat:@"%.2f",alreadyRobbedAmount];
        if ([self.redDetailModel.type isEqualToString:homeType_CL]) {
            if (amount == allAmount) {
                cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,已被抢完    雷点：%@",amount,allAmount,self.redDetailModel.thunderPoint,alreadyRobbedAmountStr];
            }else{
                if ([self.userModel.userid isEqualToString:_redMsgModel.id]) {
//                      cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,还剩%ld个    共%@/%.2f%@    雷点：%@",amount,allAmount,allAmount-amount,alreadyRobbedAmountStr,[_redDetailModel.money floatValue],moneyStr_normal,self.redDetailModel.thunderPoint];
                    cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,还剩%ld个    共%.2f%@    雷点：%@",amount,allAmount,allAmount-amount,[_redDetailModel.money floatValue],moneyStr_normal,self.redDetailModel.thunderPoint];
                }else{
                     cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,还剩%ld个   雷点：%@",amount,allAmount,allAmount-amount,self.redDetailModel.thunderPoint];
                }
            }
        }else{
            if (amount == allAmount) {
                cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,已被抢完",amount,allAmount,alreadyRobbedAmountStr];
            }else{
                if ([self.userModel.userid isEqualToString:_redMsgModel.id]) {
//                      cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,还剩%ld个    共%@/%.2f%@",amount,allAmount,allAmount-amount,alreadyRobbedAmountStr,[_redDetailModel.money floatValue],moneyStr_normal];
                    cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,还剩%ld个    共%.2f%@",amount,allAmount,allAmount-amount,[_redDetailModel.money floatValue],moneyStr_normal];
                }else{
                      cell.label1.text = [NSString stringWithFormat:@"已领取%ld/%ld个,还剩%ld个",amount,allAmount,allAmount-amount];
                }
            }
        }
        
        return  cell;
        
    }else{
        __block ZCZRedDetailPeopleModel *model = self.dataArray[indexPath.row-2];
        RPDetail1Cell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"RPDetail1Cell" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[RPDetail1Cell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RPDetail1Cell"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        float money = model.money.floatValue;
        cell.money.text = [NSString stringWithFormat:@"%.2f%@",money,moneyStr_normal];
        cell.name.text = model.nickName;
        
        NSDate * timeDate = [NSDate dateWithTimeIntervalSince1970:[model.rabTime integerValue]/1000];
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateStyle:NSDateFormatterFullStyle];
        [dateFormatter setTimeStyle:NSDateFormatterFullStyle];
        [dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
        cell.time.text = [dateFormatter stringFromDate:timeDate];
        [cell.iconImag sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(model.headImg)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        
        cell.cellStatusStrLb.text = @"";
        [cell.cellStatusView setHidden:YES];
        NSMutableArray * imgnames = [NSMutableArray array];
        NSMutableArray * titlenames = [NSMutableArray array];
        //是否免死
        if ([model.isPtUser isEqualToString:@"1"]){
            [imgnames addObject:@"mianfei"];
            [titlenames addObject:@"免死"];
            if ([self.redDetailModel.amount integerValue] != self.dataArray.count) {
                NSString * moneyString = [NSString stringWithFormat:@"%.2f%@",money,moneyStr_normal];
                moneyString = [moneyString stringByReplacingCharactersInRange:NSMakeRange(moneyString.length-2, 1) withString:@"*"];
                cell.money.text = moneyString;
            }
        }else if (self.showLei){
            //是否中雷
            NSString * money = [NSString stringWithFormat:@"%0.2f",[model.money floatValue]];
            NSString * pLast = [money substringFromIndex:money.length-1];
            if ([self.redLei containsObject:pLast]) {
                [imgnames addObject:@""];
                [titlenames addObject:@"不幸中雷"];
            }
        }
        if ([self.redDetailModel.amount integerValue] == self.dataArray.count) {
            //是否最大
            if ([self.redMax containsObject:[NSString stringWithFormat:@"%d",indexPath.row-2]]) {
                [imgnames addObject:@"img_sqzj"];
                [titlenames addObject:@"手气最佳"];
            }
            //是否最小
            if ([self.redMin containsObject:[NSString stringWithFormat:@"%d",indexPath.row-2]]) {
//                [imgnames addObject:@"img_sqzc"];
//                [titlenames addObject:@"手气最差"];
            }
        }
        
        if (titlenames.count > 0) {
            NSMutableAttributedString *attri = [[NSMutableAttributedString alloc] initWithString:[titlenames componentsJoinedByString:@""]];
            NSInteger orgx = 0;
            NSInteger idx = 0;
            for (NSString * titleStr in titlenames) {
                UIImage *img2 = [UIImage imageNamed:[NSString stringWithFormat:@"%@",imgnames[idx]]];
                NSTextAttachment *textAttach2 = [[NSTextAttachment alloc]init];
                textAttach2.image = img2;
                textAttach2.bounds = CGRectMake(0, -7, 20, 20);
                NSAttributedString * strA2 =[NSAttributedString attributedStringWithAttachment:textAttach2];
                [attri insertAttributedString:strA2 atIndex:orgx];// 插入某个位置
                
                orgx+=titleStr.length+1;
                idx++;
            }
            cell.cellStatusStrLb.attributedText = attri;
        }
        
        
//
//        if ([model.isPtUser isEqualToString:@"1"]){
//            NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@",@"免死"]];
//            UIImage *img2 = [UIImage imageNamed:@"jinpai"];
//            NSTextAttachment *textAttach2 = [[NSTextAttachment alloc]init];
//            textAttach2.image = img2;
//            textAttach2.bounds = CGRectMake(0, -7, 20, 20);
//            NSAttributedString * strA2 =[NSAttributedString attributedStringWithAttachment:textAttach2];
//            [attri insertAttributedString:strA2 atIndex:0];// 插入某个位置
//
//            NSRange range22=[[attri string]rangeOfString:@"免死"];
//            [attri addAttribute:NSForegroundColorAttributeName value:[UIColor redColor] range:range22];
//            [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range22];
//            cell.cellStatusStrLb.attributedText = attri;
//        }
////        if ([model.isPunish isEqualToString:@"2"] && [_homeListModel.type isEqualToString:homeType_CL]) {
////            if ([model.isPtUser isEqualToString:@"2"]) {
////                NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@",@"不幸中雷"]];
////
////                UIImage *img2 = [UIImage imageNamed:@"img_bxzl"];
////                NSTextAttachment *textAttach2 = [[NSTextAttachment alloc]init];
////                textAttach2.image = img2;
////                textAttach2.bounds = CGRectMake(0, -2, 12, 12);
////                NSAttributedString * strA2 =[NSAttributedString attributedStringWithAttachment:textAttach2];
////                [attri insertAttributedString:strA2 atIndex:0];// 插入某个位置
////
////                NSRange range22=[[attri string]rangeOfString:@"不幸中雷"];
////                [attri addAttribute:NSForegroundColorAttributeName value:RGB(255, 0, 0) range:range22];
////                [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range22];
////
////                cell.cellStatusStrLb.attributedText = attri;
////            }
////        }
//
//
//        if ([self.redDetailModel.amount integerValue] == _dataArray.count) {
//            __block BOOL isMax = YES;
//            [_dataArray enumerateObjectsUsingBlock:^(ZCZRedDetailPeopleModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//                ZCZRedDetailPeopleModel *objModel = [ZCZRedDetailPeopleModel mj_objectWithKeyValues:obj];
//                if ([model.money floatValue] < [objModel.money floatValue]) {
//                    isMax = NO;
//                    return ;
//                }
//            }];
//            if (isMax) {
//                if ([model.isPunish isEqualToString:@"2"] && [_homeListModel.type isEqualToString:homeType_CL]) {
//                    if ([model.isPtUser isEqualToString:@"2"]) {
//                        NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ %@",@"不幸中雷",@"手气最佳"]];
//
//                        UIImage *img2 = [UIImage imageNamed:@"img_bxzl"];
//                        NSTextAttachment *textAttach2 = [[NSTextAttachment alloc]init];
//                        textAttach2.image = img2;
//                        textAttach2.bounds = CGRectMake(0, -2, 12, 12);
//                        NSAttributedString * strA2 =[NSAttributedString attributedStringWithAttachment:textAttach2];
//                        [attri insertAttributedString:strA2 atIndex:0];// 插入某个位置
//
//                        NSRange range22=[[attri string]rangeOfString:@"不幸中雷"];
//                        [attri addAttribute:NSForegroundColorAttributeName value:RGB(255, 0, 0) range:range22];
//                        [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range22];
//
//                        UIImage *img = [UIImage imageNamed:@"img_sqzj"];
//                        NSTextAttachment *textAttach = [[NSTextAttachment alloc]init];
//                        textAttach.image = img;
//                        textAttach.bounds = CGRectMake(0, -2, 12, 12);
//                        NSAttributedString * strA =[NSAttributedString attributedStringWithAttachment:textAttach];
//                        [attri insertAttributedString:strA atIndex:6];// 插入某个位置
//
//                        NSRange range11=[[attri string]rangeOfString:@"手气最佳"];
//                        [attri addAttribute:NSForegroundColorAttributeName value:RGB(255, 118, 57) range:range11];
//                        [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range11];
//
//                        cell.cellStatusStrLb.attributedText = attri;
//                    }
//                }else{
//                    if ([model.isPtUser isEqualToString:@"2"]) {
//                        NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@",@"手气最佳"]];
//                        UIImage *img = [UIImage imageNamed:@"img_sqzj"];
//                        NSTextAttachment *textAttach = [[NSTextAttachment alloc]init];
//                        textAttach.image = img;
//                        textAttach.bounds = CGRectMake(0, -2, 12, 12);
//                        NSAttributedString * strA =[NSAttributedString attributedStringWithAttachment:textAttach];
//                        [attri insertAttributedString:strA atIndex:0];// 插入某个位置
//
//                        NSRange range11=[[attri string]rangeOfString:@"手气最佳"];
//                        [attri addAttribute:NSForegroundColorAttributeName value:RGB(255, 118, 57) range:range11];
//                        [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range11];
//
//                        cell.cellStatusStrLb.attributedText = attri;
//                    }
//                }
//            }else{
//
//                __block BOOL isMin = YES;
//                [_dataArray enumerateObjectsUsingBlock:^(ZCZRedDetailPeopleModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//                    ZCZRedDetailPeopleModel *objModel = [ZCZRedDetailPeopleModel mj_objectWithKeyValues:obj];
//                    if ([model.money floatValue] > [objModel.money floatValue]) {
//                        isMin = NO;
//                        return ;
//                    }
//                }];
//
//                if (isMin) {
//                    if ([model.isPunish isEqualToString:@"2"] && [_homeListModel.type isEqualToString:homeType_CL]) {
//                        if ([model.isPtUser isEqualToString:@"2"]) {
//                            NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ %@",@"不幸中雷",@"手气最差"]];
//
//                            UIImage *img2 = [UIImage imageNamed:@"img_bxzl"];
//                            NSTextAttachment *textAttach2 = [[NSTextAttachment alloc]init];
//                            textAttach2.image = img2;
//                            textAttach2.bounds = CGRectMake(0, -2, 12, 12);
//                            NSAttributedString * strA2 =[NSAttributedString attributedStringWithAttachment:textAttach2];
//                            [attri insertAttributedString:strA2 atIndex:0];// 插入某个位置
//
//                            NSRange range22=[[attri string]rangeOfString:@"不幸中雷"];
//                            [attri addAttribute:NSForegroundColorAttributeName value:RGB(255, 0, 0) range:range22];
//                            [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range22];
//
//
//                            UIImage *img = [UIImage imageNamed:@"img_sqzc"];
//                            NSTextAttachment *textAttach = [[NSTextAttachment alloc]init];
//                            textAttach.image = img;
//                            textAttach.bounds = CGRectMake(0, -2, 12, 12);
//                            NSAttributedString * strA =[NSAttributedString attributedStringWithAttachment:textAttach];
//                            [attri insertAttributedString:strA atIndex:6];// 插入某个位置
//
//                            NSRange range11=[[attri string]rangeOfString:@"手气最差"];
//                            [attri addAttribute:NSForegroundColorAttributeName value:[UIColor redColor] range:range11];
//                            [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range11];
//
//                            cell.cellStatusStrLb.attributedText = attri;
//                        }
//                    }else{
//                        if ([model.isPtUser isEqualToString:@"2"]) {
//                            NSMutableAttributedString *attri =  [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@",@"手气最差"]];
//                            UIImage *img = [UIImage imageNamed:@"img_sqzc"];
//                            NSTextAttachment *textAttach = [[NSTextAttachment alloc]init];
//                            textAttach.image = img;
//                            textAttach.bounds = CGRectMake(0, -2, 12, 12);
//                            NSAttributedString * strA =[NSAttributedString attributedStringWithAttachment:textAttach];
//                            [attri insertAttributedString:strA atIndex:0];// 插入某个位置
//
//                            NSRange range11=[[attri string]rangeOfString:@"手气最差"];
//                            [attri addAttribute:NSForegroundColorAttributeName value:RGBJ(163) range:range11];
//                            [attri addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:12] range:range11];
//
//                            cell.cellStatusStrLb.attributedText = attri;
//                        }
//                    }
//                }else{
//                    [cell.cellStatusView setHidden:YES];
//                }
//            }
//        }else{
//             [cell.cellStatusView setHidden:YES];
//        }
            return  cell;
    }
    
}
-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    CGFloat contY = scrollView.contentOffset.y;
    if (contY <= 0) {
        self.tableHeadView.height = -contY;
        
    }
}


@end

