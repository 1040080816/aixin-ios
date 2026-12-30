//
//  ZCZSearchView.m
//  hongbao
//
//  Created by admin on 2017/12/29.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZSearchView.h"

@implementation ZCZSearchView

-(id)initWithCGRect:(CGRect)rect {
    if(self = [super initWithFrame:rect]){
        self.frame = rect;
        self.backgroundColor = RGBJ(244);
        [self initContentView];
    }
    return self;
}

-(void)initContentView{
    float gap = 15;
    float border = 15;
    
    float TFView_width = (self.frame.size.width - 3*border)*11/16;
    
    UIView *TFView = ({
        UIView *view = [[UIView alloc]initWithFrame:CGRectMake(border, gap, TFView_width, self.frame.size.height - 2*gap)];
        view.backgroundColor = RGBJ(238);
        view.backgroundColor = [UIColor clearColor];
        view.layer.masksToBounds = YES;
        view.layer.cornerRadius = view.frame.size.height/2;
        view.layer.borderWidth = 0.5;
        view.layer.borderColor = RGBJ(198).CGColor;
        
        UILabel *promptLb =  ({
            UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(10,0,view.frame.size.width-20,view.frame.size.height)];
            label.textAlignment =NSTextAlignmentLeft;
            label.font = [UIFont systemFontOfSize:14];
            label.textColor = RGBJ(160);
            label.text = @"请输入房间号";
            label;
        });
        [view addSubview:promptLb];
        view;
    });
    [self addSubview:TFView];
    
    BlockButton *moreBtn = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeRoundedRect];
        [clickBtn setTitle:@"搜索" forState:UIControlStateNormal];
        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        
        [clickBtn setBackgroundColor:main_btnColor];
        [clickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        clickBtn.frame = CGRectMake(2*border + TFView_width, gap, CGRectGetWidth(self.frame) - TFView_width - 3*border, self.frame.size.height - 2*gap);
        
        clickBtn.layer.masksToBounds = YES;
        clickBtn.layer.cornerRadius = clickBtn.frame.size.height/2;
    
        clickBtn;
    });
    [self addSubview:moreBtn];
    
    BlockButton *searchBtn = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeRoundedRect];
        [clickBtn setTitle:@"" forState:UIControlStateNormal];
        [clickBtn setBackgroundColor:RGBA(255, 255, 255,0)];
        [clickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        clickBtn.frame = CGRectMake(0, 0, self.frame.size.width, self.frame.size.height);//大小和位置
        WS(weakSelf)
        clickBtn.block = ^(BlockButton *btn) {
            if (weakSelf.searchViewBlock_scarchAction) {
                weakSelf.searchViewBlock_scarchAction();
            }
        };
        clickBtn;
    });
    [self addSubview:searchBtn];
}

@end
