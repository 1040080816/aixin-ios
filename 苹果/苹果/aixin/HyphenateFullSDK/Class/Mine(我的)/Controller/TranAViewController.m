//
//  TranAViewController.m
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "TranAViewController.h"

@interface TranAViewController ()<UITextViewDelegate>

@end

@implementation TranAViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self config];
}
-(void)config{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(tapClick)];
    [self.bzLabel addGestureRecognizer:tap];
    self.btn1.layer.cornerRadius = 10;
    self.btn1.layer.masksToBounds = YES;
    self.bzTV.userInteractionEnabled = NO;
    self.bzLabel.userInteractionEnabled = YES;
    self.bzTV.delegate  =self;
    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(tapClick1)];
    [self.view addGestureRecognizer:tap1];
    
}
-(void)tapClick{
    self.bzLabel.alpha = 0;
    [self.bzTV becomeFirstResponder];
}
-(void)tapClick1{
    [self.view endEditing:YES];
    self.bzTV.userInteractionEnabled = YES;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(void)textViewDidEndEditing:(UITextView *)textView{
    if (textView.text.length == 0) {
        self.bzLabel.alpha = 1;
        self.bzTV.userInteractionEnabled = NO;
    }
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

- (IBAction)btnClick:(UIButton *)sender {
}

- (IBAction)backClick:(UIButton *)sender {
    
    [self.navigationController popViewControllerAnimated:YES];
    [self.tabBarController.tabBar setHidden:NO];
}
@end
