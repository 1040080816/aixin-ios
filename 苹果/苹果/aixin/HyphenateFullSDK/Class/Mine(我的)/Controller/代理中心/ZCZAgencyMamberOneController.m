//
//  ZCZAgencyMamberOneController.m
//  hongbao
//
//  Created by admin on 2017/12/25.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZAgencyMamberOneController.h"
#import "ZCZAgencyMemberTwoController.h"

@interface ZCZAgencyMamberOneController ()

@property(nonatomic,strong)NSMutableArray * titleArray;

@end

@implementation ZCZAgencyMamberOneController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"我的会员";
    
    if (_isErJiProxy) {
          self.titleArray = [NSMutableArray arrayWithObjects:@"普通会员", nil];
        [self reloadHeadNumData];
        
        [self initViewControllers];

        [self setTabBarFrame:CGRectMake(0, 0, SCREEN_WIDTH, 0)
            contentViewFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
        
        [self setContentScrollEnabledAndTapSwitchAnimated:NO];
    }else{
        self.titleArray = [NSMutableArray arrayWithObjects:@"普通会员",@"二级代理", nil];
        [self reloadHeadNumData];
        [self setTabBarFrame:CGRectMake(0, 0, SCREEN_WIDTH, [MyAdapter laDapter:44])
            contentViewFrame:CGRectMake(0, [MyAdapter laDapter:44], SCREEN_WIDTH, SCREEN_HEIGHT - [MyAdapter laDapter:44])];
        
        self.tabBar.itemTitleColor = RGB(75, 75, 75);
        self.tabBar.itemTitleSelectedColor = RGB(254, 192, 82);
        
        self.tabBar.itemTitleFont = [MyAdapter lfontADapter:15];
        self.tabBar.itemTitleSelectedFont = [MyAdapter lfontADapter:17];
        
        [self.tabBar setScrollEnabledAndItemWidth:SCREEN_WIDTH/(self.titleArray.count*1.0)];
        self.tabBar.itemFontChangeFollowContentScroll = YES;
        
        self.tabBar.itemSelectedBgScrollFollowContent = YES;
        self.tabBar.itemSelectedBgColor = RGBJ(80);
        self.tabBar.itemSelectedBgColor = RGB(254, 239, 208);
        [self.tabBar setItemSelectedBgInsets:UIEdgeInsetsMake([MyAdapter laDapter:41], 10, 0, 10) tapSwitchAnimated:NO];
        
        [self setContentScrollEnabledAndTapSwitchAnimated:NO];
    }
    
    

}

- (void)initViewControllers {
    NSMutableArray * vcArray = [[NSMutableArray alloc]init];
    
    for (int i = 0; i<self.titleArray.count; i++) {
        ZCZAgencyMemberTwoController *controller = [[ZCZAgencyMemberTwoController alloc] init];
        controller.yp_tabItemTitle = self.titleArray[i];
        if (i == 0) {
            controller.proxy = @"0";
        }else{
            controller.proxy = @"2";
        }
        [vcArray addObject:controller];
    }

    
    self.viewControllers = [NSMutableArray arrayWithArray:vcArray];
}

#pragma mark - 刷新头部数据
-(void)reloadHeadNumData{
    WS(weakSelf)
    [MyAPI AppGetMemberNumDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            NSDictionary *objDic = [NSDictionary dictionaryWithDictionary:[dic objectForKey:obj_Paramter]];
//            common = 3;
//            proxyTwo = 0;
            if (weakSelf.isErJiProxy) {
                 NSString *commonStr = [NSString stringWithFormat:@"%@",[objDic objectForKey:@"common"]];
                
                UILabel *naviLb = ({
                    UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0,0,120,20)];
                    label.textAlignment =NSTextAlignmentRight;
                    label.font = [UIFont systemFontOfSize:14];
                    label.textColor = [UIColor whiteColor];
                    label.text = [NSString stringWithFormat:@"总计:%@人",commonStr];
                    label;
                });
                weakSelf.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]initWithCustomView:naviLb];
            }else{
                 NSString *commonStr = [NSString stringWithFormat:@"%@",[objDic objectForKey:@"common"]];
                NSString *proxyTwoStr = [NSString stringWithFormat:@"%@",[objDic objectForKey:@"proxyTwo"]];
//                weakSelf.da
//                 self.titleArray = @[@"普通会员",@"二级代理"];
                weakSelf.titleArray[0] = [NSString stringWithFormat:@"%@(%@人)",weakSelf.titleArray[0],commonStr];
                weakSelf.titleArray[1] = [NSString stringWithFormat:@"%@(%@人)",weakSelf.titleArray[1],proxyTwoStr];
                [weakSelf initViewControllers];
            }
           
        }else{
            [weakSelf hideHud];
            [MBProgressHUD showError:message toView:self.view];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [self hideHud];
        [MBProgressHUD showError:@"注册失败"];
        NSLog(@"%@",error);
    }];
}

@end
