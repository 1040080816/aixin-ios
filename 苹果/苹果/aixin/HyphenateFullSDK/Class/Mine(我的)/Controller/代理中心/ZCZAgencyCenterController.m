//
//  ZCZAgencyCenterController.m
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZAgencyCenterController.h"
#import "ZCZListFriendModel.h"
#import "ZCZRedRecordCell.h"
#import "SGQRCode.h"
#import "SGQRCodeGenerateManager.h"
#import "ZCZAgencyCenterModel.h"
#import "ZCZAgencyMamberOneController.h"
#import "ZCZProfitDetailsOneController.h"

@interface ZCZAgencyCenterController ()<UITableViewDelegate,UITableViewDataSource,UIPickerViewDelegate,UIPickerViewDataSource>


@property (nonatomic,strong) NSMutableArray *dataSource;

@property (nonatomic,assign) NSInteger pageIndex;

@property (nonatomic,strong) UIImageView *qCodeIV;

@property (nonatomic,strong) UIView *sectionView;

@property (nonatomic,strong) UIButton *leftBtn;

@property (nonatomic,strong) UIButton *rightBtn;

@property (nonatomic,strong) UIPickerView *pickView;

@property (nonatomic,strong) NSString *yearStr;

@property (nonatomic,strong) NSString *dayStr;

@property (nonatomic,strong) ZCZAgencyCenterModel *agencyCenterModel;

//日收益
@property (nonatomic,strong) UILabel * dayProfit;
//月收益
@property (nonatomic,strong) UILabel * monthProfit;

@end

@implementation ZCZAgencyCenterController


- (IBAction)codeView_SaveCodeAction:(UIButton *)sender {
    [self saveQrCodeAction];
}

#pragma mark - 保存二维码
- (void)saveQrCodeAction{
    if ([MyTool isNULL:self.userModel.phone]) {
        [self showHint:@"暂无二维码"];
        return;
    }
    UIImageWriteToSavedPhotosAlbum(self.qCodeIV.image, self, @selector(image:didFinishSavingWithError:contextInfo:), NULL);
}

//回调方法
- (void)image: (UIImage *) image didFinishSavingWithError: (NSError *) error contextInfo: (void *) contextInfo
{
    NSString *msg = nil ;
    if(error != NULL){
        msg = @"保存图片失败" ;
    }else{
        msg = @"保存图片成功" ;
    }
    [self showHint:msg];
}



- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"代理中心";

//        _dataSource = [NSMutableArray arrayWithObjects:@"1.群抢红包收益：",@"2.推荐代理收益：",@"3.代理手续费(日)：", nil];
    
    if ([self.userModel.proxy isEqualToString:@"1"]) {
        _dataSource = [NSMutableArray arrayWithObjects:@"1.二级代理收益",@"2.普通会员收益", nil];
    }else{
        _dataSource = [NSMutableArray arrayWithObjects:@"",@"普通会员收益", nil];
    }
    
    
    
    [self.codeView setHidden:YES];
    [_codeView_UserIV sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.userModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    _codeView_UserNameLb.text = self.userModel.nickName;
    _codeView_PhoneLb.text = self.userModel.phone;
     [self setupGenerate_Icon_QRCode];
    
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(changeCodeViewIsHide)];
    [_codeView addGestureRecognizer:tapGesture];
    
    BlockButton *memberCenterButton = [[BlockButton alloc] initWithFrame:CGRectMake(0, 0, 80, 20)];
    [memberCenterButton setTitle:@"我的会员"  forState:UIControlStateNormal];
    [memberCenterButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [memberCenterButton.titleLabel setFont:[UIFont systemFontOfSize:14]];
    WS(weakSelf)
    memberCenterButton.block = ^(BlockButton *btn) {
        ZCZAgencyMamberOneController *vc = [[ZCZAgencyMamberOneController alloc]init];
        if ([weakSelf.userModel.proxy isEqualToString:@"2"]) {
            vc.isErJiProxy = YES;
        }
        [weakSelf.navigationController pushViewController:vc animated:YES];
    };
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:memberCenterButton];

    
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    
//    MJRefreshGifHeader *header = [[MJRefreshGifHeader alloc]init];
//    __weak typeof(self) weakSelf = self;
//    [header setRefreshingBlock:^(void){
//        _pageIndex = 1;
//        [weakSelf getListData:0];
//    }];
//    self.tableView.mj_header = header;
//
//    //下拉刷新
//    self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^(void){
//        _pageIndex ++;
//        [weakSelf getListData:1];
//    }];
    
    NSDate *date = [NSDate date];
    NSDateFormatter *dateformatter = [[NSDateFormatter alloc] init];
    [dateformatter setDateFormat:@"yyyyMM"];
    NSString *year = [dateformatter stringFromDate:date];
    
    _yearStr = year;
    
    NSDateFormatter *dateformatter2 = [[NSDateFormatter alloc] init];
    [dateformatter2 setDateFormat:@"dd"];
    NSString *day = [dateformatter2 stringFromDate:date];
    _dayStr = day;
    
