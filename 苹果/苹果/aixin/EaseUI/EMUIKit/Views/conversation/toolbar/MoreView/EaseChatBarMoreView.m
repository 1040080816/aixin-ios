/************************************************************
 *  * Hyphenate CONFIDENTIAL
 * __________________
 * Copyright (C) 2016 Hyphenate Inc. All rights reserved.
 *
 * NOTICE: All information contained herein is, and remains
 * the property of Hyphenate Inc.
 * Dissemination of this information or reproduction of this material
 * is strictly forbidden unless prior written permission is obtained
 * from Hyphenate Inc.
 */

#import "EaseChatBarMoreView.h"

#define CHAT_BUTTON_SIZE 50
#define INSETS 10
#define MOREVIEW_COL 4
#define MOREVIEW_ROW 2
#define MOREVIEW_BUTTON_TAG 1000

@implementation UIView (MoreView)

- (void)removeAllSubview
{
    for (UIView *view in self.subviews) {
        [view removeFromSuperview];
    }
}

@end

@interface EaseChatBarMoreView ()<UIScrollViewDelegate>
{
    EMChatToolbarType _type;
    NSInteger _maxIndex;
    //NSInteger _roomType;
}

@property (nonatomic, strong) UIScrollView *scrollview;
@property (nonatomic, strong) UIPageControl *pageControl;

@property (nonatomic, strong) UIButton *photoButton;
@property (nonatomic, strong) UIButton *takePicButton;
@property (nonatomic, strong) UIButton *locationButton;
@property (nonatomic, strong) UIButton *videoButton;
@property (nonatomic, strong) UIButton *audioCallButton;
@property (nonatomic, strong) UIButton *videoCallButton;

@end

@implementation EaseChatBarMoreView

+ (void)initialize
{
    // UIAppearance Proxy Defaults
    EaseChatBarMoreView *moreView = [self appearance];
    moreView.moreViewBackgroundColor = [UIColor whiteColor];
}

- (instancetype)initWithFrame:(CGRect)frame type:(EMChatToolbarType)type
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
        _type = type;
        [self setupSubviewsForType:_type];
         [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(getRoomMasterValue1:) name:@"roomMaster_ChatTool" object:nil];
        [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(getRoomMasterValue2:) name:@"kefu_ChatTool" object:nil];
    }
    return self;
}
- (instancetype)initWithFrame:(CGRect)frame type:(EMChatToolbarType)type roomType:(EMChatToolbarSubType)roomType
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
        _type = type;
        _roomType = roomType;
        NSLog(@"===EMChatToolbarTypeGroup1:%d",self.roomType);
        [self setupSubviewsForType:_type];
        [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(getRoomMasterValue1:) name:@"roomMaster_ChatTool" object:nil];
        [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(getRoomMasterValue2:) name:@"kefu_ChatTool" object:nil];
    }
    return self;
}

