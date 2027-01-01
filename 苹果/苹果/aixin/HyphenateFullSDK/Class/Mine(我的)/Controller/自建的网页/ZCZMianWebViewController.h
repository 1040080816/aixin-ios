//
//  ZCZMianWebViewController.h
//  hongbao
//
//  Created by admin on 2017/12/26.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"
#import <WebKit/WebKit.h>


@interface ZCZMianWebViewController : BaseViewController

//@property (nonatomic,strong) NSString *urlStr;

@property (strong, nonatomic) WKWebView *webView;

/** 房间专属充值页链接，为空则使用全局充值链接 */
@property (nonatomic,copy) NSString *customRechargeUrl;

@end