//    [self getListData:0];
}

#pragma mark - 改变二维码页面是否隐藏
-(void)changeCodeViewIsHide{
    if (self.codeView.hidden) {
        self.codeView.hidden = NO;
        self.codeView.alpha = 0;
        [UIView animateWithDuration:0.5 animations:^{
             self.codeView.alpha = 1;
        } completion:^(BOOL finished) {
            
        }];
    }else{
        self.codeView.hidden = NO;
        self.codeView.alpha = 1;
        [UIView animateWithDuration:0.5 animations:^{
            self.codeView.alpha = 0;
        } completion:^(BOOL finished) {
            self.codeView.hidden = YES;
        }];
    }
}




-(void)initTableViewUI{
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.bounces = YES;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.backgroundColor = main_BGColor;
    
    
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    [self initTableHeadView];
    
    [self createSectionView];
    
}

-(void)initTableHeadView{
    self.tableHeadView = ({
        UIView *tableHeadView = [[UIView alloc]initWithFrame:CGRectMake(0, 64, kScreen_Width, kScreen_Width*3/5-40)];
        tableHeadView.backgroundColor = RGB(254, 232, 208);
        tableHeadView;
    });
    
    float imageHeight = self.tableHeadView.frame.size.height - 40;
    _qCodeIV = [[UIImageView alloc]initWithFrame:CGRectMake(30, 20, self.tableHeadView.size.width - 60, imageHeight)];
    [_qCodeIV setImage:[UIImage imageNamed:@"img_agencyBg"]];
    [self.tableHeadView addSubview:_qCodeIV];
    
    UILabel *qCodeTitleLb = ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(20,20,CGRectGetWidth(_qCodeIV.frame)-40,30)];
        label.textAlignment =NSTextAlignmentCenter;
        label.font = [UIFont systemFontOfSize:20];
        label.textColor = RGB(43, 47, 48);
        if ([self.userModel.proxy isEqualToString:@"1"]) {
            label.text = @"一级代理邀请码";
        }else{
            label.text = @"代理邀请码";
        }
        label;
    });
    [_qCodeIV addSubview:qCodeTitleLb];
    
    UILabel *qCodeContentLb = ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(20,CGRectGetHeight(_qCodeIV.frame) -10 - 50,CGRectGetWidth(_qCodeIV.frame) - 40,50)];
        label.textAlignment =NSTextAlignmentCenter;
        label.font = [UIFont systemFontOfSize:35];
        label.textColor = RGB(32, 160, 51);
        label.text = self.userModel.inviteCode;
        label;
    });
    [_qCodeIV addSubview:qCodeContentLb];
    
