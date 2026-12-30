//
//  ZCZPlatformNoticDetailController.m
//  hongbao
//
//  Created by admin on 2018/1/10.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZPlatformNoticDetailController.h"
#import "NSString+Size.h"

@interface ZCZPlatformNoticDetailController ()

@end

@implementation ZCZPlatformNoticDetailController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"平台公告";
    if ([_platformNoticeModel.status isEqualToString:@"0"]) {
            [self getListData];
    }
    _contentScrollView = [UIScrollView new];
    _contentScrollView.bounces = NO;
    self.contentScrollView.frame = CGRectMake(0, 0, kScreen_Width, kScreen_Height);
    self.contentScrollView.backgroundColor = main_BGColor;
    self.contentScrollView.contentSize = CGSizeMake(kScreen_Width,0);
    [self.view addSubview:_contentScrollView];
    
    [self createUI];
    
}

-(void)createUI{
    
    float border = 15;
    
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0,10,CGRectGetWidth(self.contentScrollView.frame),0)];
    bgView.backgroundColor = [UIColor whiteColor];
    [self.contentScrollView addSubview:bgView];
    
    UILabel *timeLb = ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(border,0,CGRectGetWidth(bgView.frame)-2*border,40)];
        label.textAlignment =NSTextAlignmentLeft;
        label.font = [UIFont systemFontOfSize:14];
        label.numberOfLines = 0;
        label.textColor = [UIColor blackColor];
        label.text = _platformNoticeModel.createTime;
        label.backgroundColor = [UIColor whiteColor];
        label;
    });
    [bgView addSubview:timeLb];
    
    UILabel *contentLb = ({
        UILabel *label = [[UILabel alloc]init];
        label.textAlignment =NSTextAlignmentLeft;
        label.font = [UIFont systemFontOfSize:14];
        label.textColor = RGBJ(113);
        label.numberOfLines = 0;
         label.backgroundColor = [UIColor whiteColor];
        label.text = _platformNoticeModel.content;
        
        CGFloat f = label.text.length>0 ?[label.text heightWithFont:[UIFont systemFontOfSize:14.0f] constrainedToWidth:CGRectGetWidth(bgView.frame)-2*border] : 0 ;
        label.frame = CGRectMake(border,CGRectGetMaxY(timeLb.frame),CGRectGetWidth(bgView.frame)-2*border,f + 20);
        
        label;
    });
    [bgView addSubview:contentLb];
    
    CGRect frame = bgView.frame;
    frame.size.height = CGRectGetHeight(timeLb.frame) + CGRectGetHeight(contentLb.frame);
    bgView.frame = frame;
    
    self.contentScrollView.contentSize = CGSizeMake(CGRectGetWidth(self.contentScrollView.frame),CGRectGetHeight(bgView.frame));
}

#pragma mark - 当未读时访问
-(void)getListData{
    WS(weakSelf)
    [MyAPI AppPlatformNoticeUnReadWithNoticeInfoId:_platformNoticeModel.id WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            weakSelf.platformNoticeModel.status = @"1";
            [MyTool savePlatformNoticeMsg:weakSelf.platformNoticeModel AndPlatformNoticeId:weakSelf.platformNoticeModel.id];
            
            [[NSNotificationCenter defaultCenter] postNotificationName:@"setupUntreatedApplyCount" object:nil];
        }else{
            [MBProgressHUD showError:message];
        }
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [KVNProgress dismiss];
        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}
@end
