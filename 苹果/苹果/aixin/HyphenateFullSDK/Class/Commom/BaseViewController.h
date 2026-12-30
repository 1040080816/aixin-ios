//
//  BaseViewController.h
//  danche
//
//  Created by luoping on 2017/1/16.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ZCZUserModel.h"
#import "MyAPI.h"
#import "MJRefresh.h"

@interface BaseViewController : UIViewController

-(void)textNetWorking;

@property (nonatomic,strong) ZCZUserModel *userModel;

@property (nonatomic,strong) UIView *tableHeadView;

@property (nonatomic,strong) UIView *tableFooterView;


@end
