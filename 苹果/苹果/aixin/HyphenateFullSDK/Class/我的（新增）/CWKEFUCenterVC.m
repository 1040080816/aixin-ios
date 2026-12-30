//
//  CWKEFUCenterVC.m
//  hongbao
//
//  Created by Apple on 2019/1/21.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "CWKEFUCenterVC.h"
#import "CWKEFUViewController.h"

@interface CWKEFUCenterVC ()

@end

@implementation CWKEFUCenterVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    self.title=@"客服中心";
}

- (IBAction)xitonggonggaoMethod:(id)sender {
    
}

- (IBAction)feiyukefuMethod:(id)sender {
    [self.navigationController pushViewController:[CWKEFUViewController new] animated:YES];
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