-(void)getRoomMasterValue1:(NSNotification *)not{

//     NSString *roommasterName = not.userInfo[@"value"];
//     //NSString *roomType = not.userInfo[@"value1"];
//     self.roomMasterName = roommasterName;
//     //self.roomType = roomType;
//     [_scrollview removeFromSuperview];
}
-(void)getRoomMasterValue2:(NSNotification *)not{
//    NSString *roomType1 = not.userInfo[@"username"];
//
//    self.chatUserName = roomType1;
//    [_scrollview removeFromSuperview];
}
- (void)setupSubviewsForType:(EMChatToolbarType)type
{
    
    //self.backgroundColor = [UIColor clearColor];
    self.accessibilityIdentifier = @"more_view";
    
    _scrollview = [[UIScrollView alloc] init];
    _scrollview.pagingEnabled = YES;
    _scrollview.showsHorizontalScrollIndicator = NO;
    _scrollview.showsVerticalScrollIndicator = NO;
    _scrollview.delegate = self;
    [self addSubview:_scrollview];
    
    _pageControl = [[UIPageControl alloc] init];
    _pageControl.currentPage = 0;
    _pageControl.numberOfPages = 1;
    [self addSubview:_pageControl];
    
    CGFloat insets = (self.frame.size.width - 4 * CHAT_BUTTON_SIZE) / 5;
    
    _maxIndex = 2;
    CGRect frame = self.frame;
    NSLog(@"===EMChatToolbarTypeGroup:%d",self.roomType);
    if (type == EMChatToolbarTypeGroup) {
        int btnCount = 0;
        
//        UIButton * chongzhiBtn =[UIButton buttonWithType:UIButtonTypeCustom];
//        [chongzhiBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
////        [chongzhiBtn addTarget:self action:@selector(takePicAction) forControlEvents:UIControlEventTouchUpInside];
//        [chongzhiBtn setImage:[UIImage imageNamed:@"chongz"] forState:UIControlStateNormal];
//        chongzhiBtn.tag = MOREVIEW_BUTTON_TAG + 2;
////        [_scrollview addSubview:chongzhiBtn];
//        UILabel *chongzhiLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
//        chongzhiLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
//        chongzhiLab.text = @"充值";
//        chongzhiLab.textAlignment = NSTextAlignmentCenter;
//        chongzhiLab.font = [UIFont systemFontOfSize:13];
////        [_scrollview addSubview:chongzhiLab];
//        btnCount++;
//        
//        UIButton * tixianBtn =[UIButton buttonWithType:UIButtonTypeCustom];
//        tixianBtn.accessibilityIdentifier = @"image";
//        [tixianBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
//        [tixianBtn setImage:[UIImage imageNamed:@"tixian"] forState:UIControlStateNormal];
////        [tixianBtn addTarget:self action:@selector(photoAction) forControlEvents:UIControlEventTouchUpInside];
//        tixianBtn.tag = MOREVIEW_BUTTON_TAG;
//        [_scrollview addSubview:tixianBtn];
//        UILabel *tixianLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
//        tixianLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
//        tixianLab.text = @"提现";
//        tixianLab.font = [UIFont systemFontOfSize:13];
//        tixianLab.textAlignment = NSTextAlignmentCenter;
//        [_scrollview addSubview:tixianLab];
//        btnCount++;
//        
//        UIButton * kefuBtn =[UIButton buttonWithType:UIButtonTypeCustom];
//        kefuBtn.accessibilityIdentifier = @"image";
//        [kefuBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
//        [kefuBtn setImage:[UIImage imageNamed:@"kefu"] forState:UIControlStateNormal];
////        [kefuBtn addTarget:self action:@selector(photoAction) forControlEvents:UIControlEventTouchUpInside];
//        kefuBtn.tag = MOREVIEW_BUTTON_TAG;
//        [_scrollview addSubview:kefuBtn];
//        UILabel *kefuLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
//        kefuLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
//        [_scrollview addSubview:kefuLab];
//        kefuLab.font = [UIFont systemFontOfSize:13];
//        kefuLab.textAlignment = NSTextAlignmentCenter;
//        kefuLab.text = @"客服";
//        
//        frame.size.height = (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE + 40;
    }
    else
    {
        _takePicButton =[UIButton buttonWithType:UIButtonTypeCustom];
        [_takePicButton setFrame:CGRectMake(insets, 10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [_takePicButton addTarget:self action:@selector(takePicAction) forControlEvents:UIControlEventTouchUpInside];
        [_takePicButton setImage:[UIImage imageNamed:@"pais"] forState:UIControlStateNormal];
        _takePicButton.tag = MOREVIEW_BUTTON_TAG + 2;
        [_scrollview addSubview:_takePicButton];
        UILabel *label3 = [[UILabel alloc]initWithFrame:CGRectMake(insets*0.5, 10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE +insets, 30)];
        label3.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        label3.text = @"拍照";
        label3.textAlignment = NSTextAlignmentCenter;
        label3.font = [UIFont systemFontOfSize:13];
        [_scrollview addSubview:label3];
        
        _photoButton =[UIButton buttonWithType:UIButtonTypeCustom];
        _photoButton.accessibilityIdentifier = @"image";
        [_photoButton setFrame:CGRectMake(insets * 2 + CHAT_BUTTON_SIZE * 1, 10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [_photoButton setImage:[UIImage imageNamed:@"zhaop"] forState:UIControlStateNormal];
        [_photoButton addTarget:self action:@selector(photoAction) forControlEvents:UIControlEventTouchUpInside];
        _photoButton.tag = MOREVIEW_BUTTON_TAG;
        [_scrollview addSubview:_photoButton];
        UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(insets * 1.5 + CHAT_BUTTON_SIZE *1, 10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        label1.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        label1.text = @"图片";
        label1.textAlignment = NSTextAlignmentCenter;
        label1.font = [UIFont systemFontOfSize:13];
        [_scrollview addSubview:label1];
        
        UIButton *transferAccounts = [UIButton buttonWithType:UIButtonTypeCustom];
        [transferAccounts setFrame:CGRectMake(insets * 3 + CHAT_BUTTON_SIZE * 2, 10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [transferAccounts setImage:[UIImage imageNamed:@"zhuan"] forState:UIControlStateNormal];
        [transferAccounts addTarget:self action:@selector(tranforMoney) forControlEvents:UIControlEventTouchUpInside];
        transferAccounts.tag = MOREVIEW_BUTTON_TAG ;
        [_scrollview addSubview:transferAccounts];
        UILabel *label2 = [[UILabel alloc]initWithFrame:CGRectMake(insets * 2.5 + CHAT_BUTTON_SIZE * 2, 10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets, 30)];
        label2.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        label2.text = @"转账";
        label2.textAlignment = NSTextAlignmentCenter;
        label2.font = [UIFont systemFontOfSize:13];
        [_scrollview addSubview:label2];

        UIButton *hongbaoButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [hongbaoButton setFrame:CGRectMake(insets * 4 + CHAT_BUTTON_SIZE * 3, 10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [hongbaoButton setImage:[UIImage imageNamed:@"img_TransferMoney"] forState:UIControlStateNormal];
        [hongbaoButton addTarget:self action:@selector(tranforMoneyHistory) forControlEvents:UIControlEventTouchUpInside];
        hongbaoButton.tag = MOREVIEW_BUTTON_TAG + 1;
        [_scrollview addSubview:hongbaoButton];
        UILabel *label4 = [[UILabel alloc]initWithFrame:CGRectMake(insets * 3.5 + CHAT_BUTTON_SIZE * 3, 10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE + insets, 30)];
        label4.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        label4.text = @"转账记录";
        label4.textAlignment = NSTextAlignmentCenter;
        label4.font = [UIFont systemFontOfSize:13];
        [_scrollview addSubview:label4];
        
        frame.size.height = CHAT_BUTTON_SIZE + 50;
    }
    
    self.frame = frame;
    _scrollview.frame = CGRectMake(0, 0, CGRectGetWidth(frame), CGRectGetHeight(frame));
    _pageControl.frame = CGRectMake(0, CGRectGetHeight(frame) - 20, CGRectGetWidth(frame), 20);
    _pageControl.hidden = _pageControl.numberOfPages<=1;
}

-(void)setCaileiArray:(NSArray *)caileiArray{
    _caileiArray = caileiArray;
    [self.scrollview removeAllSubview];
    CGRect frame = self.frame;
    NSLog(@"===EMChatToolbarTypeGroup:%d",self.roomType);
    CGFloat insets = (self.frame.size.width - 4 * CHAT_BUTTON_SIZE) / 5;
    if (_type == EMChatToolbarTypeGroup) {
        int btnCount = 0;
        UIButton * paizhaoBtn =[UIButton buttonWithType:UIButtonTypeCustom];
        paizhaoBtn.accessibilityIdentifier = @"image";
        [paizhaoBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [paizhaoBtn setImage:[UIImage imageNamed:@"pais"] forState:UIControlStateNormal];
        [paizhaoBtn addTarget:self action:@selector(takePicAction) forControlEvents:UIControlEventTouchUpInside];
        [_scrollview addSubview:paizhaoBtn];
        UILabel *paizhaoLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        paizhaoLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        paizhaoLab.text = @"拍照";
        paizhaoLab.font = [UIFont systemFontOfSize:13];
        paizhaoLab.textAlignment = NSTextAlignmentCenter;
        [_scrollview addSubview:paizhaoLab];
        btnCount++;
        
        UIButton * picBtn =[UIButton buttonWithType:UIButtonTypeCustom];
        picBtn.accessibilityIdentifier = @"image";
        [picBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [picBtn setImage:[UIImage imageNamed:@"zhaop"] forState:UIControlStateNormal];
        [picBtn addTarget:self action:@selector(photoAction) forControlEvents:UIControlEventTouchUpInside];
        [_scrollview addSubview:picBtn];
        UILabel *picLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        picLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        picLab.text = @"图片";
        picLab.font = [UIFont systemFontOfSize:13];
        picLab.textAlignment = NSTextAlignmentCenter;
        [_scrollview addSubview:picLab];
        btnCount++;
        
        for (int i = 0; i<_caileiArray.count; i++) {
            NSDictionary * dict = _caileiArray[i];
            UIButton *hongbaoButton = [UIButton buttonWithType:UIButtonTypeCustom];
            [hongbaoButton setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
            hongbaoButton.tag = 100+i;
            [hongbaoButton addTarget:self action:@selector(hongbaoCLAction:) forControlEvents:UIControlEventTouchUpInside];
            hongbaoButton.layer.borderWidth = 0.5;
            hongbaoButton.layer.borderColor = DH_UIColorFromRGB(0xcccccc).CGColor;
            hongbaoButton.layer.masksToBounds = YES;
            hongbaoButton.layer.cornerRadius = 8;
            [hongbaoButton setTitle:[NSString stringWithFormat:@"%@",dict[@"amount"]] forState:0];
            [hongbaoButton setTitleColor:DH_UIColorFromRGB(0x6e7377) forState:0];
            hongbaoButton.titleLabel.font = [UIFont boldSystemFontOfSize:28];
            hongbaoButton.backgroundColor = [UIColor whiteColor];
            [_scrollview addSubview:hongbaoButton];
            UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
            label1.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
            label1.text = @"踩雷红包";
            label1.textAlignment = NSTextAlignmentCenter;
            label1.font = [UIFont systemFontOfSize:13];
            [_scrollview addSubview:label1];
            btnCount++;
        }

        // 带惩罚红包
        UIButton *punishBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [punishBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE)];
        [punishBtn addTarget:self action:@selector(hongbaoAction1) forControlEvents:UIControlEventTouchUpInside];
        punishBtn.layer.borderWidth = 0.5;
        punishBtn.layer.borderColor = DH_UIColorFromRGB(0xcccccc).CGColor;
        punishBtn.layer.masksToBounds = YES;
        punishBtn.layer.cornerRadius = 8;
        [punishBtn setTitle:@"带惩罚" forState:0];
        [punishBtn setTitleColor:DH_UIColorFromRGB(0x6e7377) forState:0];
        punishBtn.titleLabel.font = [UIFont boldSystemFontOfSize:18];
        punishBtn.backgroundColor = [UIColor whiteColor];
        [_scrollview addSubview:punishBtn];
        UILabel *punishLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets, 30)];
        punishLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        punishLab.text = @"带惩罚红包";
        punishLab.textAlignment = NSTextAlignmentCenter;
        punishLab.font = [UIFont systemFontOfSize:13];
        [_scrollview addSubview:punishLab];
        btnCount++;

        // 不带惩罚红包
        UIButton *noPushBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [noPushBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE)];
        [noPushBtn addTarget:self action:@selector(hongbaoAction) forControlEvents:UIControlEventTouchUpInside];
        noPushBtn.layer.borderWidth = 0.5;
        noPushBtn.layer.borderColor = DH_UIColorFromRGB(0xcccccc).CGColor;
        noPushBtn.layer.masksToBounds = YES;
        noPushBtn.layer.cornerRadius = 8;
        [noPushBtn setTitle:@"不带惩罚" forState:0];
        [noPushBtn setTitleColor:DH_UIColorFromRGB(0x6e7377) forState:0];
        noPushBtn.titleLabel.font = [UIFont boldSystemFontOfSize:18];
        noPushBtn.backgroundColor = [UIColor whiteColor];
        [_scrollview addSubview:noPushBtn];
        UILabel *noPushLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets, 30)];
        noPushLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        noPushLab.text = @"不带惩罚红包";
        noPushLab.textAlignment = NSTextAlignmentCenter;
        noPushLab.font = [UIFont systemFontOfSize:13];
        [_scrollview addSubview:noPushLab];
        btnCount++;

        UIButton * chongzhiBtn =[UIButton buttonWithType:UIButtonTypeCustom];
        [chongzhiBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [chongzhiBtn addTarget:self action:@selector(chongzhiAction:) forControlEvents:UIControlEventTouchUpInside];
        [chongzhiBtn setImage:[UIImage imageNamed:@"chongzhi"] forState:UIControlStateNormal];
//        chongzhiBtn.tag = MOREVIEW_BUTTON_TAG + 2;
        [_scrollview addSubview:chongzhiBtn];
        UILabel *chongzhiLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        chongzhiLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        chongzhiLab.text = @"充值";
        chongzhiLab.textAlignment = NSTextAlignmentCenter;
        chongzhiLab.font = [UIFont systemFontOfSize:13];
        [_scrollview addSubview:chongzhiLab];
        btnCount++;
        
        UIButton * tixianBtn =[UIButton buttonWithType:UIButtonTypeCustom];
        tixianBtn.accessibilityIdentifier = @"image";
        [tixianBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [tixianBtn setImage:[UIImage imageNamed:@"tixian"] forState:UIControlStateNormal];
        [tixianBtn addTarget:self action:@selector(tixianAction:) forControlEvents:UIControlEventTouchUpInside];
//        tixianBtn.tag = MOREVIEW_BUTTON_TAG;
        [_scrollview addSubview:tixianBtn];
        UILabel *tixianLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        tixianLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        tixianLab.text = @"提现";
        tixianLab.font = [UIFont systemFontOfSize:13];
        tixianLab.textAlignment = NSTextAlignmentCenter;
        [_scrollview addSubview:tixianLab];
        btnCount++;
        
        UIButton * zdBtn =[UIButton buttonWithType:UIButtonTypeCustom];
        zdBtn.accessibilityIdentifier = @"image";
        [zdBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [zdBtn setImage:[UIImage imageNamed:@"zhangdan"] forState:UIControlStateNormal];
        [zdBtn addTarget:self action:@selector(zdAction) forControlEvents:UIControlEventTouchUpInside];
//        zdBtn.tag = MOREVIEW_BUTTON_TAG;
        [_scrollview addSubview:zdBtn];
        UILabel *zdLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        zdLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        [_scrollview addSubview:zdLab];
        zdLab.font = [UIFont systemFontOfSize:13];
        zdLab.textAlignment = NSTextAlignmentCenter;
        zdLab.text = @"账单";
        btnCount++;
        
        UIButton * kefuBtn =[UIButton buttonWithType:UIButtonTypeCustom];
        kefuBtn.accessibilityIdentifier = @"image";
        [kefuBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [kefuBtn setImage:[UIImage imageNamed:@"rengcz"] forState:UIControlStateNormal];
        [kefuBtn addTarget:self action:@selector(kefuAction:) forControlEvents:UIControlEventTouchUpInside];
//        kefuBtn.tag = MOREVIEW_BUTTON_TAG;
        [_scrollview addSubview:kefuBtn];
        UILabel *kefuLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        kefuLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        [_scrollview addSubview:kefuLab];
        kefuLab.font = [UIFont systemFontOfSize:13];
        kefuLab.textAlignment = NSTextAlignmentCenter;
        kefuLab.text = @"人工充值";
        btnCount++;
        
        UIButton * lxBtn =[UIButton buttonWithType:UIButtonTypeCustom];
        lxBtn.accessibilityIdentifier = @"image";
        [lxBtn setFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
        [lxBtn setImage:[UIImage imageNamed:@"lianxiquanzhu"] forState:UIControlStateNormal];
        [lxBtn addTarget:self action:@selector(lxAction:) forControlEvents:UIControlEventTouchUpInside];
//        kefuBtn.tag = MOREVIEW_BUTTON_TAG;
        [_scrollview addSubview:lxBtn];
        UILabel *lxLab = [[UILabel alloc]initWithFrame:CGRectMake((btnCount%4)*(insets+CHAT_BUTTON_SIZE) + insets*0.5, (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE, CHAT_BUTTON_SIZE+insets , 30)];
        lxLab.textColor = [UIColor colorWithRed:91/255.0 green:96/255.0 blue:100/255.0 alpha:1.0];
        [_scrollview addSubview:lxLab];
        lxLab.font = [UIFont systemFontOfSize:13];
        lxLab.textAlignment = NSTextAlignmentCenter;
        lxLab.text = @"联系群主";
        
        frame.size.height = (btnCount/4)*(CHAT_BUTTON_SIZE+40)+10+CHAT_BUTTON_SIZE + 40;
    }
    self.frame = frame;
    _scrollview.frame = CGRectMake(0, 0, CGRectGetWidth(frame), CGRectGetHeight(frame));
    _pageControl.frame = CGRectMake(0, CGRectGetHeight(frame) - 20, CGRectGetWidth(frame), 20);
    _pageControl.hidden = _pageControl.numberOfPages<=1;
}

- (void)insertItemWithImage:(UIImage *)image highlightedImage:(UIImage *)highLightedImage title:(NSString *)title
{
    CGFloat insets = (self.frame.size.width - MOREVIEW_COL * CHAT_BUTTON_SIZE) / 5;
    CGRect frame = self.frame;
    _maxIndex++;
    NSInteger pageSize = MOREVIEW_COL*MOREVIEW_ROW;
    NSInteger page = _maxIndex/pageSize;
    NSInteger row = (_maxIndex%pageSize)/MOREVIEW_COL;
    NSInteger col = _maxIndex%MOREVIEW_COL;
    UIButton *moreButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreButton setFrame:CGRectMake(page * CGRectGetWidth(self.frame) + insets * (col + 1) + CHAT_BUTTON_SIZE * col, INSETS + INSETS * 2 * row + CHAT_BUTTON_SIZE * row, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
    [moreButton setImage:image forState:UIControlStateNormal];
    [moreButton setImage:highLightedImage forState:UIControlStateHighlighted];
    [moreButton addTarget:self action:@selector(moreAction:) forControlEvents:UIControlEventTouchUpInside];
    moreButton.tag = MOREVIEW_BUTTON_TAG+_maxIndex;
    [_scrollview addSubview:moreButton];
    [_scrollview setContentSize:CGSizeMake(CGRectGetWidth(self.frame) * (page + 1), CGRectGetHeight(self.frame))];
    [_pageControl setNumberOfPages:page + 1];
    if (_maxIndex >=5) {
        frame.size.height = 150;
        _scrollview.frame = CGRectMake(0, 0, CGRectGetWidth(frame), CGRectGetHeight(frame));
        _pageControl.frame = CGRectMake(0, CGRectGetHeight(frame) - 20, CGRectGetWidth(frame), 20);
    }
    self.frame = frame;
    _pageControl.hidden = _pageControl.numberOfPages<=1;
}

- (void)updateItemWithImage:(UIImage *)image highlightedImage:(UIImage *)highLightedImage title:(NSString *)title atIndex:(NSInteger)index
{
    UIView *moreButton = [_scrollview viewWithTag:MOREVIEW_BUTTON_TAG+index];
    if (moreButton && [moreButton isKindOfClass:[UIButton class]]) {
        [(UIButton*)moreButton setImage:image forState:UIControlStateNormal];
        [(UIButton*)moreButton setImage:highLightedImage forState:UIControlStateHighlighted];
    }
}

- (void)removeItematIndex:(NSInteger)index
{
    UIView *moreButton = [_scrollview viewWithTag:MOREVIEW_BUTTON_TAG+index];
    if (moreButton && [moreButton isKindOfClass:[UIButton class]]) {
        [self _resetItemFromIndex:index];
        [moreButton removeFromSuperview];
    }
}

#pragma mark - private

- (void)_resetItemFromIndex:(NSInteger)index
{
    CGFloat insets = (self.frame.size.width - MOREVIEW_COL * CHAT_BUTTON_SIZE) / 5;
    CGRect frame = self.frame;
    for (NSInteger i = index + 1; i<_maxIndex + 1; i++) {
        UIView *moreButton = [_scrollview viewWithTag:MOREVIEW_BUTTON_TAG+i];
        if (moreButton && [moreButton isKindOfClass:[UIButton class]]) {
            NSInteger moveToIndex = i - 1;
            NSInteger pageSize = MOREVIEW_COL*MOREVIEW_ROW;
            NSInteger page = moveToIndex/pageSize;
            NSInteger row = (moveToIndex%pageSize)/MOREVIEW_COL;
            NSInteger col = moveToIndex%MOREVIEW_COL;
            [moreButton setFrame:CGRectMake(page * CGRectGetWidth(self.frame) + insets * (col + 1) + CHAT_BUTTON_SIZE * col, INSETS + INSETS * 2 * row + CHAT_BUTTON_SIZE * row, CHAT_BUTTON_SIZE , CHAT_BUTTON_SIZE)];
            moreButton.tag = MOREVIEW_BUTTON_TAG+moveToIndex;
            [_scrollview setContentSize:CGSizeMake(CGRectGetWidth(self.frame) * (page + 1), CGRectGetHeight(self.frame))];
            [_pageControl setNumberOfPages:page + 1];
        }
    }
    _maxIndex--;
    if (_maxIndex >=5) {
        frame.size.height = 150;
    } else {
        frame.size.height = 80;
    }
    self.frame = frame;
    _scrollview.frame = CGRectMake(0, 0, CGRectGetWidth(frame), CGRectGetHeight(frame));
    _pageControl.frame = CGRectMake(0, CGRectGetHeight(frame) - 20, CGRectGetWidth(frame), 20);
    _pageControl.hidden = _pageControl.numberOfPages<=1;
}

#pragma setter
//- (void)setMoreViewColumn:(NSInteger)moreViewColumn
//{
//    if (_moreViewColumn != moreViewColumn) {
//        _moreViewColumn = moreViewColumn;
//        [self setupSubviewsForType:_type];
//    }
//}
//
//- (void)setMoreViewNumber:(NSInteger)moreViewNumber
//{
//    if (_moreViewNumber != moreViewNumber) {
//        _moreViewNumber = moreViewNumber;
//        [self setupSubviewsForType:_type];
//    }
//}

- (void)setMoreViewBackgroundColor:(UIColor *)moreViewBackgroundColor
{
    _moreViewBackgroundColor = moreViewBackgroundColor;
    if (_moreViewBackgroundColor) {
        [self setBackgroundColor:_moreViewBackgroundColor];
    }
}

/*
- (void)setMoreViewButtonImages:(NSArray *)moreViewButtonImages
{
    _moreViewButtonImages = moreViewButtonImages;
    if ([_moreViewButtonImages count] > 0) {
        for (UIView *view in self.subviews) {
            if ([view isKindOfClass:[UIButton class]]) {
                UIButton *button = (UIButton *)view;
                if (button.tag < [_moreViewButtonImages count]) {
                    NSString *imageName = [_moreViewButtonImages objectAtIndex:button.tag];
                    [button setImage:[UIImage imageNamed:imageName] forState:UIControlStateNormal];
                }
            }
        }
    }
}

- (void)setMoreViewButtonHignlightImages:(NSArray *)moreViewButtonHignlightImages
{
    _moreViewButtonHignlightImages = moreViewButtonHignlightImages;
    if ([_moreViewButtonHignlightImages count] > 0) {
        for (UIView *view in self.subviews) {
            if ([view isKindOfClass:[UIButton class]]) {
                UIButton *button = (UIButton *)view;
                if (button.tag < [_moreViewButtonHignlightImages count]) {
                    NSString *imageName = [_moreViewButtonHignlightImages objectAtIndex:button.tag];
                    [button setImage:[UIImage imageNamed:imageName] forState:UIControlStateHighlighted];
                }
            }
        }
    }
}*/

#pragma mark - UIScrollViewDelegate

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView
{
    CGPoint offset =  scrollView.contentOffset;
    if (offset.x == 0) {
        _pageControl.currentPage = 0;
    } else {
        int page = offset.x / CGRectGetWidth(scrollView.frame);
        _pageControl.currentPage = page;
    }
}

#pragma mark - action

//转账
- (void)tranforMoney
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewTranforMoneyAction:)]) {
        [_delegate moreViewTranforMoneyAction:self];
    }
}
//转账记录
- (void)tranforMoneyHistory
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewTranforMoneyHistoryAction:)]) {
        [_delegate moreViewTranforMoneyHistoryAction:self];
    }
}
//不是惩罚红包
- (void)RedPackageNoPush
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewRedPackageNoPushAction:)]) {
        [_delegate moreViewRedPackageNoPushAction:self];
    }
}
- (void)takePicAction{
    if(_delegate && [_delegate respondsToSelector:@selector(moreViewTakePicAction:)]){
        [_delegate moreViewTakePicAction:self];
    }
}

-   (void)zdAction
{
    if(_delegate && [_delegate respondsToSelector:@selector(moreViewZDAction:)]){
        [_delegate moreViewZDAction:self];
    }
}

- (void)photoAction
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewPhotoAction:)]) {
        [_delegate moreViewPhotoAction:self];
    }
}
//群发带惩罚的红包
- (void)hongbaoAction
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewHongBaoNoPushAction:)]) {
        [_delegate moreViewHongBaoNoPushAction:self];
    }

}

