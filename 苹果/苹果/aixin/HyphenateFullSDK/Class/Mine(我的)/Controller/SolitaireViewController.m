//
//  SolitaireViewController.m
//  hongbao
//
//  Created by luoping on 2017/4/10.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "SolitaireViewController.h"
#import "MyAPI.h"
#import "MineViewController.h"
#import "AppDelegate.h"
#import "ZCZWelfareModel.h"
#import "ZCZWelfareCell.h"

#define NUM @"0123456789"
#define ALPHA @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
#define ALPHANUM @“ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"


typedef enum {
    PR_type_max,
    PR_type_min
}PR_type;

@interface SolitaireViewController ()<UITextFieldDelegate,UITableViewDelegate,UITableViewDataSource>


@property (nonatomic,strong) NSMutableArray<ZCZWelfareModel *> *dataSource;
@property (nonatomic,strong) NSMutableArray *welfareArr;

@property (nonatomic,strong) NSMutableArray *dataSourceImage;
@property (nonatomic,assign) NSInteger pageIndex;

/**是否有福利
 *1:有 2：无
 */
@property (nonatomic,strong) NSString *isWelfare;

@property (nonatomic,assign) NSInteger PR_status;

@end

@implementation SolitaireViewController

- (IBAction)setPRStatusAction:(UIButton *)sender {
    [self changePRStatus:sender.tag];
}

-(void)changePRStatus:(NSUInteger)status{
    if (status == 0) {
        _PR_status = PR_type_max;
        [_PRMaxIV setHighlighted:YES];
         [_PRMinIV setHighlighted:NO];
    }else{
        _PR_status = PR_type_min;
        [_PRMaxIV setHighlighted:NO];
        [_PRMinIV setHighlighted:YES];
    }
}


- (IBAction)choiceIsWelfareAction:(UISwitch *)sender {
    if (sender.on) {
        _isWelfare = @"1";
    }else{
       _isWelfare = @"2";
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _welfareArr = [NSMutableArray array];
    _isWelfare = @"1";
    
    if ([MyTool isObjectNULL:_homeListModel]) {
        if ([_type isEqualToString:@"1"]) {
            self.navigationItem.title = @"接龙房间";
            [_feilv setHidden:YES];
            [_beiLvLb setHidden:YES];
            [_punishmentRankView setHidden:NO];
            [self changePRStatus:0];
        }else{
            self.navigationItem.title = @"踩雷房间";
            [_feilv setHidden:NO];
            [_beiLvLb setHidden:NO];
            [_punishmentRankView setHidden:YES];
        }
    }else{
          self.navigationItem.title = @"玩法设置";
        _type = _homeListModel.type;
        if ([_homeListModel.type isEqualToString:@"1"]) {
          
            [_feilv setHidden:YES];
            [_beiLvLb setHidden:YES];
            [_punishmentRankView setHidden:NO];
            [self changePRStatus:0];
        }else{
            [_feilv setHidden:NO];
            [_beiLvLb setHidden:NO];
            [_punishmentRankView setHidden:YES];
        }
        //赋值
        [self initAllValue];
        [self.createRoomBtn setTitle:@"修改" forState:UIControlStateNormal];
    }
    [self configUI];
}

-(void)configUI{
    
    self.createRoomBtn.layer.cornerRadius = 10;
    self.createRoomBtn.layer.masksToBounds = YES;
//    if (![MyTool JudgeIsEmpty:self.roomCardNumString]) {
//        self.roomCardNum.text = self.roomCardNumString;
//    }
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(endEdit)];
    [self.view addGestureRecognizer:tap];

    self.scrollView.contentSize = CGSizeMake(SWidth, SHeight);
    self.roomName.font = [MyTool FONT:16];
    self.redPackageNum.font = [MyTool FONT:16];
    self.money.font = [MyTool FONT:16];
    self.redPackageNum.font = [MyTool FONT:16];
    self.feilv.font = [MyTool FONT:16];
//    self.roomCardNum.font = [MyTool FONT:16];
//    self.roomPd.font = [MyTool FONT:16];
//    self.pushNum.font = [MyTool FONT:16];
    self.createRoomBtn.titleLabel.font = [MyTool FONT:16];
    
    _dataSource = [NSMutableArray array];
    
    [self initTableViewUI];
    
    _pageIndex = 1;
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];

    
    [self getOnlyStrWithParentCode:@"WELFARE" AndItemCode:nil];
}


