//
//  ZCZSixPsdView.h
//  hongbao
//
//  Created by admin on 2017/11/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>



typedef void(^ZCZSixPsdView_cancelAction)();

typedef void(^ZCZSixPsdView_sureAction)(NSString *payPsdStr);

typedef void(^ZCZSixPsdView_forgetPwdAction)();

@interface ZCZSixPsdView : UIView

-(id)initCreateViewWithFrame:(CGRect)frame;

@property (nonatomic,copy) ZCZSixPsdView_cancelAction sixPsdView_cancelAction;

@property (nonatomic,copy) ZCZSixPsdView_sureAction sixPsdView_sureAction;

@property (nonatomic,copy) ZCZSixPsdView_forgetPwdAction sixPsdView_forgetPwdAction;

-(void)show;
-(void)hide;

@property (nonatomic,strong) UIView * inputView;
@property (nonatomic,strong) NSMutableString * inputStr;

@end
