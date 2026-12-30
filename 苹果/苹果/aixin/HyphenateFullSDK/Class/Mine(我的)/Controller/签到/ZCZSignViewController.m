//
//  ZCZSignViewController.m
//  hongbao
//
//  Created by admin on 2017/12/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZSignViewController.h"
#import "GFCalendar.h"
#import "ZCZSignDayModel.h"

@interface ZCZSignViewController ()

@property (nonatomic,strong) UILabel *creditLb;

@property (nonatomic,strong) UIButton *creditExchangeBtn;

@property (nonatomic,strong) UILabel *signShowLb;

@property (nonatomic,strong) UIButton *signBtn;

@property (nonatomic,strong) UILabel *signPromptLb;

@property (nonatomic,strong) NSString *todayCredit;

@property (nonatomic,strong) GFCalendarView *calendar;

@end

@implementation ZCZSignViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"签到";
  
    self.userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
    
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self setupCalendar:0]; //  配置 Calendar
    
    [self getOnlyStrWithParentCode:@"CREDIT" AndItemCode:@"SIGN_CREDIT"];
    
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
            NSString *returnStr = [NSString stringWithFormat:@"%@",[dic objectForKey:obj_Paramter]];
            NSLog(@"%@",returnStr);
            weakSelf.todayCredit = returnStr;
            
            NSDate *date = [NSDate date];
            NSDateFormatter *dateformatter = [[NSDateFormatter alloc] init];
            [dateformatter setDateFormat:@"YYYY-MM"];
            NSString *date1 = [dateformatter stringFromDate:date];
            
            [weakSelf signSearchWithTime:date1];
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


- (void)setupCalendar:(BOOL)status{
    //是否需要绘制头部样式 （0：需要 1：不需要）
    
    [_calendar removeFromSuperview];
    CGFloat width =  kScreen_Width - 20.0;
    CGFloat weekLineHight = 0.85 * (width / 7.0);
    CGFloat monthHeight = 6 * weekLineHight;
    // 星期头部栏高度
    CGFloat weekHeaderHeight = 0.6 * weekLineHight;
    // calendar 头部栏高度
    CGFloat calendarHeaderHeight = 0.8 * weekLineHight;
    // 最后得到整个 calender 控件的高度
    CGFloat height = calendarHeaderHeight + weekHeaderHeight + monthHeight;
    
    CGPoint origin = CGPointMake(10.0, kScreen_Height - height - 10);
    
    //当得知日历长度时，再来设置头部
    if (status == 0) {
        [self setupTopView:kScreen_Height - origin.y];
    }
    
    _calendar = [[GFCalendarView alloc] initWithFrameOrigin:origin width:width];
    //    calendar.calendarBasicColor = [UIColor cyanColor]; // 更改颜色
    
    // 点击某一天的回调
    _calendar.didSelectDayHandler = ^(NSInteger year, NSInteger month, NSInteger day) {
        
       NSString *str = [NSString stringWithFormat:@"%ld年%ld月%ld日", year, month, day];
        NSLog(@"---------%@",str);
        
    };
    
    [self.view addSubview:_calendar];
    
}

