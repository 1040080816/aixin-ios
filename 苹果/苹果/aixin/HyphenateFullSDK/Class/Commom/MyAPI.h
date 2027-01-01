//
//  MyAPI.h
//  RedPackage
//
//  Created by luoping on 2017/1/22.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MyBaseAPI.h"


typedef NS_ENUM(NSInteger,Error_Status) {
    ES_success = 0,//"成功";
    ES_redAlreadlyGrabEnd = 1,//包已抢完;
    ES_sendPhoneCode_fail = -1,//"发送手机验证码失败"（请求失败）;
    ES_phoneFormat_fail = -2,//"手机格式错误";
    ES_phoneCode_fail = -3,//"手机验证码错误";
    ES_psdFormat_fail = -4,//"密码由英文字母或者数字组成，并且长度在6-18个字符之间";
    ES_phone_repetition = -5,//"手机号重复";
    ES_phoneOrPsd_error = -6,//"用户名或者密码错误";
    ES_winXin_error = -7,//"微信号重复";
    ES_unLogin = -8,//"未登录";
    ES_length_less =  -9,//"长度错误";
    ES_fileType_error = -10,//"文件类型错误";
    ES_file_moreLarge = -11,//"文件太大";
    ES_file_noEmpty = -12,//"文件不能为空";
    ES_recommend_mustAgent = -13,//"推荐人必须是代理";
    ES_parameter_incomplete = -14,//"参数不完整";
    ES_withoutPermission = -15,//"无权限";
    ES_not_againAdd = -16,//"无需重复添加";
    ES_psd_error = -17,//"密码错误";
    ES_not_againSign = -18,//"无需重复签到";
    ES_nunderbalance = -19,//"账号余额不足";
    ES_psd_noSetting = -20,//"请设置支付密码";
    ES_payPsd_error = -21,//"支付密码有误";
    ES_user_noUse = -22,//"用户被禁用";
    ES_red_returned = -23,//"红包已退回";
    ES_red_grabbed = -24,//"已抢过红包";
    ES_red_notGrabbed = 25,//"未抢过红包";
    ES_red_participateGrabbed = -26,//"参与抢红包";
    ES_red_notParticipateGrabbed = -27,//"未参与抢红包";
    ES_red_beOverdue = -28//"红包过期";
};

//0"成功";
//-1"发送手机验证码失败"（请求失败）;
//-2"手机格式错误";
//-3"手机验证码错误";
//-4"密码由英文字母或者数字组成，并且长度在6-18个字符之间";
//-5"手机号重复";
//-6"用户名或者密码错误";
//-7"微信号重复";
//-8"未登录";
//-9"长度错误";
//-10"文件类型错误";
//-11"文件太大";
//-12"文件不能为空";
//-13"推荐人必须是代理";
//-14"参数不完整";
//-15"无权限";
//-16"无需重复添加";
//-17"密码错误";
//-18"无需重复签到";
//-19"账号余额不足";
//-20"请设置支付密码";
//-21"支付密码有误";
//-22"用户被禁用";
//-23"红包已退回";
//-24"已抢过红包";
//25"未抢过红包";
//-26"参与抢红包";
//-27"未参与抢红包";


typedef void(^SUCCESS_BLOCK)(NSURLSessionDataTask *data,id json);
typedef void(^FAIL_BLOCK)(NSURLSessionDataTask *data,NSError *error);
typedef void(^FAILURE_BLOCK)(NSError * _Nonnull error);
@interface MyAPI : NSObject

#pragma mark - 提交错误记录的接口
+(NSURLSessionDataTask *)AppSubmitLoginErrLogWithParam:(NSDictionary *)params  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;

//注册
+(void)AppRegisterWithPhone:(NSString *)phone WithPassword:(NSString *)password WithAuthCode:(NSString*)authCode WithInviteCode:(NSString*)inviteCode WithnickName:(NSString *)nickName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;