//    //日收益、月收益
//    self.dayProfit = [[UILabel alloc]initWithFrame:CGRectMake(0, kScreen_Width*3/5-40, kScreen_Width/2.0, 50)];
//    self.dayProfit.font = [UIFont systemFontOfSize:16.0];
//    self.dayProfit.textAlignment = NSTextAlignmentCenter;
//    self.dayProfit.text = @"日收益：0.00";
//    self.dayProfit.backgroundColor = [UIColor whiteColor];
//    [self.tableHeadView addSubview:self.dayProfit];
//
//    self.monthProfit = [[UILabel alloc]initWithFrame:CGRectMake(kScreen_Width/2.0, kScreen_Width*3/5-40, kScreen_Width/2.0, 50)];
//    self.monthProfit.font = [UIFont systemFontOfSize:16.0];
//    self.monthProfit.textAlignment = NSTextAlignmentCenter;
//    self.monthProfit.text = @"月收益：0.00";
//    self.monthProfit.backgroundColor = [UIColor whiteColor];
//    [self.tableHeadView addSubview:self.monthProfit];
//
//    UILabel *bottomLineLb = ({
//        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0,CGRectGetHeight(self.tableHeadView.frame)-0.5,CGRectGetWidth(self.tableHeadView.frame),0.5)];
//        label.textAlignment =NSTextAlignmentLeft;
//        label.backgroundColor = RGBJ(198);
//        label;
//    });
//    [self.tableHeadView addSubview:bottomLineLb];
//
//    [self getProfitData];
    
//    UIButton *btn = ({
//        UIButton *clickBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
//        [clickBtn setTitle:@"查看邀请二维码" forState:UIControlStateNormal];
//        clickBtn.frame = CGRectMake(self.tableHeadView.frame.size.width/2-50, _qCodeIV.frame.origin.y + _qCodeIV.frame.size.height + 15, 100, 30);
//        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:14]];
//        [clickBtn setBackgroundColor:[UIColor clearColor]];
//        [clickBtn setTitleColor:RGB(169, 155, 140) forState:UIControlStateNormal];
//        [clickBtn addTarget:self action:@selector(showCodeView) forControlEvents:UIControlEventTouchDown];
//        clickBtn.layer.masksToBounds = YES;
//        clickBtn.layer.cornerRadius = 4;
//
//        clickBtn;
//    });
//    [self.tableHeadView addSubview:btn];
    self.tableView.tableHeaderView = self.tableHeadView;

    
    self.tableFooterView = ({
        
        UIView * view = [[UIView alloc]initWithFrame:CGRectMake(0, 0,kScreen_Width,40)];
        view.backgroundColor = [UIColor whiteColor];
        
        UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, 20, view.frame.size.width, 0.5)];
        lineLabel.backgroundColor = RGB(219, 82, 60);
        [view addSubview:lineLabel];
        
        UILabel *title = ({
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(view.frame.size.width/2 - 50,0,100,40)];
            label.textAlignment =NSTextAlignmentCenter;
            label.backgroundColor = [UIColor whiteColor];
            label.font = [UIFont systemFontOfSize:16];
            label.textColor = RGB(219, 82, 60);
            label.text = @"收益说明";
            label;
        });
        [view addSubview:title];
    
        UILabel *contentLb = ({
            float llbGap = 20;
            
            NSString *contentStr = nil;
            if ([self.userModel.proxy isEqualToString:@"1"]) {
                 contentStr = @"1.包含群抢红包收益。（自动抢包）\n2.包含免死手续费支出。（自动扣除）\n3.包含福利包金额支出。（自动扣除）\n4.包含推荐代理奖励收益。（500元/个）\n5.包含所有旗下代理手续费收益。（2%提成)";
            }else{
                contentStr = @"1.包含群抢红包收益。（自动抢包）\n2.包含免死手续费支出。（自动扣除）\n3.包含福利包金额支出。（自动扣除）\n4.包含推荐代理奖励收益。（500元/个）";
            }
            
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(llbGap,40,CGRectGetWidth(view.frame) - 2*llbGap,0)];
            label.textAlignment =NSTextAlignmentLeft;
            label.font = [UIFont systemFontOfSize:14];
            label.textColor = RGB(29, 33, 41);
            label.numberOfLines = 0;
            label.text = contentStr;
            
            CGFloat labelHeight = [label sizeThatFits:CGSizeMake(label.frame.size.width, MAXFLOAT)].height;
            NSInteger count = (labelHeight) / label.font.lineHeight;
            float height = count * label.font.lineHeight + 20;
            CGRect frame = label.frame;
            frame.size.height = height;
            label.frame = frame;
            label;
        });
        [view addSubview:contentLb];
        CGRect frame = view.frame;
        frame.size.height += CGRectGetHeight(contentLb.frame);
        view.frame = frame;
        view;
    });
