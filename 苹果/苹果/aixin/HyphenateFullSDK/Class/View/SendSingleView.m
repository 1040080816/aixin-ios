//
//  SendSingleView.m
//  daijia
//
//  Created by admin on 16/12/1.
//  Copyright © 2016年 haoniu. All rights reserved.
//

#import "SendSingleView.h"

//#define kScreen_Height   ([UIScreen mainScreen].bounds.size.height)
//#define kScreen_Width    ([UIScreen mainScreen].bounds.size.width)

static SendSingleView * _sendSingleView;

@interface SendSingleView()

@property (nonatomic,strong) UITextField *inputTF_one;

@property (nonatomic,strong) UITextField *inputTF_two;

@property (nonatomic,assign) NSInteger state;

@property (nonatomic,assign) float contentHeight;

@end


@implementation SendSingleView

-(id) shareInstance:(NSInteger)state{
     if(self == [super initWithFrame:CGRectZero]){
         self.frame = CGRectMake(0, 0, kScreen_Width, kScreen_Height);
         self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.4];
         [self createUI:state];
    }
    return self;
}

-(void)createUI:(NSInteger)state{
    _state = state;
    
    UIScrollView * scrollView = [[UIScrollView alloc]initWithFrame:self.frame];
    [self addSubview:scrollView];
    
    CGFloat contentW = kScreen_Width*3/4.0;
    UIView * contentView = [[UIView alloc]init];
    contentView.backgroundColor = [UIColor whiteColor];
    contentView.layer.masksToBounds = YES;
    contentView.layer.cornerRadius = 13;
    [scrollView addSubview:contentView];
    
    _contentHeight = contentW*73/263.0;
    UIImageView * headImg = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, contentW+1, _contentHeight)];
    headImg.image = [UIImage imageNamed:@"combined_shape"];
    [contentView addSubview:headImg];
    
    UILabel * titleLabel = [[UILabel alloc]initWithFrame:CGRectMake(10, 0, contentW - 20, _contentHeight)];
    if (_state == state_homePsd) {
        titleLabel.text = @"输入房间密码";
    }else if (_state == state_CL) {
        titleLabel.text = @"踩雷红包";
    }
    titleLabel.font = [UIFont systemFontOfSize:24];
    titleLabel.textColor = [UIColor whiteColor];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [contentView addSubview:titleLabel];
    
    _contentHeight+=40;
    
    UITextField *inputTF = ({
        UITextField *textField = [[UITextField alloc]initWithFrame:CGRectMake(30, _contentHeight, contentW-60, 45)];
        if (_state == state_homePsd) {
            textField.placeholder = @"请输入密码";
              textField.keyboardType = UIKeyboardTypeDefault;
        }else if (_state == state_CL) {
            textField.placeholder = @"请输入金额";
            textField.keyboardType = UIKeyboardTypeNumberPad;
        }
        textField.delegate = nil;
        textField.textAlignment = NSTextAlignmentCenter;
        textField.backgroundColor = DH_Color_UIColorFromRGB(0xf3f3f3);
        textField.layer.masksToBounds = YES;
        textField.textColor = RGB(236, 201, 153);
        textField.layer.cornerRadius = 22.5;
        textField ;
    });
    [contentView addSubview:inputTF];
    _inputTF_one = inputTF;
    _contentHeight+=45;
    
    if (_state == state_homePsd) {

    }else if (_state == state_CL) {
        _contentHeight+=25;
        _inputTF_two = ({
            UITextField *textField = [[UITextField alloc]initWithFrame:CGRectMake(30, _contentHeight, contentW-60, 45)];
 
            textField.placeholder = @"请输入雷点";
            textField.delegate = nil;
            textField.textAlignment = NSTextAlignmentCenter;
            textField.keyboardType = UIKeyboardTypeNumberPad;
            textField.backgroundColor = DH_Color_UIColorFromRGB(0xf3f3f3);
            textField.layer.masksToBounds = YES;
            textField.textColor = RGB(236, 201, 153);
            textField.layer.cornerRadius = 22.5;
            textField ;
        });
        [contentView addSubview:_inputTF_two];
        _contentHeight+=45;
    }
    _contentHeight+=40;
    
    UILabel * hengLine = [[UILabel alloc]initWithFrame:CGRectMake(0, _contentHeight, contentW, 1)];
    hengLine.backgroundColor = DH_Color_UIColorFromRGB(0xd8d8d8);
    [contentView addSubview:hengLine];
    
    UIButton * nextBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, _contentHeight, contentW/2.0, 50)];
    [nextBtn setTitle:@"确定" forState:UIControlStateNormal];
    [nextBtn setTitleColor:DH_Color_UIColorFromRGB(0xdb5943) forState:UIControlStateNormal];
    nextBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    [nextBtn addTarget:self action:@selector(nextbtnCLick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:nextBtn];
    
    UIButton * cancelBtn = [[UIButton alloc]initWithFrame:CGRectMake(contentW/2.0, _contentHeight, contentW/2.0, 50)];
    [cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [cancelBtn setTitleColor:DH_Color_UIColorFromRGB(0x625e5d) forState:UIControlStateNormal];
    cancelBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    [cancelBtn addTarget:self action:@selector(cancelBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:cancelBtn];
    
    UILabel * shuLine = [[UILabel alloc]initWithFrame:CGRectMake(contentW/2.0, _contentHeight, 1, 50)];
    shuLine.backgroundColor = DH_Color_UIColorFromRGB(0xd8d8d8);
    [contentView addSubview:shuLine];
    
    _contentHeight+=50;
    contentView.frame = CGRectMake(kScreen_Width/8.0, (kScreen_Height-SCREEN_NavigationBarHeight-_contentHeight)/2.0, contentW, _contentHeight);
    
    scrollView.frame = CGRectMake(0, 0, kScreen_Width, (kScreen_Height-SCREEN_NavigationBarHeight-_contentHeight)/2.0+_contentHeight);
}

-(void)cancelBtnClick{
    if (self.sendSingleViewBlock) {
        [self resignFirstResponder];
        self.sendSingleViewBlock(0,nil,nil);
        _inputTF_one.text = nil;
        _inputTF_two.text = nil;
    }
}

-(void)nextbtnCLick{
    if (self.sendSingleViewBlock) {
        [self resignFirstResponder];
        self.sendSingleViewBlock(1,_inputTF_one.text,_inputTF_two.text);
        _inputTF_one.text = nil;
        _inputTF_two.text = nil;
    }
}

@end