//获取验证码
+(void)AppGetPhoneCodeWithPhone:(NSString*)phone WithMark:(NSString *)mark WithCaptcha:(NSString *)captcha WithRandoms:(NSString *)randoms WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取fir中应用的信息
+(NSURLSessionDataTask *)AppFirGetDetailDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取fir中download_token
+(NSURLSessionDataTask *)AppFirGetDownloadTokenWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILUR;
#pragma mark - 获取fir中下载链接
+(NSURLSessionDataTask *)AppFirGetlatestVersionWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//登录
+(void)AppLoginWithUsername :(NSString *)username WithPassword:(NSString *)password WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
+(void)AppRegisterAccountWithAccount:(NSString *)account WithPassword:(NSString *)password WithCaptcha:(NSString *)captcha WithRandom:(NSString *)random WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//修改昵称
+(void)AppChangeNickName:(NSString*)nickName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
+(void)AppUpdateProfileWithParams:(NSDictionary *)params WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
+(void)AppTodayRedPacketStatsWithHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//修改手机号
+(NSURLSessionDataTask *)AppChangePhone:(NSString *)phone WithCode:(NSString *)code WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//修改密码
+(void)AppChangeNewPassWord:(NSString*)newPassword WithOldPassWord :(NSString *)oldpd WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//上传和修改头像
+(NSURLSessionDataTask *)AppChangeHeadImageWithUser_headimgurl:(NSData*)user_headimgurl  WithloginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//创建房间
+(NSURLSessionDataTask *)AppCreateRoomWithName:(NSString *)name WithbagAmount:(NSString *)bagAmount WithMoney:(NSString *)money  WithPunishmentMoney:(NSString *)punishmentMoney WithIsWelfare:(NSString *)isWelfare WithHomeType:(NSString *)type WithWelfareType:(NSString *)welfareType withPunishType:(NSInteger)punishType WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 创建房间---！！！
+(NSURLSessionDataTask *)AppCreateHomeWithName:(NSString *)name withType:(NSString *)type WithbagAmount:(NSString *)amount  withOdds:(NSString *)odds WithPunishType:(NSString *)punishType WithPassword:(NSString *)password WithMoneyMin:(NSString *)moneyMin WithMoneyMax:(NSString *)moneyMax WithRoomBossId:(NSString *)roomBossId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 支付宝信息添加---！！！
+(void)AppAlipayCreateWithNum:(NSString *)alipayNum WithName:(NSString *)name WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 银行卡信息添加---！！！
+(void)AppBankCreateWithBankName:(NSString *)bankName WithName:(NSString *)name WithCardNo:(NSString *)cardNo WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;

#pragma mark - 支付宝认证后  提现---！！！
+(void)AppWithdrawalsWithNum:(NSString *)alipayNum WithName:(NSString *)name WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 修改房间---！！！
+(NSURLSessionDataTask *)AppChangeHomeWithHuanxinGroupId:(NSString *)huanxinGroupId  withNotice:(NSString *)notice WithName:(NSString *)name withType:(NSString *)type WithbagAmount:(NSString *)amount  withOdds:(NSString *)odds WithPunishType:(NSString *)punishType WithPassword:(NSString *)password WithMoneyMin:(NSString *)moneyMin WithMoneyMax:(NSString *)moneyMax WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 修改房间
+(NSURLSessionDataTask *)AppChangeRoomWithName:(NSString *)name WithbagAmount:(NSString *)bagAmount WithMoney:(NSString *)money  WithPunishmentMoney:(NSString *)punishmentMoney WithIsWelfare:(NSString *)isWelfare WithHomeType:(NSString *)type WithWelfareType:(NSString *)welfareType withPunishType:(NSInteger)punishType withHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 修改房间-公告
+(NSURLSessionDataTask *)AppChangeRoomWithNotice:(NSString *)notice  withHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
+(NSURLSessionDataTask *)AppUpdateRoomInfoWithName:(NSString *)name withNotice:(NSString *)notice withRoomImg:(NSString *)roomImg withHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
// 个人中心
+(NSURLSessionDataTask *)AppPeopleCenterWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//获取房卡
+(NSURLSessionDataTask *)AppGetRoomCardWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//购买房卡
+(NSURLSessionDataTask *)AppBuyCardWithCardId:(NSString *)cardId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
// 用户房卡信息
+(NSURLSessionDataTask *)AppUserRoomCardWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取所有字典数据
+(NSURLSessionDataTask *)AppGetAllDicDataSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 分享成功后获得积分
+(NSURLSessionDataTask *)AppShareSuccessAfterActionWithType:(NSString *)type SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取特定的字典数据
+(NSURLSessionDataTask *)AppGetOnlyOneDicWithParentCode:(NSString *)parentCode WithItemCode:(NSString *)itemCode DataSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//获取当前App所有房间
+(NSURLSessionDataTask *)AppGetAllRoomWithPage:(NSString *)page Withtype:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 添加新成员到房间
+(void)AppJoinRoomWithGroupId:(NSString *)groupId withPassword:(NSString *)password  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;