//    self.tableView.tableFooterView = self.tableFooterView;
//
}

-(void)showCodeView{
     [self changeCodeViewIsHide];
}

#pragma mark - - - 中间带有图标二维码生成
- (void)setupGenerate_Icon_QRCode {
    NSString *urlStr = [NSString stringWithFormat:@"http://www.koio4.cn/weiliao/api/frontBase/user/webLogin?phone=%@",self.userModel.phone];
    NSLog(@"%@",urlStr);
    
    _codeView_CodeIv.image = [SGQRCodeGenerateManager SG_generateWithLogoQRCodeData:urlStr logoImageName:@"img_registerIcon" logoScaleToSuperView:0.3];

}

-(void)createSectionView{
    
    _sectionView = ({
        float viewGap = 5;
        
        UIView *view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, 50)];
        view.backgroundColor = [UIColor whiteColor];
        
//        UIView *contentView = [[UIView alloc]initWithFrame:CGRectMake(viewGap, viewGap, kScreen_Width - 2*viewGap, 50 - 2*viewGap)];
//        contentView.layer.masksToBounds = YES;
//        contentView.layer.cornerRadius = 8;
//        contentView.layer.borderWidth = 0.5;
//        contentView.layer.borderColor = RGBJ(198).CGColor;
//        [view addSubview:contentView];
//
//        _leftBtn = ({
//            UIButton *clickBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
//            [clickBtn setTitle:@"日收益:0元" forState:UIControlStateNormal];
//            [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:14]];
////            [clickBtn setBackgroundColor:RGB(247, 213, 148)];
//            [clickBtn setBackgroundColor:[UIColor whiteColor]];
//
//            [clickBtn setTitleColor:RGBJ(108) forState:UIControlStateNormal];
//            clickBtn.tag = 0;
//            clickBtn.frame = CGRectMake(0, 0, contentView.frame.size.width/2, contentView.frame.size.height);
//            [clickBtn addTarget:self action:@selector(changeShowIncomeAction:) forControlEvents:UIControlEventTouchUpInside];
//            clickBtn;
//        });
//        [contentView addSubview:_leftBtn];
//
//        _rightBtn = ({
//            UIButton *clickBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
//            [clickBtn setTitle:@"月收益:0元" forState:UIControlStateNormal];
//            [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:14]];
//            [clickBtn setBackgroundColor:[UIColor whiteColor]];
//            [clickBtn setTitleColor:RGBJ(108) forState:UIControlStateNormal];
//            clickBtn.tag = 1;
//            clickBtn.frame = CGRectMake(contentView.frame.size.width/2, 0, contentView.frame.size.width/2, contentView.frame.size.height);
//            [clickBtn addTarget:self action:@selector(changeShowIncomeAction:) forControlEvents:UIControlEventTouchUpInside];
//            clickBtn;
//        });
//        [contentView addSubview:_rightBtn];
//
        UILabel *leftLinetitle = ({
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0,15,5,20)];
            label.textAlignment =NSTextAlignmentLeft;
            label.backgroundColor = main_btnColor;
            label;
        });
        [view addSubview:leftLinetitle];
        
        UILabel *title = ({
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(15,0,100,50)];
            label.textAlignment =NSTextAlignmentLeft;
            label.backgroundColor = [UIColor whiteColor];
            label.font = [UIFont systemFontOfSize:15];
            label.textColor = RGBJ(98);
            label.text = @"收益明细";
            label;
        });
        [view addSubview:title];
        
        UILabel *bottomLineLb = ({
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0,CGRectGetHeight(view.frame)-0.5,CGRectGetWidth(view.frame),0.5)];
            label.textAlignment =NSTextAlignmentLeft;
            label.backgroundColor = RGBJ(198);
            label;
        });
        [view addSubview:bottomLineLb];
        
        view;
    });

}

