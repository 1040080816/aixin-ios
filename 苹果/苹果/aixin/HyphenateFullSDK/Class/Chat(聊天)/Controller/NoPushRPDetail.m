
//
//  NoPushRPDetail.m
//  hongbao
//
//  Created by luoping on 2017/3/20.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "NoPushRPDetail.h"
#import "RPHeadCell1.h"
#import "RPDetailCell.h"
#import "RPDetail1Cell.h"
#import "AllCell.h"
#import "MyAPI.h"
#import "HBFilterModel.h"
#import "RPHeadCell.h"
@interface NoPushRPDetail ()<UITableViewDelegate,UITableViewDataSource>
@property(nonatomic,strong)UITableView *tableView;
@property (nonatomic,strong)NSArray *dataArray;
@property (nonatomic,strong)UIImageView *tableHeadView;
@end

@implementation NoPushRPDetail
-(NSArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray = [NSArray array];
    }
    return _dataArray;
}
-(UITableView *)tableView{
    if (nil == _tableView){
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, SCREEN_NavigationBarHeight, self.view.width, self.view.height-SCREEN_NavigationBarHeight) style:UITableViewStylePlain];
        if (@available(iOS 11.0, *)) {
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        }
        _tableView.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:242.0/255];
    }
    return _tableView;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.modalPresentationStyle = UIModalPresentationFullScreen;
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.view.backgroundColor = [UIColor whiteColor];
    [self config];
   
}
-(void)config{
    
    self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageNamed:@"矩形-lp"]];
    UIImageView *view1 = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, SCREEN_NavigationBarHeight)];
    view1.image = [UIImage imageNamed:@"矩形-lp"];
    [self.view addSubview:view1];
    UIButton *btn1 = [[UIButton alloc]init];
    [btn1 setImage:[UIImage imageNamed:@"back"] forState:UIControlStateNormal];
    [btn1 addTarget:self action:@selector(back1) forControlEvents:UIControlEventTouchUpInside];
    
    [view1 addSubview:btn1];
    btn1.userInteractionEnabled = YES;
    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(view1).offset(5);
        make.top.equalTo(view1).offset(SCREEN_StatuBarHeight + 2.0f);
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
        make.width.mas_equalTo(50);
        make.centerY.equalTo(btn1.mas_centerY);
    }];
    UIButton *btn2 = [[UIButton alloc]init];
    
    [btn2 addTarget:self action:@selector(back1) forControlEvents:UIControlEventTouchUpInside];
    view1.userInteractionEnabled = YES;
    [view1 addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(view1);
        make.height.mas_equalTo(SCREEN_NavigationBarHeight);
        make.width.mas_equalTo(100);
    }];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerNib:[UINib nibWithNibName:@"RPHeadCell1" bundle:nil] forCellReuseIdentifier:@"RPheadCell1"];
    [self.tableView registerNib:[UINib nibWithNibName:@"RPHeadCell" bundle:nil] forCellReuseIdentifier:@"RPheadCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"RPDetail1Cell" bundle:nil] forCellReuseIdentifier:@"RPDetail1Cell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"RPDetailCell" bundle:nil] forCellReuseIdentifier:@"RPDetailCell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"AllCell" bundle:nil] forCellReuseIdentifier:@"allcell"];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.tableView];
    self.tableHeadView = [[UIImageView alloc]initWithFrame:CGRectMake(0, SCREEN_NavigationBarHeight, SWidth, 0)];
    self.tableHeadView .image = [UIImage imageNamed:@"矩形-lp"];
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
     if (![self.mark isEqualToString:@"0"]) {
         return 2;
     }else{
         return 3;
     }
   
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    CGFloat width = CGRectGetWidth(tableView.bounds);
    if (indexPath.row == 0) {
         if (![self.mark isEqualToString:@"0"]) {
            return [RPHeadCell1 cw_heightForWidth:width];
         }else{
            return [RPHeadCell cw_heightForWidth:width];
         }
    }else if (indexPath.row == 1){
        return [AllCell cw_rowHeightForWidth:width];
    }else {
        return [RPDetail1Cell cw_rowHeightForWidth:width];
    }
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == 0) {
        if (![self.mark isEqualToString:@"0"]) {
            RPHeadCell1 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"RPheadCell1" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[RPHeadCell1 alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RPheadCell1"];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            
            cell.userName.text = [NSString stringWithFormat:@"%@",self.name];
            NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,self.iconImage]];
            [cell.iconImg sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            if ([MyTool JudgeIsEmpty:self.msg]) {
                cell.msg.text = @"恭喜发财，大吉大利";
            }else{
                cell.msg.text = self.msg;
            }
           
            return  cell;
        }else{
            RPHeadCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"RPheadCell" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[RPHeadCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RPheadCell"];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.userName.text = [NSString stringWithFormat:@"%@",self.name];
            //红包金额
            float money = self.money.floatValue;
            NSString *strOfMoney = [NSString stringWithFormat:@"%.2f%@",money,moneyStr_normal];
            NSMutableAttributedString *str = [[NSMutableAttributedString alloc] initWithString:strOfMoney];
            NSRange range = [strOfMoney rangeOfString:moneyStr_normal];
            [str addAttribute:NSFontAttributeName value:[UIFont fontWithName:@"Arial" size:15.0 * MIN(MAX(SCREEN_WIDTH / 375.0f, 0.85f), 1.3f)] range:range];
            [str addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithRed:76/255.0 green:76/255.0 blue:76/255.0 alpha:1.0] range:range];
            cell.money.attributedText = str;
            if ([MyTool JudgeIsEmpty:self.msg]) {
                cell.msg.text = @"恭喜发财，大吉大利";
            }else{
                cell.msg.text = self.msg;
            }
            NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,self.iconImage]];
            [cell.iconImg sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            
            return cell;
        }
       


    }else if (indexPath.row == 1){
        AllCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"allcell" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[AllCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"allcell"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        if (![self.mark isEqualToString:@"0"]) {
            cell.label1.text = @"1个红包,等待领取";
        }else{
            float money1 = self.money.floatValue;
            NSString *strOfMoney = [NSString stringWithFormat:@"1个红包共%.2f",money1];
            cell.label1.text = strOfMoney;
        }
        
        return  cell;
        
    }else{
        RPDetail1Cell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"RPDetail1Cell" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[RPDetail1Cell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"RPDetail1Cell"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        float money = self.money.floatValue;
        cell.money.text = [NSString stringWithFormat:@"%.2f",money];
        cell.name.text = self.otherName;
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:self.timeString.doubleValue/1000.0];
        NSDateFormatter *formatter = [[NSDateFormatter alloc]init];
        formatter.dateFormat = @"HH:mm";
        NSString *dateStr = [formatter stringFromDate:date];
        cell.time.text = dateStr;
        NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,self.iconImage1]];
        [cell.iconImag sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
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