#pragma mark - 设置头部样式
-(void)setupTopView:(float)height{
    UIView *topView = [[UIView alloc]initWithFrame:CGRectMake(0, 64, kScreen_Width, height-64-5)];
    topView.backgroundColor = [UIColor blackColor];
    [self.view addSubview:topView];
    UIImageView *indexIV = ({
        UIImageView *imageView = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, topView.frame.size.width, topView.frame.size.height)];
        [imageView setImage:[UIImage imageNamed:@"topBgView"]];
        [imageView setContentMode:UIViewContentModeScaleAspectFill];
        imageView.clipsToBounds = YES;
        imageView;
    });
    [topView addSubview:indexIV];
    
    UILabel *creditLb = ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(15,15,100,20)];
        label.textAlignment =NSTextAlignmentLeft;
        label.font = [UIFont systemFontOfSize:15];
        label.textColor = [UIColor whiteColor];
        label.text = @"0积分";
        label;
    });
    [topView addSubview:creditLb];
    _creditLb = creditLb;
    
  
    
    self.creditLb.text = [NSString stringWithFormat:@"%@积分",self.userModel.credit];
    
    float contentHeight = topView.frame.size.height - 90;
    float contentWidth = contentHeight;
    UIView *contentView = [[UIView alloc]initWithFrame:CGRectMake(topView.frame.size.width/2-contentWidth/2, 50, contentWidth, contentHeight)];
    contentView.backgroundColor = RGB(243, 55, 185);
    contentView.layer.masksToBounds = YES;
    contentView.layer.cornerRadius = contentView.frame.size.height/2;
    [topView addSubview:contentView];
    
    float gap = 6;
    UIView *contentView_center = [[UIView alloc]initWithFrame:CGRectMake(gap, gap, contentWidth-gap*2, contentHeight-gap*2)];
    contentView_center.backgroundColor = [UIColor whiteColor];
    contentView_center.layer.masksToBounds = YES;
    contentView_center.layer.cornerRadius = contentView_center.frame.size.height/2;
    [contentView addSubview:contentView_center];
    
    float gap_content = 6;
    UIView *contentView_center_content = [[UIView alloc]initWithFrame:CGRectMake(gap_content, gap_content, contentView_center.frame.size.width-gap_content*2, contentView_center.frame.size.height-gap_content*2)];
    contentView_center_content.backgroundColor = [UIColor whiteColor];
    contentView_center_content.layer.masksToBounds = YES;
    contentView_center_content.layer.cornerRadius = contentView_center_content.frame.size.height/2;
    contentView_center_content.layer.borderWidth = 1;
    contentView_center_content.layer.borderColor = RGB(246, 103, 208).CGColor;
    [contentView_center addSubview:contentView_center_content];
    
    UILabel *lineLb =({
        UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(5, contentView_center_content.frame.size.height/2-0.5, contentView_center_content.frame.size.width - 10, 1)];
        lineLabel.backgroundColor = RGBJ(234);
        lineLabel;
    });
    [contentView_center_content addSubview:lineLb];
    
    _signBtn = ({
        UIButton *clickBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        clickBtn.frame = CGRectMake(10, contentView_center_content.frame.size.height/2-30, contentView_center_content.frame.size.width - 20, 25);
        [clickBtn setTitle:@"签到" forState:UIControlStateNormal];
        [clickBtn setTitle:@"已签到" forState:UIControlStateSelected];
        clickBtn.selected = NO;
        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:20]];
        [clickBtn setBackgroundColor:[UIColor clearColor]];
        [clickBtn setTitleColor:RGB(232, 0, 125) forState:UIControlStateNormal];
        [clickBtn setTitleColor:RGBJ(137) forState:UIControlStateSelected];
        [clickBtn addTarget:self action:@selector(everydaySignAction:) forControlEvents:UIControlEventTouchUpInside];
        clickBtn;
    });
    [contentView_center_content addSubview:_signBtn];
    
    _signShowLb = ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(10, contentView_center_content.frame.size.height/2+7, contentView_center_content.frame.size.width - 20, 32)];
        label.numberOfLines = 2;
        label.textAlignment =NSTextAlignmentCenter;
        label.font = [UIFont systemFontOfSize:13];
        label.textColor = RGB(232, 0, 125);
        label.text = @"连续签到0天";
        label;
    });
    [contentView_center_content addSubview:_signShowLb];
    
    _signPromptLb = ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(10,contentView.frame.origin.y + contentView.frame.size.height +10, topView.frame.size.width - 20, 25)];
        label.textAlignment =NSTextAlignmentCenter;
        label.font = [UIFont systemFontOfSize:14];
        label.textColor = [UIColor whiteColor];
        label.text = @"今日未签到，签到获得15积分";
        label;
    });
    [topView addSubview:_signPromptLb];
    
}


#pragma mark - 每日签到
-(void)everydaySignAction:(UIButton *)btn{
    WS(weakSelf)
    [MyAPI AppSignWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        
        if ([result isEqualToString:@"0"]){
            
//            msg = "\U6210\U529f";
//            obj = 1;
//            result = 0;
            
            //刷新签到后要改变的数据
            NSString *dayStr = [NSString stringWithFormat:@"%@",[dic objectForKey:@"obj"]];
            
            
            weakSelf.signBtn.selected = YES;
             weakSelf.signShowLb.text = [NSString stringWithFormat:@"连续签到%@天",dayStr];
            weakSelf.signPromptLb.text = [NSString stringWithFormat:@"今日已签到，签到获得%@积分",weakSelf.todayCredit];

            
            
            //修改总积分和本地数据中的积分
            ZCZUserModel *model = weakSelf.userModel;
            model.credit = [NSString stringWithFormat:@"%ld",[model.credit  integerValue] + [weakSelf.todayCredit integerValue]];
            weakSelf.userModel = model;
            [MyTool saveUserModel:model];
            
            weakSelf.creditLb.text = [NSString stringWithFormat:@"%@积分",weakSelf.userModel.credit];
            

            //刷新下面的日历
            [weakSelf setupCalendar:1];
        }else{
            btn.selected = YES;
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showSuccess:@"获取失败，请稍后重试" toView:self.view];
    }];
}

#pragma mark - 签到查询(time:yy-MMMM)
-(void)signSearchWithTime:(NSString *)time{
    WS(weakSelf)

    [MyAPI AppSignSearchWithTime:time WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSArray <ZCZSignDayModel *>*arr = [ZCZSignDayModel mj_objectArrayWithKeyValuesArray:[dic objectForKey:obj_Paramter]];
            weakSelf.signBtn.selected = NO;
            weakSelf.signPromptLb.text = [NSString stringWithFormat:@"今日未签到，签到可获得%@积分",weakSelf.todayCredit];
            weakSelf.signShowLb.text = [NSString stringWithFormat:@"连续签到%@天",@"0"];

            
            if ([MyTool isObjectNULL:arr] || arr.count==0) {
                
            }else{
                    ZCZSignDayModel *model = [ZCZSignDayModel mj_objectWithKeyValues:arr[0]];
                
                    if (![MyTool compareCurrentTime:model.createTime]) {
                        weakSelf.signBtn.selected = YES;
                        weakSelf.signPromptLb.text = [NSString stringWithFormat:@"今日已签到，签到获得%@积分",weakSelf.todayCredit];
                       weakSelf.signShowLb.text = [NSString stringWithFormat:@"连续签到%@天",model.seriesCount];
                    }
            }
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showSuccess:@"获取失败，请稍后重试" toView:self.view];
    }];
}

-(void)enterCreditExchangeActin{
    [self showHint:@"暂未开通"];
}

@end
