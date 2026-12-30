//
//  ZCZRefuseView.m
//  HaoniuWebProject
//
//  Created by admin on 2018/1/9.
//  Copyright © 2018年 朱传正. All rights reserved.
//

#import "ZCZRefuseView.h"

@interface ZCZRefuseView ()<UITextViewDelegate>

@property (nonatomic,strong) UILabel *content_promptLb;

@property (nonatomic,strong) UITextView *content_contentTV;

@end

@implementation ZCZRefuseView

//初始化
-(id)initWithCGRect:(CGRect)rect {
    if(self = [super initWithFrame:rect]){
        self.frame = CGRectMake(0, 0, rect.size.width, rect.size.height);
        self.backgroundColor = [UIColor clearColor];
  
        [self createContentView];
    }
    return self;
}

-(void)createContentView{
    UIView *bgView = ({
        UIView *view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, CGRectGetWidth(self.frame), CGRectGetHeight(self.frame))];
        view.backgroundColor = RGBA(0, 0, 0, 0.3);
        view;
    });
    [self addSubview:bgView];
    
    UIView *contentView = ({
        float originX = CGRectGetWidth(self.frame)/6;
        float sizeWidth = CGRectGetWidth(self.frame) - originX*2;
        float sizeHeight = sizeWidth*1.3;
        UIView *view = [[UIView alloc]initWithFrame:CGRectMake(originX, CGRectGetHeight(self.frame)/2-sizeHeight/2-20, sizeWidth, sizeHeight)];
        view.layer.masksToBounds = YES;
        view.layer.cornerRadius = 8;
        view.backgroundColor = [UIColor whiteColor];
        view;
    });
    [self addSubview:contentView];
    
   UILabel *content_topLb =  ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0,0,CGRectGetWidth(contentView.frame),60)];
        label.textAlignment =NSTextAlignmentCenter;
        label.font = [UIFont boldSystemFontOfSize:18];
        label.textColor = [UIColor whiteColor];
        label.backgroundColor = RGB(243, 160, 160);
        label.text = @"请输入拒绝的理由";
        label;
    });
    [contentView addSubview:content_topLb];
    
    _content_promptLb =  ({
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(25, 76,CGRectGetWidth(contentView.frame)-50,20)];
        label.textAlignment =NSTextAlignmentLeft;
        label.font = [UIFont boldSystemFontOfSize:14];
        label.textColor = RGB(125, 126, 128);
        label.text = @"请输入拒绝内容";
        label;
    });
    [contentView addSubview:_content_promptLb];
    
    _content_contentTV = ({
        UITextView *textView = [[UITextView alloc]initWithFrame:CGRectMake(20, 70, CGRectGetWidth(contentView.frame)-40, CGRectGetHeight(contentView.frame) - 150)];
        textView.delegate = self;
        textView.backgroundColor = [UIColor clearColor];
        textView.font = [UIFont systemFontOfSize:14];
        textView;
    });
    [contentView addSubview:_content_contentTV];
    
    BlockButton *moreBtn = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeCustom];
        [clickBtn setTitle:@"确认拒绝" forState:UIControlStateNormal];
        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        
        [clickBtn setBackgroundColor:main_btnColor];
        [clickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        clickBtn.frame = CGRectMake(50, CGRectGetHeight(contentView.frame) - 70, CGRectGetWidth(contentView.frame) - 100, 40);
        clickBtn.layer.masksToBounds = YES;
        clickBtn.layer.cornerRadius = 4;
        WS(weakSelf)
        clickBtn.block = ^(BlockButton *btn) {
            if (weakSelf.refuseViewBlock_sureRefuseAction) {
                weakSelf.refuseViewBlock_sureRefuseAction(weakSelf.content_contentTV.text);
            }
        };
        clickBtn;
    });
    [contentView addSubview:moreBtn];
    
    BlockButton *cancelBtn = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeCustom];
       
        [clickBtn setImage:[UIImage imageNamed:@"img_cencelBtn"] forState:UIControlStateNormal];
        clickBtn.frame = CGRectMake(CGRectGetWidth(self.frame)/2 - 20, CGRectGetMaxY(contentView.frame) + 15, 40, 40);
        clickBtn.layer.masksToBounds = YES;
        clickBtn.layer.cornerRadius = 4;
        WS(weakSelf)
        clickBtn.block = ^(BlockButton *btn) {
            if (weakSelf.refuseViewBlock_cancelAction) {
                weakSelf.refuseViewBlock_cancelAction();
            }
        };
        clickBtn;
    });
    [self addSubview:cancelBtn];


}

#pragma mark - UITextViewDelegate
-(void)textViewDidChange:(UITextView *)textView{
    
    if (_content_contentTV.text.length == 0) {
        [_content_promptLb setHidden:NO];
    }else{
        [_content_promptLb setHidden:YES];
    }
}

@end
