//
//  AppDelegate.h
//  hongbao
//
//  Created by luoping on 2017/1/23.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MainViewController.h"
#import "ApplyViewController.h"
@interface AppDelegate : UIResponder <UIApplicationDelegate>
{
    EMConnectionState _connectionState;
}
@property (strong, nonatomic) UIWindow *window;

@property (strong, nonatomic) MainViewController *mainController;

@end

