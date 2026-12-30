//
//  ZCZSuggestionController.m
//  hongbao
//
//  Created by admin on 2017/12/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZSuggestionController.h"

@interface ZCZSuggestionController ()<UITextViewDelegate>

@end

@implementation ZCZSuggestionController


- (IBAction)submitAction:(UIButton *)sender {
    if ([MyTool isNULL:_nameTF.text]) {
        [self showHint:_nameTF.placeholder];
        return;
    }
    if ([MyTool isNULL:_phoneTF.text]) {
        [self showHint:_phoneTF.placeholder];
        return;
    }
    if ([MyTool isNULL:_contentTV.text]) {
        [self showHint:_promptLB.text];
        return;
    }
    __weak typeof(self) weakSelf = self;
    [self showHudInView:self.view hint:@"正在投诉"];
    [MyAPI AppComplainToThePlatformWithPhone:_phoneTF.text withContent:_contentTV.text withUsername:_nameTF.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        
        if ([result isEqualToString:@"0"]){
            [weakSelf showHint:message];
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            
            [MBProgressHUD showError:message];
        }
        
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showError:@"投诉失败请稍后重试"];
    }];
}



- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"投诉举报";
    [self.submitBtn setBackgroundColor:main_btnColor];
    [self.contentTV setDelegate:self];
}
#pragma mark - UITextViewDelegate
-(void)textViewDidChange:(UITextView *)textView{
    
    if (_contentTV.text.length == 0) {
        [_promptLB setHidden:NO];
    }else{
        [_promptLB setHidden:YES];
    }
}




@end
