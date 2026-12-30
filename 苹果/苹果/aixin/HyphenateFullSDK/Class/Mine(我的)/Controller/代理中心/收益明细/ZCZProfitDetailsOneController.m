//
//  ZCZProfitDetailsOneController.m
//  hongbao
//
//  Created by admin on 2018/1/9.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZProfitDetailsOneController.h"
#import "ZCZProfitDetailsTwoController.h"

@interface ZCZProfitDetailsOneController ()

@property(nonatomic,strong)NSMutableArray * titleArray;

@end

@implementation ZCZProfitDetailsOneController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"收益明细";
    self.titleArray = [NSMutableArray arrayWithObjects:@"今天",@"昨天",@"前天", nil];
    [self initViewControllers];
    [self setTabBarFrame:CGRectMake(0, 0, SCREEN_WIDTH, [MyAdapter laDapter:44])
        contentViewFrame:CGRectMake(0, [MyAdapter laDapter:44], SCREEN_WIDTH, SCREEN_HEIGHT - [MyAdapter laDapter:44])];
    
    self.tabBar.itemTitleColor = RGB(75, 75, 75);
    self.tabBar.itemTitleSelectedColor = [UIColor whiteColor];
    
    self.tabBar.itemTitleFont = [MyAdapter lfontADapter:15];
    self.tabBar.itemTitleSelectedFont = [MyAdapter lfontADapter:15];
    
    [self.tabBar setScrollEnabledAndItemWidth:SCREEN_WIDTH/(self.titleArray.count*1.0)];
    self.tabBar.itemFontChangeFollowContentScroll = YES;
    
    self.tabBar.itemSelectedBgScrollFollowContent = YES;
    self.tabBar.itemSelectedBgColor = RGB(254, 156, 25);
    [self.tabBar setItemSelectedBgInsets:UIEdgeInsetsMake(0, 0, 0, 0) tapSwitchAnimated:NO];
    
    [self setContentScrollEnabledAndTapSwitchAnimated:NO];
}

- (void)initViewControllers {
    NSMutableArray * vcArray = [[NSMutableArray alloc]init];
    
    for (int i = 0; i<self.titleArray.count; i++) {
        ZCZProfitDetailsTwoController *controller = [[ZCZProfitDetailsTwoController alloc] init];
        controller.yp_tabItemTitle = self.titleArray[i];
        if (i==0) {
            controller.dateType = @"1";
        }else if (i == 1){
            controller.dateType = @"2";
        }else if (i == 2){
            controller.dateType = @"3";
        }
        controller.selectedRow = _selectedRow;
        [vcArray addObject:controller];
    }
    self.viewControllers = [NSMutableArray arrayWithArray:vcArray];
}

@end