#pragma mark - 玩法设置中---初始化页面
-(void)initAllValue{
//    amount = 2;
//    createTime = "2017-12-21 10:11:14";
//    huanxinGroupId = 36096048168961;
//    id = 99;
//    inviteCode = "";
//    isWelfare = 1;
//    money = 10;
//    name = "\U9aa8\U7070\U76d2";
//    notice = "";
//    odds = 1;
//    punishType = 1;
//    roomUrl = "/uploadFile/avatar/[2017-12-20-09-51-56]_0.9244483443914274.png";
//    status = 0;
//    type = 1;
//    userId = 43;
//    userName = "\U4f1a\U54586068";
//    welfareType = "baozi,yifen";
    
    if ([_homeListModel.type isEqualToString:@"1"]) {//接龙
//        if ([_homeListModel.punishType isEqualToString:@"0"]) {
//            [self changePRStatus:0];
//        }else{
//             [self changePRStatus:1];
//        }
        [self changePRStatus:1];
    }else{
        _feilv.text = _homeListModel.odds;
    }

    _roomName.text = _homeListModel.name;
    _redPackageNum.text = _homeListModel.amount;
//    _money.text = _homeListModel.money;

    
    _welfareArr = [NSMutableArray arrayWithArray:[_homeListModel.welfareType componentsSeparatedByString:@","]];
    
    [_tableView reloadData];
    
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
    return 35;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    ZCZWelfareModel *model  = [ZCZWelfareModel mj_objectWithKeyValues:_dataSource[indexPath.row]];
    static NSString *CellIdentifier = @"ZCZWelfareCell";
    ZCZWelfareCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle] loadNibNamed:CellIdentifier owner:self options:nil]firstObject];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    cell.indexPath = indexPath;
    
    [cell changeBtnStateWithWelfareType:_homeListModel.welfareType];
    
    cell.cellDetailLb.text = [NSString stringWithFormat:@"%@(%@)",model.itemName,model.remartk];


    
    WS(weakSelf)
    cell.welfareCellBlock_changeWelfareAction = ^(NSIndexPath *indexPath, BOOL isSelected) {
        ZCZWelfareModel *model  = [ZCZWelfareModel mj_objectWithKeyValues:weakSelf.dataSource[indexPath.row]];
        //shunzi,baozi,yifen
        if (isSelected) {
            if ([model.itemCode isEqualToString:@"WELFARE_SHUN_ZI"]) {
                [weakSelf.welfareArr addObject:@"shunzi"];
            }else if ([model.itemCode isEqualToString:@"WELFARE_BAO_ZI"]){
                [weakSelf.welfareArr addObject:@"baozi"];
            }else if ([model.itemCode isEqualToString:@"WELFARE_YI_FEN"]){
                [weakSelf.welfareArr addObject:@"yifen"];
            }
        }else{
            if ([model.itemCode isEqualToString:@"WELFARE_SHUN_ZI"]) {
                [weakSelf.welfareArr removeObject:@"shunzi"];
            }else if ([model.itemCode isEqualToString:@"WELFARE_BAO_ZI"]){
                [weakSelf.welfareArr removeObject:@"baozi"];
            }else if ([model.itemCode isEqualToString:@"WELFARE_YI_FEN"]){
                [weakSelf.welfareArr removeObject:@"yifen"];
            }
        }
    };
    return cell;
}


-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}