//发红包

#pragma mark - 发红包--新的
+(NSURLSessionDataTask *)AppSendRed_huanxinGroupId:(NSString *)huanxinGroupId WithPayPassword:(NSString *)payPassword WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;

#pragma mark - 发红包--新的--踩雷
+(NSURLSessionDataTask *)AppSendRayRed_huanxinGroupId:(NSString *)huanxinGroupId WithPayPassword:(NSString *)payPassword WithRayPointStr:(NSString *)rayPointStr WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;

#pragma mark - 抢红包过滤
+(void)AppRabFilterWithRedBagId:(NSString *)redBagId WithloginName:(NSString *)loginName WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取红包详情
+(void)AppRabGetDetailWithRedBagId:(NSString *)redBagId WithloginName:(NSString *)loginName WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 抢红包
+(void)AppRabRedPackagerWithRedBagId:(NSString *)redBagId WithloginName:(NSString *)loginName WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//查看房间
+(void)AppGetRoomInfoWithRoomId:(NSString *)roomId WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//续费
+(NSURLSessionDataTask *)AppRenewWithRoomId:(NSString *)roomId WithCardNun:(NSString *)cardNum WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
// 修改房间信息
+(NSURLSessionDataTask *)AppChageRoomInfoWithName:(NSString *)name WithbagAmount:(NSString *)bagAmount WithMoney:(NSString *)money WithPunishmentRank:(NSString *)punishmentRank WithPunishmentMoney:(NSString *)punishmentMoney WithRoomPwd :(NSString *)roomPwd WithCardNum:(NSString *)cardNum WithRoomId:(NSString *)roomid WithNotice:(NSString *)notice WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//修改房间名称
+(NSURLSessionDataTask *)AppChageRoomNameInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//修改房间公告
+(NSURLSessionDataTask *)AppChageRoomNoticeInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithNotice:(NSString *)notice WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//退出房间
+(void)AppDelCustomerWithRoomId:(NSString *)roomId  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 解散房间
+(NSURLSessionDataTask*)AppDelAllCustomerWithRoomId:(NSString *)roomId  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 改变房间消息是否可以推送
+(NSURLSessionDataTask*)AppChangeHomeMsgIsEnablePushWithHuanxinGroupId:(NSString *)huanxinGroupId withStatus:(NSString *)status WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//查询一组昵称
+(NSURLSessionDataTask*)AppgetNickNamesWithNames:(NSString *)names WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//查看别人主页
+(NSURLSessionDataTask*)AppCheckUserInfoWithName:(NSString *)name WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 转账
+(void)AppTranforMoneyWithPayPassword:(NSString *)payPassword WithFriendUserId:(NSString *)friendUserId WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
// 不带惩罚的红包
+(NSURLSessionDataTask*)AppNoPushRedPackageWithSendCustomerId:(NSString *)sendCustomerId WithGetCustomerId:(NSString*)getCustomerId WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//不带惩罚的群红包
#pragma mark - 不带惩罚的群红包---普通红包
+(NSURLSessionDataTask*)AppNoPushRedPackageQunWithHuanxinGroupId:(NSString *)huanxinGroupId WithMoney:(NSString *)money WithAmount:(NSString *)amount WithPayPassword:(NSString *)payPassword WithRemark:(NSString *)remark WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//普通个人红包过滤
+(NSURLSessionDataTask *)AppNoPushRedPackageRabFilterWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//普通红包抢包接口
+(NSURLSessionDataTask *)AppNoPushRabRedPackageWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//普通群红包过滤
+(NSURLSessionDataTask *)AppNoPushQunRedPackageRabFilterrWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//普通群红包抢包
+(NSURLSessionDataTask *)AppNoPushQunRabRedPackageWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//查看个人主页
+(NSURLSessionDataTask *)AppSeeOtherCustomerWithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;