//群里发不带惩罚的红包
-(void)hongbaoAction1{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewHongBaoAction:)]) {
        [_delegate moreViewHongBaoAction:self];
    }
}
- (void)locationAction
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewLocationAction:)]) {
        [_delegate moreViewLocationAction:self];
    }
}

- (void)takeAudioCallAction
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewAudioCallAction:)]) {
        [_delegate moreViewAudioCallAction:self];
    }
}

- (void)takeVideoCallAction
{
    if (_delegate && [_delegate respondsToSelector:@selector(moreViewVideoCallAction:)]) {
        [_delegate moreViewVideoCallAction:self];
    }
}

- (void)moreAction:(id)sender
{
    UIButton *button = (UIButton*)sender;
    if (button && _delegate && [_delegate respondsToSelector:@selector(moreView:didItemInMoreViewAtIndex:)]) {
        [_delegate moreView:self didItemInMoreViewAtIndex:button.tag-MOREVIEW_BUTTON_TAG];
    }
}
//发多雷红包
-(void)hongbaoCLAction:(UIButton *)btn{
    
    if (btn && _delegate && [_delegate respondsToSelector:@selector(hongbaoCLAction:withIdx:)]) {
        [_delegate hongbaoCLAction:self withIdx:btn.tag-100];
    }
}
//充值
-(void)chongzhiAction:(UIButton *)btn{
    if (btn && _delegate && [_delegate respondsToSelector:@selector(chongzhiAction:)]) {
        [_delegate chongzhiAction:self];
    }
}
//提现
-(void)tixianAction:(UIButton *)btn{
    if (btn && _delegate && [_delegate respondsToSelector:@selector(tixianAction:)]) {
        [_delegate tixianAction:self];
    }
}
//客服
-(void)kefuAction:(UIButton *)btn{
    if (btn && _delegate && [_delegate respondsToSelector:@selector(kefuAction:)]) {
        [_delegate kefuAction:self];
    }
}
//联系
-(void)lxAction:(UIButton *)btn{
    if (btn && _delegate && [_delegate respondsToSelector:@selector(lianxiAction:)]) {
        [_delegate lianxiAction:self];
    }
}

@end