-(void)changeShowIncomeAction:(UIButton *)btn{
    return;//按钮变色去掉了
    switch (btn.tag) {
        case 0:
            {
                _leftBtn.backgroundColor =  RGB(247, 213, 148);
                _rightBtn.backgroundColor = [UIColor whiteColor];
            }
            break;
        case 1:
        {
            _leftBtn.backgroundColor =  [UIColor whiteColor];
            _rightBtn.backgroundColor = RGB(247, 213, 148);
        }
            break;
        default:
            break;
    }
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
    if ([self.userModel.proxy isEqualToString:@"2"] && indexPath.row == 0) {
        return 0;
    }
    return 60;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{

    return _sectionView.frame.size.height;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{

    return _sectionView;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    float cellHeight = 60;
    
    if ([self.userModel.proxy isEqualToString:@"2"] && indexPath.row == 0) {
        static NSString *CellIdentifier = @"Cell";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        // Configure the cell...
        if (cell == nil) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        }
        return cell;
    }
    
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
    ZCZProfitDetailsOneController *vc = [ZCZProfitDetailsOneController new];
    vc.selectedRow = indexPath.row;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - 数据流水
-(void)getListData:(NSInteger)status{
    WS(weakSelf)
    //类型objectTypeStr（0充值,1发红包,2抢包,21群主自动抢包,3抢红包处罚,4手续费,5福利,6群主支付抢包福利,7红包失效群主支付抢包手续费,8发包人获取踩雷玩家元,9积分兑换,10转账,11抢红包手续费,12红包退回,13普通会员晋升二级代理晋升费,14推荐人收取晋升费,41一级代理获取抢包手续费）
    [MyAPI AppPeopleIncomeGetAllGroupWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//        [weakSelf.tableView.mj_header endRefreshing];
//        [weakSelf.tableView.mj_footer endRefreshing];
        
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            ZCZAgencyCenterModel *model = [ZCZAgencyCenterModel mj_objectWithKeyValues:[dic objectForKey:obj_Paramter]];
            weakSelf.agencyCenterModel = model;
            //day = "0.0000";
            //dayType = "1,15,16,22,23,2,21,3,5,6,8,111,14,42";
            //group = "0.0000";
            //groupType = "1,15,16,22,23,2,21,3,5,6,8,111";
            //month = "0.0000";
            //monthType = "1,15,16,22,23,2,21,3,5,6,8,111,14,42";
            //proxyFeeIncome = "0.0000";
            //proxyFeeIncomeType = 42;
            //referee = "0.0000";
            //refereeType = 14;
            [weakSelf.leftBtn setTitle:[NSString stringWithFormat:@"日收益：%.2f",[model.day floatValue]] forState:UIControlStateNormal];
            [weakSelf.rightBtn setTitle:[NSString stringWithFormat:@"月收益：%.2f",[model.month floatValue]] forState:UIControlStateNormal];
            
            [weakSelf.dataSource replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@%.2f",weakSelf.dataSource[0],[model.group floatValue]]];
            
            [weakSelf.dataSource replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@%.2f",weakSelf.dataSource[1],[model.referee floatValue]]];
            
             [weakSelf.dataSource replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@%.2f",weakSelf.dataSource[2],[model.proxyFeeIncome floatValue]]];
            
            [weakSelf.tableView reloadData];
        }else{
            [MBProgressHUD showError:message];
        }
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}
#pragma mark - 获取代理收益
-(void)getProfitData{
    WS(weakSelf)
    [MyAPI AppGetProfitWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSDictionary * obj = dic[@"obj"];
            float dayp = [obj[@"day"] floatValue];
            float monthp = [obj[@"month"] floatValue];
            weakSelf.dayProfit.text = [NSString stringWithFormat:@"日收益：%0.2f",dayp];
            weakSelf.monthProfit.text = [NSString stringWithFormat:@"月收益：%0.2f",monthp];
            
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        
    }];
}

@end