//获取用户加入的所有房间
+(NSURLSessionDataTask *)AppGetUserJoinRoomWithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
+(NSURLSessionDataTask *)AppGetUserInviteRoomWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
+(void)AppGetRoomBossListWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
+(void)AppGetRoomNoticesWithRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//批量添加成员到房间
+(NSURLSessionDataTask *)AppBatchAddCustomerWithRoomId:(NSString *)roomid WithNames :(NSString *)names WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//轮播图
+(NSURLSessionDataTask *)AppGetBannerListWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//房间查询
+(NSURLSessionDataTask *)AppSearchWithWhereText:(NSString *)whereText WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 添加好友
+(NSURLSessionDataTask *)AppAddFriendWithFriendId:(NSString *)friendId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 删除好友
+(NSURLSessionDataTask *)AppDeleteFriendWithFriendId:(NSString *)friendId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取首页房间列表
+(void)AppGetHomeListDataWithPage:(NSString *)page WithType:(NSString *)type WithPersonal:(NSString *)personal WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取排行榜--自己的
+(NSURLSessionDataTask *)AppGetUserListDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取红包记录列表
+(void)AppRedRecordDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取房间详情
+(NSURLSessionDataTask *)AppGetHomeDetailWithRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取个人流水总收入
+(NSURLSessionDataTask *)AppPeopleIncomeWithObjectTypeStr:(NSString *)objectTypeStr withYears:(NSString *)years withRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取个人流水总收入--分条介绍
+(NSURLSessionDataTask *)AppPeopleIncomeGetAllGroupWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取日收益和月收益
+(NSURLSessionDataTask *)AppGetProfitWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 申请代理
+(NSURLSessionDataTask *)AppApplyAgencyWithApplyProxy:(NSString *)applyProxy withNickname:(NSString *)nickname withPhone:(NSString *)phone withWeixinNum:(NSString *)weixinNum withRemark:(NSString *)remark WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 一级代理审核申请
+(NSURLSessionDataTask *)AppAgencyAuditApplyRecordWithStatus:(NSString *)status withContent:(NSString *)content withUserProxyDetailId:(NSString *)userProxyDetailId  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取申请代理列表
+(NSURLSessionDataTask *)AppApplyAgencyListDataWithPage:(NSString *)page withType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取平台公告列表
+(void)AppPlatformNoticeListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取平台公告未读消息数
+(NSURLSessionDataTask *)AppPlatformNoticeListDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取收到的未审核数
+(NSURLSessionDataTask *)AppAchieveUnAduitWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取平台公告未读消息
+(NSURLSessionDataTask *)AppPlatformNoticeUnReadWithNoticeInfoId:(NSString *)noticeInfoId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取推荐会员收益（分页 人）
+(NSURLSessionDataTask *)AppRecommendIncomeListDataWithPage:(NSString *)page withDateType:(NSString *)dateType withType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 我的收益
+(void)AppRecommendIncomeListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 普通会员晋升二级代理
+(NSURLSessionDataTask *)AppPromotionAgencyActionWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取排行榜--用户列表
+(NSURLSessionDataTask *)AppGetListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 充值提现列表
+(void)AppRechargeAndWithdrawalsWithType:(NSString*)type WithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取用户红包流水
+(NSURLSessionDataTask *)AppRedWaterWithPage:(NSString *)page WithType:(NSString *)type WithObjectTypeStr:(NSString *)objectTypeStr WithYears:(NSString *)years WithDay:(NSString *)day  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取用户下级代理和用户数据
+(void)AppProxyAndUserDataWithPage:(NSString *)page WithProxy:(NSString *)proxy withSearch:(NSString *)searchPhone WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 微信登陆后，进行登录
+(NSURLSessionDataTask *)AppWXLoginSuccessWithCode:(NSString *)code SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 微信登陆失效后，可进行自动登录
+(NSURLSessionDataTask *)AppWXAutoLoginWithPhone:(NSString *)phone SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 微信登陆后，首次登陆注册
+(NSURLSessionDataTask *)AppWXRegisterWithCode:(NSString *)code WithPhone:(NSString *)phone WithInviteCode:(NSString *)inviteCode WithPhoneCode:(NSString *)phoneCode SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取用户下二级代理或者用户的数据
+(NSURLSessionDataTask *)AppGetMemberNumDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取系统蜜柑词汇和限时发言
+(NSURLSessionDataTask *)AppSystemWordInfoWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取客服列表
+(void)AppGetKeFuListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取积分列表
+(NSURLSessionDataTask *)AppGetCreditListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取积分列表
+(NSURLSessionDataTask *)AppExchangeCreditWithExchangeId:(NSString *)exchangeId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取积分兑换列表
+(NSURLSessionDataTask *)AppGetExchangeListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 获取转账记录列表
+(void)AppTransferMoneyListDataWithPage:(NSString *)page withFriendUserId:(NSString *)friendUserId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
#pragma mark - 获取所有屏蔽群
+(NSURLSessionDataTask *)AppGetAllHomeMessageIsEnablePushDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//获取用户信息
+(void)AppGetUserModelDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//添加支付密码
+(void)AppAddPayPsd:(NSString *)payPsdStr WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//修改支付密码
+(void)AppChangePayPsd:(NSString *)payPsdStr WithOldPayPsdStr:(NSString *)oldPassword WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
//忘记支付密码
+(void)AppForgetPayPsd:(NSString *)payPsdStr WithPhoneCode:(NSString *)phoneCode WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
+(void)AppForgetPayPsd:(NSString *)payPsdStr WithLoginPwd:(NSString *)loginPwd WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
+(void)AppVerifyLoginPwdWithPhone:(NSString *)phone WithPwd:(NSString *)pwd WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;

