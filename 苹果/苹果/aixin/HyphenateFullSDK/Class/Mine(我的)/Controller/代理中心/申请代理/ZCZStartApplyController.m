//
//  ZCZStartApplyController.m
//  hongbao
//
//  Created by admin on 2018/1/2.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "ZCZStartApplyController.h"
#import "ZCZRefuseView.h"

@interface ZCZStartApplyController ()<UITextViewDelegate>

@property (nonatomic,strong) ZCZRefuseView *refuseView;

@end

@implementation ZCZStartApplyController

- (IBAction)submitAction:(UIButton *)sender {
    
    if ([MyTool isNULL:_nameTF.text]) {
        [self showHint:_nameTF.placeholder];
        return;
    }
    
    if ([MyTool isNULL:_phoneTF.text]) {
        [self showHint:_phoneTF.placeholder];
        return;
    }
    
    if ([MyTool isNULL:_weiXinNumTF.text]) {
        [self showHint:_weiXinNumTF.placeholder];
        return;
    }
    
    if ([MyTool isNULL:_contentTV.text]) {
        [self showHint:_promptLB.text];
        return;
    }
    WS(weakSelf)
    [MyAPI AppApplyAgencyWithApplyProxy:_applyProxy withNickname:_nameTF.text withPhone:_phoneTF.text withWeixinNum:_weiXinNumTF.text withRemark:_contentTV.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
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
        [MBProgressHUD showError:@"请求失败，请稍后重试"];
    }];
       
}

- (IBAction)agreeAction:(UIButton *)sender {
    [self auditApplyActionWithType:@"1" andRefuseReasonStr:@""];
}

- (IBAction)refuseAction:(UIButton *)sender {
    _refuseView = [[ZCZRefuseView alloc]initWithCGRect:CGRectMake(0, 0, CGRectGetWidth(self.view.frame), CGRectGetHeight(self.view.frame))];
    WS(weakSelf)
    _refuseView.refuseViewBlock_sureRefuseAction = ^(NSString *refuseReasonStr) {
        if([MyTool isNULL:refuseReasonStr]){
            [weakSelf showHint:@"请输入拒绝内容"];
            return ;
        }
        
        [weakSelf auditApplyActionWithType:@"2" andRefuseReasonStr:refuseReasonStr];
    };
    _refuseView.refuseViewBlock_cancelAction = ^{
        [weakSelf.refuseView removeFromSuperview];
    };
    
    [self.view addSubview:_refuseView];

}

- (void)viewDidLoad {
    [super viewDidLoad];
    if (_isAudit) {
        self.title = @"审核详情";
        self.nameTF.enabled= NO;
        self.phoneTF.enabled = NO;
        self.weiXinNumTF.enabled = NO;
        self.contentTV.editable = NO;
        //applyBeforeProxy = 0;
        //applyProxy = 1;
        //applyUserId = 77;
        //approverUserId = 0;
        //content = "";
        //createTime = "2018-01-02 15:46:32";
        //id = 32;
        //nickname = 122;
        //phone = 18055885585;
        //remark = vghy;
        //status = 2;
        self.nameTF.text = _applyListModel.nickname;
        self.phoneTF.text = _applyListModel.phone;
        self.weiXinNumTF.text = _applyListModel.weixinNum;
        self.contentTV.text = _applyListModel.remark;
        [_promptLB setHidden:YES];
        
        [self.submitBtn setHidden:YES];
        [self.agreeBtn setHidden:NO];
        [self.refuseBtn setHidden:NO];
        
        
        
        if ([_applyListModel.status isEqualToString:@"1"]) {
            [self.agreeBtn setHidden:YES];
            [self.refuseBtn setHidden:YES];
            [_aduitStatusView setHidden:NO];
            _aduitStatusTF.text = @"通过";
        }else if ([_applyListModel.status isEqualToString:@"2"]) {
            [self.agreeBtn setHidden:YES];
            [self.refuseBtn setHidden:YES];
            _aduitStatusTF.text = @"失败";
        }else if ([_applyListModel.status isEqualToString:@"3"]) {
            [self.agreeBtn setBackgroundColor:RGB(119, 215, 99)];
            [self.refuseBtn setBackgroundColor:RGB(235, 104, 101)];
            [_aduitStatusView setHidden:YES];
        }
        
        ZCZApplyListModel *saveModel = [ZCZApplyListModel mj_objectWithKeyValues:[MyTool getApplyMsgFromApplyId:_applyListModel.id]];
        saveModel.isRead = YES;
        [MyTool saveApplyMsg:saveModel AndApplyId:saveModel.id];
        
    }else{
         self.title = @"申请代理";
        
        [self.submitBtn setHidden:NO];
        [self.agreeBtn setHidden:YES];
        [self.refuseBtn setHidden:YES];
        
        [self.submitBtn setBackgroundColor:main_btnColor];
        
        [_aduitStatusView setHidden:YES];
    }
   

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

#pragma mark - 审核处理接口
-(void)auditApplyActionWithType:(NSString *)type andRefuseReasonStr:(NSString *)refuseReasonStr{
    WS(weakSelf)
    [MyAPI AppAgencyAuditApplyRecordWithStatus:type withContent:refuseReasonStr withUserProxyDetailId:_applyListModel.id WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        if ([result isEqualToString:@"0"]){
            [weakSelf showHint:message];
               [[NSNotificationCenter defaultCenter] postNotificationName:@"setupAchieveUnAduitCount" object:nil];
            ZCZApplyListModel *saveModel = [ZCZApplyListModel mj_objectWithKeyValues:[MyTool getApplyMsgFromApplyId:weakSelf.applyListModel.id]];
            saveModel.status = type;
            [MyTool saveApplyMsg:saveModel AndApplyId:saveModel.id];
            
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showError:@"请求失败，请稍后重试"];
    }];
}

@end
