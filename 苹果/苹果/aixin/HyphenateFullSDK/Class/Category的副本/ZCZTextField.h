//
//  ZCZTextField.h
//  hongbao
//
//  Created by admin on 2017/12/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@class ZCZTextField;

@protocol ZCZTextFieldDelegate <NSObject>

- (void)ZCZTextFieldDeleteBackward:(ZCZTextField *)textField;

@end


@interface ZCZTextField : UITextField

@property (nonatomic, assign) id <ZCZTextFieldDelegate> ZCZ_delegate;

@end
