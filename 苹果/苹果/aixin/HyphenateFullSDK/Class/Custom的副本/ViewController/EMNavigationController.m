/************************************************************
  *  * EaseMob CONFIDENTIAL 
  * __________________ 
  * Copyright (C) 2013-2014 EaseMob Technologies. All rights reserved. 
  *  
  * NOTICE: All information contained herein is, and remains 
  * the property of EaseMob Technologies.
  * Dissemination of this information or reproduction of this material 
  * is strictly forbidden unless prior written permission is obtained
  * from EaseMob Technologies.
  */
//
//  EMNavigationController.m
//  ChatDemo-UI2.0
//
//  Created by dhcdht on 14-6-4.
//  Copyright (c) 2014年 dhcdht. All rights reserved.
//

#import "EMNavigationController.h"

@interface EMNavigationController ()

@end

@implementation EMNavigationController

- (id)initWithRootViewController:(UIViewController *)rootViewController
{
    self = [super initWithRootViewController:rootViewController];
    if (self) {


    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
//  [UIColor colorWithRed:35/255.0 green:35/255.0 blue:39/255.0 alpha:1.0];
//    self.navigationBar.barTintColor = [UIColor colorWithRed:20/255.0 green:20/255.0 blue:20/255.0 alpha:1.0];
//    self.navigationBar.barTintColor  = [UIColor redColor];
//    self.navigationBar.tintColor = [UIColor whiteColor];
//    [self.navigationBar setTitleTextAttributes:@{NSForegroundColorAttributeName : [UIColor whiteColor]}];
//    self.navigationBar.translucent = YES;

    //NavBar
//    [UINavigationBar appearance].tintColor = [UIColor whiteColor];//设置NavBar文字颜色
//    [UINavigationBar appearance].barTintColor = [UIColor redColor];//设置NavBar背景色
//    [UINavigationBar appearance].titleTextAttributes = [NSDictionary dictionaryWithObjectsAndKeys:[UIColor whiteColor],NSForegroundColorAttributeName, nil];
//    [[UINavigationBar appearance] setTranslucent:NO];

 
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
