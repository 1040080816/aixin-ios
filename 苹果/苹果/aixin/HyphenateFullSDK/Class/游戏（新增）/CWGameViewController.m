//
//  CWGameViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/18.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWGameViewController.h"
#import "VMarqueeBar.h"
#import "CWPHBViewController.h"
#import "GameDetailViewController.h"
#import "CWGZViewController.h"
#import "HW3DBannerView.h"
#import "VMarqueeBar.h"
#import "CWKEFUViewController.h"

@interface CWGameViewController ()<UITableViewDelegate,UITableViewDataSource>
{

}
@property (nonatomic,strong) NSArray * banners;
@property (nonatomic,strong) HW3DBannerView * picView;
@property (nonatomic,strong) VMarqueeBar *  vMarqueeBarView;
@end

@implementation CWGameViewController

- (void)viewDidLoad {
    [super viewDidLoad];
        
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    [self createView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)getGGData
{
    [MyBaseAPI get:[NSString stringWithFormat:@"%@/api/frontBase/noticeInfo/bannerNotice",mainUrl_Base] params:nil header:@{@"token":[MyTool getToken]} success:^(NSURLSessionDataTask * _Nonnull operation, id  _Nonnull responseObject) {
        NSDictionary *dic = (NSDictionary *)responseObject;
        
        if ([dic[@"obj"] count]>0) {
            NSDictionary* dict=[dic[@"obj"] firstObject];
            
//            VMarqueeBar* marqueeBar = [VMarqueeBar marqueeBarWithFrame:CGRectMake(38, (SCREEN_WIDTH-20)/2+20, SCREEN_WIDTH-48, 27) title:dict[@"content"]];
//            marqueeBar.tintColor = DH_UIColorFromRGB(0xFF7500);
//            marqueeBar.backgroundColor = [UIColor clearColor];
//            [self.view addSubview:marqueeBar];
        }
    } failure:^(NSURLSessionDataTask * _Nonnull operation, NSError * _Nonnull error) {
//        [KVNProgress showErrorWithStatus:@"连接超时"];
    }];
}

-   (void)createView
{
    self.scrollView.mj_header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(getBannerData)];
    [self.scrollView.mj_header beginRefreshing];
    
    self.picView = [HW3DBannerView initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH-50,(SCREEN_WIDTH-50)*140/320.0) imageSpacing:10 imageWidth:SCREEN_WIDTH-50];
    _picView.initAlpha = 1; // 设置两边卡片的透明度
    _picView.imageRadius = 10; // 设置卡片圆角
    _picView.imageHeightPoor = 10; // 设置中间卡片与两边卡片的高度差
    _picView.placeHolderImage=[UIImage imageNamed:@"banner"];
    __weak typeof(self) weakSelf = self;
    self.picView.clickImageBlock = ^(NSInteger currentIndex) {
//        [self.navigationController pushViewController:[CWKEFUViewController new] animated:YES];
    };
    [self.bannerView addSubview:_picView];
    
    UIImageView* lbView=[[UIImageView alloc] initWithFrame:CGRectMake(13, 7, 14, 12)];
    lbView.image=[UIImage imageNamed:@"laba"];
    lbView.contentMode=UIViewContentModeScaleAspectFit;
    [self.gundongView addSubview:lbView];
    
    [MyAPI AppPlatformNoticeListDataWithPage:@"1" WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHObjectListModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            if (retmodel.retData) {
                DHObjectListModel * obj = retmodel.retData;
                NSDictionary* dict=[obj.list firstObject];
                
                self.vMarqueeBarView = [VMarqueeBar marqueeBarWithFrame:CGRectMake(40, 0, SCREEN_WIDTH-50, 27) title:dict[@"noticeContent"]];
                self.vMarqueeBarView.backgroundColor = [UIColor clearColor];
                self.vMarqueeBarView.tintColor = DH_UIColorFromRGB(0xff482d);
                [self.gundongView addSubview:self.vMarqueeBarView];
            }
        }
    } WithFailure:nil];
}

#pragma Mark - 新

- (IBAction)toolMethod:(UIControl *)sender {
    [SVProgressHUD showInfoWithStatus:@"功能暂未开放,敬请期待！"];
}
- (IBAction)joinGZMethod:(UIButton *)sender {
    if (sender.tag == 100) {
        [self.navigationController pushViewController:[CWGZViewController new] animated:YES];
    }else{
        [SVProgressHUD showInfoWithStatus:@"功能暂未开放,敬请期待！"];
    }
}

- (IBAction)joinMethod:(UIButton *)sender {
    if (sender.tag == 100) {
        GameDetailViewController * detailVC = [[GameDetailViewController alloc]init];
        detailVC.flag = 10;
        [self.navigationController pushViewController:detailVC animated:YES];
    }else{
        [SVProgressHUD showInfoWithStatus:@"功能暂未开放,敬请期待！"];
    }
}

-(void)getBannerData{
    WS(weakSelf)
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/common/listBanner",mainUrl_Base] Param:nil Result:^(id obj, id  _Nullable responseObject) {
        [weakSelf.scrollView.mj_header endRefreshing];
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            weakSelf.banners = retmodel.retData;
            NSMutableArray * arr = [NSMutableArray array];
            for (NSDictionary * dict in weakSelf.banners) {
                [arr addObject:[NSString stringWithFormat:@"%@",dict[@"imgUrl"]]];
            }
            weakSelf.picView.data=arr;
            
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"请求失败"];
        [weakSelf.scrollView.mj_header endRefreshing];
    }];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
