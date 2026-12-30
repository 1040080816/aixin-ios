//
//  DHSheetView.h
//  TestLayout
//
//  Created by 刘健 on 2018/2/12.
//  Copyright © 2018年 杜欢. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum : NSUInteger {
    DHSheetViewEnumCancelButton = -1
} DHSheetViewEnum;

typedef void(^DHSheetViewBlock)(NSInteger selectIndex);

@interface DHSheetView : UIView

-(void)title:(NSString *)titleString Buttons:(NSArray *)array block:(DHSheetViewBlock)block;;

@property (nonatomic,strong) UIView * contentView;

@property (nonatomic,strong) NSArray * buttonTitles;

@property (nonatomic,copy) DHSheetViewBlock block;

@property (nonatomic,strong) UIButton * titleButton;

@property (nonatomic,strong) UIButton * cancelButton;


-(void)show;

@end
