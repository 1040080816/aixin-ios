//
//  YZViewController.h
//  hongbao
//
//  Created by admin on 2019/1/2.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface YZViewController : BaseViewController

@property (weak, nonatomic) IBOutlet UITextField *phoneTF;
@property (weak, nonatomic) IBOutlet UITextField *txTF;
@property (weak, nonatomic) IBOutlet UITextField *codeTF;
@property (weak, nonatomic) IBOutlet UIWebView *txView;
@property (weak, nonatomic) IBOutlet UIButton *sendCodeBtn;

@property (nonatomic, copy) NSString* phone;

@property (nonatomic,assign) int num;

@end

NS_ASSUME_NONNULL_END
