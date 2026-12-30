//
//  DHSheetView.m
//  TestLayout
//
//  Created by 刘健 on 2018/2/12.
//  Copyright © 2018年 杜欢. All rights reserved.
//

#import "DHSheetView.h"

#define DHSheetViewCellHeight 50.0

@implementation DHSheetView

-(void)title:(NSString *)titleString Buttons:(NSArray *)array block:(DHSheetViewBlock)block{
    self.buttonTitles = [NSArray arrayWithArray:array];
    
    self.frame = CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.55];
    //内容
    self.contentView = [[UIView alloc]initWithFrame:CGRectMake(0, SCREEN_HEIGHT, SCREEN_WIDTH, (self.buttonTitles.count+1)*DHSheetViewCellHeight+10+SCREEN_TabBarHeight)];
    self.contentView.backgroundColor = DH_UIColorFromRGB(0xf0f0f0);
    [self addSubview:self.contentView];
    //标题
    self.titleButton = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, DHSheetViewCellHeight-1)];
    [self.titleButton setTitle:titleString forState:0];
    [self.titleButton setTitleColor:DH_UIColorFromRGB(0x666666) forState:0];
    self.titleButton.backgroundColor = [UIColor whiteColor];
    self.titleButton.titleLabel.font = [UIFont systemFontOfSize:16];
    self.titleButton.titleLabel.numberOfLines = 2;
    self.titleButton.contentEdgeInsets = UIEdgeInsetsMake(0, 15, 0, 15);
    [self.contentView addSubview:self.titleButton];
    //选项按钮
    for (int i = 0;i < self.buttonTitles.count; i++) {
        NSString * title = self.buttonTitles[i];
        UIButton * otherButton = [[UIButton alloc]initWithFrame:CGRectMake(0, DHSheetViewCellHeight*(i+1), SCREEN_WIDTH, DHSheetViewCellHeight-1)];
        otherButton.tag = 100+i;
        [otherButton setTitle:title forState:0];
        [otherButton setTitleColor:DH_UIColorFromRGB(0x303030) forState:0];
        otherButton.backgroundColor = [UIColor whiteColor];
        otherButton.titleLabel.font = [UIFont systemFontOfSize:16];
        otherButton.titleLabel.numberOfLines = 2;
        otherButton.contentEdgeInsets = UIEdgeInsetsMake(0, 15, 0, 15);
        [otherButton addTarget:self action:@selector(otherButtonMethod:) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:otherButton];
    }
    //取消按钮
    self.cancelButton = [[UIButton alloc]initWithFrame:CGRectMake(0, DHSheetViewCellHeight*(self.buttonTitles.count+1)+10, SCREEN_WIDTH, SCREEN_TabBarHeight)];
    [self.cancelButton setTitle:@"取消" forState:0];
    [self.cancelButton setTitleColor:DH_UIColorFromRGB(0x303030) forState:0];
    self.cancelButton.backgroundColor = [UIColor whiteColor];
    self.cancelButton.titleLabel.font = [UIFont systemFontOfSize:16];
    self.cancelButton.titleLabel.numberOfLines = 2;
    self.cancelButton.contentEdgeInsets = UIEdgeInsetsMake(0, 15, SCREEN_TabBarHeight-49, 15);
    [self.cancelButton addTarget:self action:@selector(cancelButtonMethod) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.cancelButton];
    
    self.block = block;
}

#pragma mark - 取消
-(void)otherButtonMethod:(UIButton *)btn{
    [UIView animateWithDuration:self.buttonTitles.count*0.04+0.1 animations:^{
        self.contentView.frame = CGRectMake(0, self.frame.size.height, SCREEN_WIDTH, self.contentView.frame.size.height);
    }completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (self.block) {
            self.block(btn.tag - 100);
        }
    }];
}

#pragma mark - 取消
-(void)cancelButtonMethod{
    [UIView animateWithDuration:self.buttonTitles.count*0.04+0.1 animations:^{
        self.contentView.frame = CGRectMake(0, self.frame.size.height, SCREEN_WIDTH, self.contentView.frame.size.height);
    }completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (self.block) {
            self.block(DHSheetViewEnumCancelButton);
        }
    }];
}

-(void)show{
    [[UIApplication sharedApplication].keyWindow addSubview:self];
    [UIView animateWithDuration:self.buttonTitles.count*0.04+0.1 animations:^{
        self.contentView.frame = CGRectMake(0, self.frame.size.height-self.contentView.frame.size.height, SCREEN_WIDTH, self.contentView.frame.size.height);
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    UITouch * touch = touches.anyObject;//获取触摸对象
    CGPoint point = [touch locationInView:self.contentView];
    NSLog(@"point:(%f,%f)",point.x,point.y);//短时间内的点击次数
    if (point.y <= 0) {
        [self cancelButtonMethod];
    }
}

/*
 // Only override drawRect: if you perform custom drawing.
 // An empty implementation adversely affects performance during animation.
 - (void)drawRect:(CGRect)rect {
 // Drawing code
 }
 */

@end
