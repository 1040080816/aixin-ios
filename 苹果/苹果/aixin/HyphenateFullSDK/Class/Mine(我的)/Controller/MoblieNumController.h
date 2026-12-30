//
//  MoblieNumController.h
//  danche
//
//  Created by luoping on 2017/1/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^MoblieNumControllerBlock_reloadUsermodel)();

@interface MoblieNumController : UIViewController
@property (nonatomic,strong)UITextField *phoneNumTF;
@property (nonatomic,strong)UITextField *verificationTF;

@property (nonatomic,copy) MoblieNumControllerBlock_reloadUsermodel moblieNumControllerBlock_reloadUsermodel;

@end