//结束编辑
-(void)endEdit{
    [self.view endEditing:YES];
    //开始动画
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
    
    self.scrollView.contentSize = CGSizeMake(SWidth,SHeight-64);
     [self.scrollView setContentOffset:CGPointMake(0,-64) animated:YES];
    //动画结束
    [UIView commitAnimations];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}

#pragma mark - 创建房间/修改房间
- (IBAction)creatRoomClick:(UIButton *)sender {
    float redPackageNum1 = self.redPackageNum.text.floatValue;//红包个数
    float redPackageMoeny = self.money.text.floatValue;//红包金额
//    float redPackagePushNum = self.pushNum.text.floatValue;//红包惩罚名次
    float realMoney = (1-self.feilv.text.floatValue/100)*redPackageMoeny;
//    float xx = realMoney / redPackageNum1;
    
    if ([MyTool JudgeIsEmpty:self.roomName.text]) {
        [MBProgressHUD showError:@"请输入房间名称"];
        
    }else if ([MyTool JudgeIsEmpty:self.redPackageNum.text]) {
        [MBProgressHUD showError:@"请输入红包个数"];
    }else if ([MyTool JudgeIsEmpty:self.money.text]) {
        [MBProgressHUD showError:@"请输入红包金额"];
    }
    if ([_type isEqualToString:@"0"]) {
        if ([MyTool JudgeIsEmpty:self.feilv.text]) {
            [MBProgressHUD showError:@"请输入费率"];
        }
    }
   

    if (realMoney / redPackageNum1 < 0.00999999977){
    
        [MBProgressHUD showError:@"单个红包金额不能小于0.01"];
    }

    if ([MyTool isContainsTwoEmoji:self.roomName.text]) {
        [MBProgressHUD showError:@"房间名称不合法，请重新输入"];
    }
    if (redPackageNum1 <= 1) {
        [MBProgressHUD showError:@"红包最小个数为2"];
    }else{
        float f1 = self.feilv.text.floatValue/100;
        float f2 = self.money.text.floatValue;
        float f3 = f1*f2;
        NSString *puishmentMoney = [NSString stringWithFormat:@"%.2f",f3];
        [self showHudInView:self.view hint:@"正在加载"];
        NSString * welfareType = nil;
        
        
        
        for (int i = 0; i<_welfareArr.count; i++) {
            if (i==0) {
                welfareType = [NSString stringWithFormat:@"%@",_welfareArr[i]];
            }else{
                welfareType = [NSString stringWithFormat:@"%@,%@",welfareType,_welfareArr[i]];
            }
        }
        if (![MyTool isObjectNULL:_homeListModel]) {
            __weak typeof(self) weakself = self;
            [MyAPI AppChangeRoomWithName:self.roomName.text WithbagAmount:self.redPackageNum.text WithMoney:self.money.text  WithPunishmentMoney:self.feilv.text WithIsWelfare:_isWelfare WithHomeType:_type WithWelfareType:welfareType withPunishType:_PR_status withHuanxinGroupId:_homeListModel.huanxinGroupId  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                [self hideHud];
                NSDictionary *dic = (NSDictionary *)json;
                NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
                NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
                NSLog(@"---------%@",dic);
                if ([result isEqualToString:@"0"]){
                    ZCZHomeListModel *model = [ZCZHomeListModel mj_objectWithKeyValues:[dic objectForKey:obj_Paramter]];
                    [MyTool saveHomeMsg:model AndHomeId:model.huanxinGroupId];
                    [weakself.navigationController popViewControllerAnimated:YES];
                }else{
                    [weakself hideHud];
                    [MBProgressHUD showError:message];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                [weakself hideHud];
                [MBProgressHUD showError:@"连接超时"];
            }];
        }else{
            __weak typeof(self) weakself = self;
            [MyAPI AppCreateRoomWithName:self.roomName.text WithbagAmount:self.redPackageNum.text WithMoney:self.money.text  WithPunishmentMoney:self.feilv.text WithIsWelfare:_isWelfare WithHomeType:_type WithWelfareType:welfareType withPunishType:_PR_status WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
                [self hideHud];
                NSDictionary *dic = (NSDictionary *)json;
                NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
                NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
                NSLog(@"---------%@",dic);
                if ([result isEqualToString:@"0"]){
                 
                    [[NSNotificationCenter defaultCenter]postNotificationName:@"NewRoom" object:nil];
                    [weakself.navigationController popToRootViewControllerAnimated:NO];
                }else{
                    [weakself hideHud];
                    [MBProgressHUD showError:message];
                }
            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
                [weakself hideHud];
                [MBProgressHUD showError:@"连接超时"];
            }];
        }
    }
}
-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
    self.scrollView.contentSize = CGSizeMake(SWidth,SHeight-64);
    [self.scrollView setContentOffset:CGPointMake(0,-64) animated:YES];
    //动画结束
    [UIView commitAnimations];
    return  YES;
}
-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string  {
    
    if (textField == self.money) {
        if (textField.text.length > 7) {
            return range.location < 8;
        }else{
            BOOL isHaveDian = YES;
            if ([textField.text rangeOfString:@"."].location==NSNotFound) {
                isHaveDian=NO;
            }
            if ([string length]>0){
                unichar single=[string characterAtIndex:0];//当前输入的字符13
                if ((single >='0' && single<='9') || single=='.')//数据格式正确
                {
                    //首字母不能为小数点
                    if([textField.text length]==0){
                        if(single == '.'){
                            NSLog(@"手指母为点");
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            textField.text = @"0.";
                            return NO;
                            
                        }
                    }
                    if([textField.text length]==1 && [textField.text isEqualToString:@"0"]){
                        if(single != '.'){
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            return NO;
                            
                        }
                    }
                    if (single=='.')
                    {
                        if(!isHaveDian)//text中还没有小数点
                        {
                            isHaveDian=YES;
                            return YES;
                        }else
                        {
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            return NO;
                        }
                    }
                    else
                    {
                        if (isHaveDian)//存在小数点
                        {
                            //判断小数点的位数
                            NSRange ran=[textField.text rangeOfString:@"."];
                            NSInteger tt=range.location-ran.location;
                            if (tt <= 2){
                                return YES;
                            }else{
                                return NO;
                            }
                        }
                        else
                        {
                            return YES;
                        }
                    }
                }else{//输入的数据格式不正确
                    [textField.text stringByReplacingCharactersInRange:range withString:@""];
                    return NO;
                }
            }
            else
            {
                return YES;
            }
        }
        
    } else{
        return YES;
    }
    
}
- (void)textFieldDidBeginEditing:(UITextField *)textField
{
   
    self.scrollView.contentSize = CGSizeMake(SWidth,SHeight +216);//原始滑动距离增加键盘高度
    CGPoint pt = [textField convertPoint:CGPointMake(0, 0) toView:self.scrollView];//把当前的textField的坐标映射到scrollview上
    if(self.scrollView.contentOffset.y-pt.y+64<=20 && textField != self.roomName)//判断最上面不要去滚动
        [self.scrollView setContentOffset:CGPointMake(0, pt.y-64-20) animated:YES];
    
    
}




#pragma mark - 查询特定的数据
-(NSString *)getOnlyStrWithParentCode:(NSString *)parentCode AndItemCode:(NSString *)itemCode{
    [self showHudInView:self.view hint:nil];
    WS(weakSelf)
    [MyAPI AppGetOnlyOneDicWithParentCode:parentCode WithItemCode:itemCode DataSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            weakSelf.dataSource = [ZCZWelfareModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
            
            [weakSelf.tableView reloadData];
        }else{
            //            return @"";
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showSuccess:@"请求失败,请稍后重试"];
        [weakSelf hideHud];
    }];
    return nil;
}



@end
