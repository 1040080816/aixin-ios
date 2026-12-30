//
//  ZCZSwitchBtnView.m
//  hongbao
//
//  Created by admin on 2017/12/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZSwitchBtnView.h"



@implementation ZCZSwitchBtnView

-(id)initWithCGRect:(CGRect)rect{
    if(self = [super initWithFrame:rect]){
        self.frame = rect;

        self.backgroundColor = RGBJ(244);
        [self initContentView];
    }
    return self;
}

-(void)initContentView{

    
    UIImageView *leftIV = ({
        UIImageView *imageView = [[UIImageView alloc]init];
        imageView.frame = CGRectMake(0, 0, self.frame.size.width/2, self.frame.size.height);
        imageView.tag = 20;
        [imageView setImage:[UIImage imageNamed:@"img_switchBtnBG"]];
  
        imageView;
    });
    [self addSubview:leftIV];
    
    BlockButton *leftBtn = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeCustom];
        
        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        
        [clickBtn setBackgroundColor:[UIColor clearColor]];
        
        [clickBtn setTitleColor:main_btnColor_gray forState:UIControlStateNormal];
        [clickBtn setTitleColor:main_btnColor forState:UIControlStateSelected];
        [clickBtn setTitle:@"官方房间" forState:UIControlStateNormal];
        [clickBtn setTitle:@"官方房间" forState:UIControlStateSelected];

        clickBtn.frame = CGRectMake(0, 0, self.frame.size.width/2, self.frame.size.height);
        clickBtn.tag = 10;
        clickBtn.selected = YES;
        WS(weakSelf)
        clickBtn.block = ^(BlockButton *btn) {
             [weakSelf showBtnBGViewWithStatus:0];
            if (weakSelf.switchBtnViewBlock_switchAction) {
                weakSelf.switchBtnViewBlock_switchAction(btn.tag - 10);
            }
        };
        clickBtn;
    });
    [self addSubview:leftBtn];
    
    UIImageView *rightIV = ({
        UIImageView *imageView = [[UIImageView alloc]init];
        imageView.frame = CGRectMake(self.frame.size.width/2, 0, self.frame.size.width/2, self.frame.size.height);
        imageView.tag = 21;
        [imageView setImage:[UIImage imageNamed:@"img_switchBtnBG_normal"]];
        
        imageView;
    });
    [self addSubview:rightIV];
    BlockButton *rightBtn = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeCustom];
        
        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        
        [clickBtn setBackgroundColor:[UIColor clearColor]];
        
        [clickBtn setTitleColor:main_btnColor_gray forState:UIControlStateNormal];
        [clickBtn setTitleColor:main_btnColor forState:UIControlStateSelected];
        [clickBtn setTitle:@"代理房间" forState:UIControlStateNormal];
        [clickBtn setTitle:@"代理房间" forState:UIControlStateSelected];
        
        clickBtn.frame = CGRectMake(self.frame.size.width/2, 0, self.frame.size.width/2, self.frame.size.height);
        clickBtn.tag = 11;
        clickBtn.selected = NO;
         WS(weakSelf)
        clickBtn.block = ^(BlockButton *btn) {
                [weakSelf showBtnBGViewWithStatus:1];
            if (weakSelf.switchBtnViewBlock_switchAction) {
                weakSelf.switchBtnViewBlock_switchAction(btn.tag - 10);
            }
        };

        
        clickBtn;
    });
    [self addSubview:rightBtn];
 
}

-(void)showBtnBGViewWithStatus:(NSInteger)status{
    if (status == 0) {
        BlockButton *leftBtn = (BlockButton *)[self viewWithTag:10];
        leftBtn.selected = YES;
        BlockButton *rightBtn = (BlockButton *)[self viewWithTag:11];
        rightBtn.selected = NO;
        
         UIImageView *leftIV = (UIImageView *)[self viewWithTag:20];
         [leftIV setImage:[UIImage imageNamed:@"img_switchBtnBG"]];
        UIImageView *rightIV = (UIImageView *)[self viewWithTag:21];
        [rightIV setImage:[UIImage imageNamed:@"img_switchBtnBG_normal"]];
    }else{
        BlockButton *leftBtn = (BlockButton *)[self viewWithTag:10];
        leftBtn.selected = NO;
        BlockButton *rightBtn = (BlockButton *)[self viewWithTag:11];
        rightBtn.selected = YES;
        
        UIImageView *leftIV = (UIImageView *)[self viewWithTag:20];
        [leftIV setImage:[UIImage imageNamed:@"img_switchBtnBG_normal"]];
        UIImageView *rightIV = (UIImageView *)[self viewWithTag:21];
        [rightIV setImage:[UIImage imageNamed:@"img_switchBtnBG"]];
    }
}

@end
