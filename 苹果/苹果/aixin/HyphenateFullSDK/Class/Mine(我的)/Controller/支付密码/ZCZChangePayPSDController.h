//
//  ZCZChangePayPSDController.h
//  hongbao
//
//  Created by admin on 2017/11/15.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"
#import "ZCZTextField.h"

typedef void(^ZCZChangePayPSDControllerBlcok_reloadUserModel)();

@protocol ZCZChangePayPSDControllerDelegate <NSObject>

-   (void)update;

@end

@interface ZCZChangePayPSDController : BaseViewController

@property(nonatomic,strong)id<ZCZChangePayPSDControllerDelegate>delegate;

@property (weak, nonatomic) IBOutlet UIView *payPsdMainView;

@property (weak, nonatomic) IBOutlet ZCZTextField *payPsdTF_one;

@property (weak, nonatomic) IBOutlet ZCZTextField *payPsdTF_two;

@property (weak, nonatomic) IBOutlet ZCZTextField *payPsdTF_three;

@property (weak, nonatomic) IBOutlet ZCZTextField *payPsdTF_four;

@property (weak, nonatomic) IBOutlet ZCZTextField *payPsdTF_five;

@property (weak, nonatomic) IBOutlet ZCZTextField *payPsdTF_six;

@property (nonatomic,strong) NSString* oldPayPsdStr;

@property (nonatomic,assign) NSInteger isAddPsd;//0 设置 1 修改  2忘记

@property (nonatomic,strong) NSString* authCode;//忘记密码的验证码
@property (nonatomic,strong) NSString* loginPwd;//忘记支付密码时用于校验的登录密码

@property (nonatomic,copy) ZCZChangePayPSDControllerBlcok_reloadUserModel changePayPSDControllerBlcok_reloadUserModel;
@property (weak, nonatomic) IBOutlet UILabel *setLabel;

@end
