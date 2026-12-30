//
//  ZCZRegisterViewController.h
//  hongbao
//
//  Created by admin on 2017/12/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"
#import "NSString+RegexCategory.h"

@interface ZCZRegisterViewController : BaseViewController

@property (nonatomic,assign) NSInteger type; //1.注册 2.忘记密码

@property (nonatomic,assign) int num; 

//注册内容
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UITextField *phoneTF;
@property (weak, nonatomic) IBOutlet UIImageView *codeImg;
@property (weak, nonatomic) IBOutlet UITextField *txTF;
@property (weak, nonatomic) IBOutlet UITextField *codeTF;
@property (weak, nonatomic) IBOutlet UIButton *sendCodeBtn;
@property (weak, nonatomic) IBOutlet UITextField *nickNameTF;
@property (weak, nonatomic) IBOutlet UITextField *pwdTF;
@property (weak, nonatomic) IBOutlet UITextField *pwdTF2;


//忘记密码内容
@property (weak, nonatomic) IBOutlet UIView *forgetView;
@property (weak, nonatomic) IBOutlet UITextField *forget_phoneTF;
@property (weak, nonatomic) IBOutlet UIImageView *codeImg2;
@property (weak, nonatomic) IBOutlet UITextField *txTF2;
@property (weak, nonatomic) IBOutlet UITextField *forget_codeTF;
@property (weak, nonatomic) IBOutlet UIButton *forget_sendCodeBtn;
@property (weak, nonatomic) IBOutlet UITextField *forget_pwdTF;
@property (weak, nonatomic) IBOutlet UITextField *forget_pwdTF2;


@end