//忘记密码
+(NSURLSessionDataTask *)AppForGetPasswordWithPhone:(NSString *)phone WithpassWord:(NSString *)passWord Withcode:(NSString *)code WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;
+(void)AppForGetPasswordWithPhone:(NSString *)phone WithpassWord:(NSString *)passWord WithCaptcha:(NSString *)captcha WithRandom:(NSString *)random WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE;

#pragma mark - 签到
+(NSURLSessionDataTask *)AppSignWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 签到查询
+(NSURLSessionDataTask *)AppSignSearchWithTime:(NSString *)time WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//踩雷红包房间
+(NSURLSessionDataTask *)AppCreateRoomThunderWithName:(NSString *)name WithBagAmount:(NSString *)bagAmount WithMoney:(NSString *)money WithMultiple:(NSString *)multiple WithRoomPwd:(NSString *)roomPwd WithLoginName:(NSString *)loginName WithCardNum:(NSString *)cardNum WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//修改踩雷房间
+(NSURLSessionDataTask *)AppChangeRoomThunderWithName:(NSString *)name WithBagAmount:(NSString *)bagAmount WithMoney:(NSString *)money WithMultiple:(NSString *)multiple  WithCardNum:(NSString *)cardNum WithId:(NSString *)roomid WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//修改踩雷房间名称
+(NSURLSessionDataTask *)AppChageRoomThunderNameInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//修改踩雷房间公告
+(NSURLSessionDataTask *)AppChageRoomThunderNoticeInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithNotice:(NSString *)notice WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//发踩雷红包
+(NSURLSessionDataTask *)AppsendRedBagThunderWithId:(NSString *)roomId WithType:(NSString *)type WithbombPoint:(NSString *)bombPoint WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
+(NSURLSessionDataTask *)AppDeleteRoomPeopleWithRoomId:(NSString *)roomid WithNames :(NSString *)names WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//
+(NSURLSessionDataTask *)AppStatusWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//投诉
+(NSURLSessionDataTask *)AppComplainWithDesc:(NSString *)desc WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
#pragma mark - 投诉举报
+(NSURLSessionDataTask *)AppComplainToThePlatformWithPhone:(NSString *)phone withContent:(NSString *)content withUsername:(NSString *)username WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//获取token
+(NSURLSessionDataTask *)AppGetTokenWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//获取网址
+(NSURLSessionDataTask *)AppGetUrlWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
//微信支付
+(NSURLSessionDataTask *)AppWeiXinWithPrice:(NSString *)price WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;

+(void)AppGetRoomUserListWithRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
+(void)AppSetRoomUserRankWithRoomId:(NSString *)roomId userId:(NSString *)userId rank:(NSString *)rank WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE;
@end
