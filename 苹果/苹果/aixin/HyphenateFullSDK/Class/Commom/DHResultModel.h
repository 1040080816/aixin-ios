//
//  DHResultModel.h
//  sanguagongshe
//
//  Created by admin on 2017/7/27.
//  Copyright © 2017年 silence. All rights reserved.
//
//  注：此类用于将数据封装成Model，URL返回整体



@class UserInfoModel;

@interface DHResultModel : NSObject

/**
 * 请求返回的message值
 */
@property (nonatomic,copy) NSString * retMsg;

/**
 * 请求是否成功
 */
@property (nonatomic,assign) Boolean retSuccess;

/**
 * 请求返回的code值
 */
@property (nonatomic,assign) NSInteger retCode;

/**
 * 请求返回的data值
 */
@property (nonatomic,strong) id retData;

///**
// * 返回数组
// */
//@property (nonatomic,strong) NSArray * retArray;
//
///**
// * 返回字典
// */
//@property (nonatomic,strong) NSDictionary * retDictionary;
//
///**
// * 返回字符串
// */
//@property (nonatomic,copy) NSString * retString;

/**
 * 将返回数据转化成 DHResultModel 对象
 * 注：1.没有model类
 *    2.有model类,model类继承了DHResultModel,[self class]是model的类名称
 */
+(DHResultModel *)dh_setModelByData:(id)responseObject;
/**
 * 将返回数据转化成含有 Class 类型的 DHResultModel 对象
 */
+(DHResultModel *)dh_setModelByData:(id)responseObject withClass:(Class)classType;

@end

#pragma mark - Models
/**
 * 用户信息类
 */
@interface DHUserInfoModel : DHResultModel

//基本信息
@property (nonatomic,copy) NSString * userId;//
@property (nonatomic,copy) NSString * tokenKey;//tokenKey
@property (nonatomic,copy) NSString * token;//token
@property (nonatomic,copy) NSString * openid;//token
@property (nonatomic,copy) NSString * avatar;//头像地址
@property (nonatomic,copy) NSString * nickname;//昵称
@property (nonatomic,copy) NSString * mobile;//手机号
@property (nonatomic,copy) NSString * balance;//余额
@property (nonatomic,assign) NSInteger isagent;//普通用户 0， 销售商 1，销售总监 2，销售总经理 3，暗格 4
@property (nonatomic,assign) NSInteger isautonym;//1已实名
@property (nonatomic,assign) NSInteger autonymcheck;//0资料未填写 1审核中 2审核通过 -1审核失败
@property (nonatomic,copy) NSString * commission;//累计佣金
@property (nonatomic,copy) NSString * recommendcode;//推荐码
@property (nonatomic,copy) NSString * credit;//金币/积分


//把用户信息保存
-(void)saveToUSERDEFAULT;
//移除用户信息
-(void)deleteToUSERDEFAULT;
/**
 * 当前用户信息
 */
//+(DHUserInfoModel *)getCurrentUserInfo;
/**
 * 当前用户id
 */
-(NSString *)getMobileString;
/**
 * 当前用户邮箱
 */
-(NSString *)getTokenString;
/**
 * 当前认证状态
 */
-(NSString *)getNicknameString;
/**
 * 当前用户id
 */
-(NSString *)getUserIDString;

//显示
-(NSString *)getNickNameLB;
@end

@interface DHObjectListModel : DHResultModel

@property (nonatomic,assign) NSInteger pages;
@property (nonatomic,assign) NSInteger pageSize;
@property (nonatomic,assign) NSInteger pageNum;
@property (nonatomic,assign) NSInteger prePage;
@property (nonatomic,assign) NSInteger nextPage;
@property (nonatomic,assign) NSInteger isFirstPage;
@property (nonatomic,assign) NSInteger isLastPage;
@property (nonatomic,assign) NSInteger hasPreviousPage;
@property (nonatomic,assign) NSInteger hasNextPage;
@property (nonatomic,assign) NSInteger size;
@property (nonatomic,assign) NSInteger total;
@property (nonatomic,assign) NSInteger navigatePages;
@property (nonatomic,strong) NSArray * navigatepageNums;
@property (nonatomic,assign) NSInteger startRow;
@property (nonatomic,assign) NSInteger endRow;
@property (nonatomic,assign) NSInteger navigateFirstPage;
@property (nonatomic,assign) NSInteger navigateLastPage;
@property (nonatomic,strong) NSArray * list;

@end

@interface DHCommonModel : DHResultModel

@property (nonatomic,assign) CGFloat minWithdrawMoney;//提现最低额度
@property (nonatomic,copy) NSString * rechargeUrl;//充值地址
@property (nonatomic,copy) NSString * shareUrl;//分享地址
@property (nonatomic,copy) NSString * withdrawTime;//提现时间
@property (nonatomic,assign) CGFloat withdrawHandRate;//提现手续费比例
@end


