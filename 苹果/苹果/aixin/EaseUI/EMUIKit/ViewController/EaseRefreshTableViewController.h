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

#import <UIKit/UIKit.h>

/** @brief tabeleView的cell高度 */
#define KCELLDEFAULTHEIGHT 50


/**
 *  系统通知
 */
#define HX_redMsg_admin @"admin"

/**
 *  群主踢人
 */
#define HX_redMsg_shotuser @"shotuser"

/**
 *  添加房间
 */
#define HX_redMsg_addroom @"addroom"
/**
 *  成员加入房间
 */
#define HX_redMsg_adduser @"adduser"
/**
 *  成员退出房间
 */
#define HX_redMsg_deluser @"deluser"
/**
 *  成员被踢出房间
 */
#define HX_redMsg_shotuser @"shotuser"
/**
 *  修改房间名称
 */
#define HX_redMsg_rename @"rename"

/**
 *  红包消息--红包消息
 */
#define HX_redMsg @"redpacket"

/**
 *  红包消息--抢红包消息
 */
#define HX_redMsg_rab @"rab"

/**
 *  红包消息--惩罚消息
 */
#define HX_redMsg_punishment @"punishment"

/**
 *  红包消息--红包抢完消息
 */
#define HX_redMsg_rabend @"rabend"

/**
 *  红包消息--抢红包福利
 */
#define HX_redMsg_welfare @"welfare"
/**
 *  红包消息--普通群红包
 */
#define HX_redMsg_basiccrowdcbag @"basiccrowdcbag"

/**
 *  红包消息--红包超时退还
 */
#define HX_redMsg_returngo @"returngold"

/**
 *  红包消息--充值
 */
#define HX_redMsg_recharge @"recharge"

/**
 *  红包消息--注册时系统赠送
 */
#define HX_redMsg_registerMoney @"registerMoney"

/**
 *  红包消息--申请代理
 */
#define HX_redMsg_applyAudit @"applyAudit"

/**
 *  红包消息--提现审核通知
 */
#define HX_redMsg_withdrawal @"withdrawal"

/**
 *  红包消息--晋升代理
 */
#define HX_redMsg_promotion @"promotion"
/**
 *  红包消息--转账消息
 */
#define HX_redMsg_turn @"turn"

#import "ZCZHomeHXModel.h"
#import "ZCZHXExtModel.h"
/** @brief 带加载、刷新的Controller(包含UITableView) */

@interface EaseRefreshTableViewController : UIViewController<UITableViewDataSource, UITableViewDelegate>
{
    NSArray *_rightItems;
}

/** @brief 导航栏右侧BarItem */
@property (strong, nonatomic) NSArray *rightItems;
/** @brief 默认的tableFooterView */
@property (strong, nonatomic) UIView *defaultFooterView;

@property (strong, nonatomic) UITableView *tableView;

/** @brief tableView的数据源，用户UI显示 */
@property (strong, nonatomic) NSMutableArray *dataArray;

@property (strong, nonatomic) NSMutableDictionary *dataDictionary;

/** @brief 当前加载的页数 */
@property (nonatomic) int page;

/** @brief 是否启用下拉加载更多，默认为NO */
@property (nonatomic) BOOL showRefreshHeader;
/** @brief 是否启用上拉加载更多，默认为NO */
@property (nonatomic) BOOL showRefreshFooter;
/** @brief 是否显示无数据时的空白提示，默认为NO(未实现提示页面) */
@property (nonatomic) BOOL showTableBlankView;

/*!
 @method
 @brief 初始化ViewController
 @discussion
 @param style   tableView样式
 @return
 */
- (instancetype)initWithStyle:(UITableViewStyle)style;

/*!
 @method
 @brief 下拉加载更多(下拉刷新)
 @discussion
 @return
 */
- (void)tableViewDidTriggerHeaderRefresh;

/*!
 @method
 @brief 上拉加载更多
 @discussion
 @return
 */
- (void)tableViewDidTriggerFooterRefresh;

/*!
 @method
 @brief 加载结束
 @discussion 加载结束后，通过参数reload来判断是否需要调用tableView的reloadData，判断isHeader来停止加载
 @param isHeader   是否结束下拉加载(或者上拉加载)
 @param reload     是否需要重载TabeleView
 @return
 */
- (void)tableViewDidFinishTriggerHeader:(BOOL)isHeader reload:(BOOL)reload;

@end
