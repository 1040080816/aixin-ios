//
//  MyAPI.m
//  RedPackage
//
//  Created byn luoping on 2017/1/22.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "MyAPI.h"



@implementation MyAPI


#pragma mark - 提交错误记录的接口
+(NSURLSessionDataTask *)AppSubmitLoginErrLogWithParam:(NSDictionary *)params  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/loginErrLog/save",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

//注册
+(void)AppRegisterWithPhone:(NSString *)phone WithPassword:(NSString *)password WithAuthCode:(NSString*)authCode WithInviteCode:(NSString*)inviteCode WithnickName:(NSString *)nickName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:phone,@"phone",password,@"password",authCode,@"authCode",nickName,@"nickName",nil];
    if (inviteCode) {
        [params setObject:inviteCode forKey:@"inviteCode"];
    }
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/register",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

//获取验证码
+(void)AppGetPhoneCodeWithPhone:(NSString*)phone WithMark:(NSString *)mark WithCaptcha:(NSString *)captcha WithRandoms:(NSString *)randoms WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    //type:1注册，2忘记密码
    NSDictionary *params = @{@"phone":phone,@"type":mark,@"captcha":captcha,@"random":randoms};
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/common/getMsgCode",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

#pragma mark - 获取fir中应用的信息
+(NSURLSessionDataTask *)AppFirGetDetailDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:fir_API_id forKey:@"id"];
    [params setObject:fir_API_token forKey:@"api_token"];
    NSLog(@"%@",params);
    return [MyBaseAPI get:[NSString stringWithFormat:@"http://api.fir.im/apps"] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取fir中download_token
+(NSURLSessionDataTask *)AppFirGetDownloadTokenWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    //    [params setObject:fir_API_id forKey:@"id"];
    //    [params setObject:fir_API_token forKey:@"api_token"];
    NSLog(@"%@",params);
    return [MyBaseAPI get:[NSString stringWithFormat:@"http://api.fir.im/apps/%@/download_token?api_token=%@",fir_API_id,fir_API_token] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 获取fir中下载链接
+(NSURLSessionDataTask *)AppFirGetlatestVersionWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    
    NSLog(@"%@",params);
    return [MyBaseAPI get:[NSString stringWithFormat:@"http://api.fir.im/apps/latest/%@?api_token=%@&type=ios",fir_API_id,fir_API_token] params:params success:SUCCESS failure:FAILURE];
}



//登录
+(void)AppRegisterAccountWithAccount:(NSString *)account WithPassword:(NSString *)password WithCaptcha:(NSString *)captcha WithRandom:(NSString *)random WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    if (account) { [params setObject:account forKey:@"account"]; }
    if (password) { [params setObject:password forKey:@"password"]; }
    if (captcha) { [params setObject:captcha forKey:@"captcha"]; }
    if (random) { [params setObject:random forKey:@"random"]; }
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/registerAccount",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:^(NSError * _Nonnull error) {
        if (FAILURE) { FAILURE(nil, error); }
    }];
}
+(void)AppLoginWithUsername :(NSString *)username WithPassword:(NSString *)password WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"phone",password,@"pwd",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/login",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}
#pragma mark - 修改用户昵称
+(void)AppChangeNickName:(NSString*)nickName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:nickName,@"nickName",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/updateNickName",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

+(void)AppUpdateProfileWithParams:(NSDictionary *)params WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/updateProfile",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

+(void)AppTodayRedPacketStatsWithHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    if (![MyTool isNULL:huanxinGroupId]) {
        [params setObject:huanxinGroupId forKey:@"huanxinGroupId"];
    }
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/api/frontBase/redPacket/todayStats",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

//更换手机号
+(NSURLSessionDataTask *)AppChangePhone:(NSString *)phone WithCode:(NSString *)code WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:phone,@"phone",code,@"phoneCode",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/user/updatePhone",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

//修改密码
+(void)AppChangeNewPassWord:(NSString*)newPassword WithOldPassWord :(NSString *)oldpd WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:oldpd,@"oldPwd",newPassword,@"newPwd",nil];
    NSLog(@"%@",params);
    
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/updatePassword",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/user/updatePassword",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//修改用户头像
+(NSURLSessionDataTask *)AppChangeHeadImageWithUser_headimgurl:(NSData*)user_headimgurl WithloginName:(NSString *)loginName  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
//    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:loginName,@"loginName",nil];
//    NSLog(@"%@",params);
    return  [MyBaseAPI POST:[NSString stringWithFormat:@"%@/user/uploadAvatar",mainUrl_Base] parameters:[NSDictionary dictionary] timeoutInterval:30 CachePolicy:NSURLRequestReloadIgnoringCacheData constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {
        if (user_headimgurl.length >0) {
            [formData appendPartWithFileData:user_headimgurl name:@"file" fileName:@"user_headimgurl.png" mimeType:@"image/png"];
        
        }
    } success:SUCCESS failure:FAILURE];
}

#pragma mark - 创建房间
+(NSURLSessionDataTask *)AppCreateRoomWithName:(NSString *)name WithbagAmount:(NSString *)bagAmount WithMoney:(NSString *)money  WithPunishmentMoney:(NSString *)punishmentMoney WithIsWelfare:(NSString *)isWelfare WithHomeType:(NSString *)type WithWelfareType:(NSString *)welfareType withPunishType:(NSInteger)punishType WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",bagAmount,@"amount",money,@"moneyStr",isWelfare,@"isWelfare",punishmentMoney,@"odds",type,@"type",welfareType,@"welfareType",nil];
    if ([type isEqualToString:@"1"]) {
        [params setObject:[NSString stringWithFormat:@"%ld",punishType] forKey:@"punishType"];
    }
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/create",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];

}

#pragma mark - 创建房间---！！！
+(NSURLSessionDataTask *)AppCreateHomeWithName:(NSString *)name withType:(NSString *)type WithbagAmount:(NSString *)amount  withOdds:(NSString *)odds WithPunishType:(NSString *)punishType WithPassword:(NSString *)password WithMoneyMin:(NSString *)moneyMin WithMoneyMax:(NSString *)moneyMax WithRoomBossId:(NSString *)roomBossId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:name forKey:@"name"];
    [params setObject:type forKey:@"type"];
    [params setObject:amount  forKey:@"amount"];
    if (![MyTool isNULL:password]) {
       [params setObject:password forKey:@"password"];
    }
  
    [params setObject:moneyMin forKey:@"moneyMin"];
    [params setObject:moneyMax forKey:@"moneyMax"];
    if (![MyTool isNULL:punishType]) {
        [params setObject:punishType forKey:@"punishType"];
    }
    if (![MyTool isNULL:odds]) {
        [params setObject:odds forKey:@"odds"];
    }
    if (![MyTool isNULL:roomBossId]) {
        [params setObject:roomBossId forKey:@"roomBossId"];
    }
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/create",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}


#pragma mark - 支付宝信息添加---！！！
+(void)AppAlipayCreateWithNum:(NSString *)alipayNum WithName:(NSString *)name WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:@"0" forKey:@"type"];
    [params setObject:alipayNum forKey:@"alipay"];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/updateAccount",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/wallet/updateAccount",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
#pragma mark - 银行卡信息添加---！！！
+(void)AppBankCreateWithBankName:(NSString *)bankName WithName:(NSString *)name WithCardNo:(NSString *)cardNo WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    if (![MyTool isObjectNULL:bankName]) {
        [params setObject:bankName forKey:@"bankName"];
    }
    if (![MyTool isObjectNULL:cardNo]) {
        [params setObject:cardNo forKey:@"bankNumber"];
    }
//    if (![MyTool isObjectNULL:name]) {
//        [params setObject:name forKey:@"realname"];
//    }
    [params setObject:@"1" forKey:@"type"];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/updateAccount",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/wallet/updateAccount",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}


#pragma mark - 支付宝认证后  提现---！！！
+(void)AppWithdrawalsWithNum:(NSString *)alipayNum WithName:(NSString *)name WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:alipayNum forKey:@"way"];
    [params setObject:money forKey:@"money"];
    [params setObject:name forKey:@"payPassword"];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/withdraw",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/wallet/withdraw",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 修改房间---！！！
+(NSURLSessionDataTask *)AppChangeHomeWithHuanxinGroupId:(NSString *)huanxinGroupId  withNotice:(NSString *)notice WithName:(NSString *)name withType:(NSString *)type WithbagAmount:(NSString *)amount  withOdds:(NSString *)odds WithPunishType:(NSString *)punishType WithPassword:(NSString *)password WithMoneyMin:(NSString *)moneyMin WithMoneyMax:(NSString *)moneyMax WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    

    [params setObject:huanxinGroupId forKey:@"huanxinGroupId"];

    if (![MyTool isNULL:name]) {
          [params setObject:name forKey:@"name"];
    }
    if (![MyTool isNULL:amount]) {
          [params setObject:amount  forKey:@"amount"];
    }
    if (![MyTool isNULL:password]) {
        [params setObject:password forKey:@"password"];
    }
    if (![MyTool isNULL:notice]) {
        [params setObject:notice forKey:@"notice"];
    }
    if (![MyTool isNULL:moneyMin]) {
         [params setObject:moneyMin forKey:@"moneyMin"];
    }
    if (![MyTool isNULL:moneyMax]) {
       [params setObject:moneyMax forKey:@"moneyMax"];
    }
    
    if (![MyTool isNULL:punishType]) {
        [params setObject:punishType forKey:@"punishType"];
    }
    if (![MyTool isNULL:odds]) {
        [params setObject:odds forKey:@"odds"];
    }
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/updateRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}

#pragma mark - 修改房间
+(NSURLSessionDataTask *)AppChangeRoomWithName:(NSString *)name WithbagAmount:(NSString *)bagAmount WithMoney:(NSString *)money  WithPunishmentMoney:(NSString *)punishmentMoney WithIsWelfare:(NSString *)isWelfare WithHomeType:(NSString *)type WithWelfareType:(NSString *)welfareType withPunishType:(NSInteger)punishType withHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",bagAmount,@"amount",money,@"money",isWelfare,@"isWelfare",punishmentMoney,@"odds",type,@"type",welfareType,@"welfareType",huanxinGroupId,@"huanxinGroupId",nil];
    if ([type isEqualToString:@"1"]) {
        [params setObject:[NSString stringWithFormat:@"%ld",punishType] forKey:@"punishType"];
    }
    NSLog(@"%@",params);
    
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/updateRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}

#pragma mark - 修改房间-公告
+(NSURLSessionDataTask *)AppChangeRoomWithNotice:(NSString *)notice  withHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:notice,@"notice",huanxinGroupId,@"huanxinGroupId",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/updateRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}

+(NSURLSessionDataTask *)AppUpdateRoomInfoWithName:(NSString *)name withNotice:(NSString *)notice withRoomImg:(NSString *)roomImg withHuanxinGroupId:(NSString *)huanxinGroupId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    if (![MyTool isNULL:name]) {
        [params setObject:name forKey:@"name"];
    }
    if (notice != nil) {
        [params setObject:notice forKey:@"notice"];
    }
    if (![MyTool isNULL:roomImg]) {
        [params setObject:roomImg forKey:@"roomImg"];
    }
    if (![MyTool isNULL:huanxinGroupId]) {
        [params setObject:huanxinGroupId forKey:@"huanxinGroupId"];
    }
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/updateRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取
+(NSURLSessionDataTask *)AppGetRoomDataWithhuanxinGroupIdStr:(NSString *)huanxinGroupIdStr WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:huanxinGroupIdStr,@"huanxinGroupIdStr",nil];

    NSLog(@"%@",params);
    
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/create",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}


// 个人中心
+(NSURLSessionDataTask *)AppPeopleCenterWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
     NSString *username = [MyTool GetInfoWith:@"username"];
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/customer/customerInfo",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];

}
//获取房卡
+(NSURLSessionDataTask *)AppGetRoomCardWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/card/index",mainUrl_Base] params:@{} success:SUCCESS failure:FAILURE];
}
//购买房卡
+(NSURLSessionDataTask *)AppBuyCardWithCardId:(NSString *)cardId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSString *username = [MyTool GetInfoWith:@"username"];
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"loginName",cardId,@"cardId",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/card/buyCard",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
// 用户房卡信息
+(NSURLSessionDataTask *)AppUserRoomCardWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSString *username = [MyTool GetInfoWith:@"username"];
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:username,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/card/myCard",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取所有字典数据
+(NSURLSessionDataTask *)AppGetAllDicDataSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/dictionary/listByParentCode",mainUrl_Base] params:[NSDictionary dictionary] success:SUCCESS failure:FAILURE];
}

#pragma mark - 分享成功后获得积分
+(NSURLSessionDataTask *)AppShareSuccessAfterActionWithType:(NSString *)type SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *param = [NSMutableDictionary dictionary];
    [param setObject:[MyTool getToken] forKey:@"token"];
    [param setObject:@"" forKey:@"content"];
    [param setObject:type forKey:@"type"];
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userShare/create",mainUrl_Base] params:param success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取特定的字典数据
+(NSURLSessionDataTask *)AppGetOnlyOneDicWithParentCode:(NSString *)parentCode WithItemCode:(NSString *)itemCode DataSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSMutableDictionary *param = [NSMutableDictionary dictionary];
    if (![MyTool isNULL:parentCode]) {
         [param setObject:parentCode forKey:@"parentCode"];
    }
    if (![MyTool isNULL:itemCode]) {
        [param setObject:itemCode forKey:@"itemCode"];
           NSLog(@"%@",param);
        
         return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/dictionary/getByParentAndItem",mainUrl_Base] params:param success:SUCCESS failure:FAILURE];
    }else{
        //查询父类下的列表
        // api/dictionary/listByParentCode
           NSLog(@"%@",param);
        
         return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/dictionary/listByParentCode",mainUrl_Base] params:param success:SUCCESS failure:FAILURE];
    }
    
 
    
   
}

#pragma mark - 获取当前App所有房间
+(NSURLSessionDataTask *)AppGetAllRoomWithPage:(NSString *)page Withtype:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
//    if ([type isEqualToString:homeName_CL]) {
//        type = @"2";
//    }else{
//        type = @"1";
//    }
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",type,@"type",nil];
//type:类型（1接龙房间，2踩雷房间）
    NSLog(@"%@",params);

    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/page",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

//获取当前App所有房间
#pragma mark - 添加新成员到房间
+(void)AppJoinRoomWithGroupId:(NSString *)groupId withPassword:(NSString *)password  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:groupId,@"groupId",nil];
    if (![MyTool isObjectNULL:password]) {
        [params setObject:password forKey:@"password"];
    }
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/room/addUserToRoom",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    NSLog(@"%@",params);
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/room/addUserToRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//发红包

#pragma mark - 发红包--新的--接龙
+(NSURLSessionDataTask *)AppSendRed_huanxinGroupId:(NSString *)huanxinGroupId WithPayPassword:(NSString *)payPassword WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:huanxinGroupId,@"huanxinGroupId",nil];
    if (payPassword) { [params setObject:payPassword forKey:@"payPassword"]; }

    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/redPacket/createFightRedPacket",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 发红包--新的--踩雷
+(NSURLSessionDataTask *)AppSendRayRed_huanxinGroupId:(NSString *)huanxinGroupId WithPayPassword:(NSString *)payPassword WithRayPointStr:(NSString *)rayPointStr WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:huanxinGroupId,@"huanxinGroupId",rayPointStr,@"thunderPoint",money,@"money",nil];
    if (payPassword) { [params setObject:payPassword forKey:@"payPassword"]; }
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/redPacket/createMineRedPacket",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 检查红包状态
+(void)AppRabFilterWithRedBagId:(NSString *)redBagId WithloginName:(NSString *)loginName WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:redBagId,@"redPacketId",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/redPacket/getIsRedPacket",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/redPacket/getIsRedPacket",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 获取红包详情
+(void)AppRabGetDetailWithRedBagId:(NSString *)redBagId WithloginName:(NSString *)loginName WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:redBagId,@"redPacketId",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/redPacket/getRedPacketDetail",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/redPacket/getRedPacketDetail",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 抢红包
+(void)AppRabRedPackagerWithRedBagId:(NSString *)redBagId WithloginName:(NSString *)loginName WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:redBagId,@"redPacketId",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/redPacket/robRedPacket",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/redPacket/robRedPacket",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
+(void)AppGetRoomInfoWithRoomId:(NSString *)roomId WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:roomId,@"huanxinGroupId",type,@"type",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/room/get",mainUrl_Base] Param:@{@"groupId":[NSString stringWithFormat:@"%@",roomId]} Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/room/get",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//续费
+(NSURLSessionDataTask *)AppRenewWithRoomId:(NSString *)roomId WithCardNun:(NSString *)cardNum WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:roomId,@"roomId",cardNum,@"cardNum",type,@"type",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/renew",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
// 修改房间信息
+(NSURLSessionDataTask *)AppChageRoomInfoWithName:(NSString *)name WithbagAmount:(NSString *)bagAmount WithMoney:(NSString *)money WithPunishmentRank:(NSString *)punishmentRank WithPunishmentMoney:(NSString *)punishmentMoney WithRoomPwd :(NSString *)roomPwd WithCardNum:(NSString *)cardNum WithRoomId:(NSString *)roomid WithNotice:(NSString *)notice WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSString *username = [MyTool GetInfoWith:@"username"];
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",bagAmount,@"bagAmount",money,@"money",punishmentRank,@"punishmentRank",punishmentMoney,@"punishmentMoney",roomPwd,@"roomPwd",cardNum,@"cardNum",username,@"loginName",roomid,@"id",notice,@"notice",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/updateRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//修改房间名称
+(NSURLSessionDataTask *)AppChageRoomNameInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
  
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",roomid,@"id",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/updateRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

//修改房间公告
+(NSURLSessionDataTask *)AppChageRoomNoticeInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithNotice:(NSString *)notice WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
   
  NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",roomid,@"id",notice,@"notice",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/updateRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
#pragma mark - 退出房间
+(void)AppDelCustomerWithRoomId:(NSString *)roomId  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:roomId,@"groupId",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/room/deleteUserFromGroup",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/room/deleteUserFromGroup",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
#pragma mark - 解散房间
+(NSURLSessionDataTask*)AppDelAllCustomerWithRoomId:(NSString *)roomId  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:roomId,@"groupId",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/deleteGroup",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 改变房间消息是否可以推送
+(NSURLSessionDataTask*)AppChangeHomeMsgIsEnablePushWithHuanxinGroupId:(NSString *)huanxinGroupId withStatus:(NSString *)status WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:huanxinGroupId forKey:@"huanxinGroupId"];
    [params setObject:status forKey:@"status"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/roomMessage/update",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 查询一组昵称
+(NSURLSessionDataTask*)AppgetNickNamesWithNames:(NSString *)names WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    if ([MyTool isObjectNULL:names]) {
        return nil;
    }
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:names,@"ids",nil];
    
    NSLog(@"---%@",params);
    
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/api/frontBase/user/listUserByids",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:^(NSError * _Nonnull error) {
        if (FAILURE) {
            FAILURE(nil, error);
        }
    }];
    return nil;
}
//根据用户信息，查询用户详情
+(NSURLSessionDataTask*)AppCheckUserInfoWithName:(NSString *)name WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"phone",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/api/frontBase/user/getUserByPhone",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:^(NSError * _Nonnull error) {
        if (FAILURE) {
            FAILURE(nil, error);
        }
    }];
    return nil;
}
#pragma mark - 转账
+(void)AppTranforMoneyWithPayPassword:(NSString *)payPassword WithFriendUserId:(NSString *)friendUserId WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:friendUserId,@"toUserId",money,@"money",payPassword,@"payPwd",nil];
    NSLog(@"params=%@,%@",params,[MyTool getToken]);
    
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/transfer",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    
//    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/wallet/transfer",mainUrl_Base] params:params header:@{@"token":[MyTool getToken]} success:SUCCESS failure:FAILURE];
}
// 不带惩罚的红包
+(NSURLSessionDataTask*)AppNoPushRedPackageWithSendCustomerId:(NSString *)sendCustomerId WithGetCustomerId:(NSString*)getCustomerId WithMoney:(NSString *)money WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:sendCustomerId,@"sendCustomerId",getCustomerId,@"getCustomerId",money,@"money",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/basic/sendBasicBag",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
#pragma mark - 不带惩罚的群红包---普通红包
+(NSURLSessionDataTask*)AppNoPushRedPackageQunWithHuanxinGroupId:(NSString *)huanxinGroupId WithMoney:(NSString *)money WithAmount:(NSString *)amount WithPayPassword:(NSString *)payPassword WithRemark:(NSString *)remark WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:huanxinGroupId,@"huanxinGroupId",money,@"money",amount,@"amount",payPassword,@"payPassword",nil];
    [params setObject:remark forKey:@"remark"];
    NSLog(@"-------%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/redPacket/createGroupChatRedPacket",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}
//普通个人红包过滤
+(NSURLSessionDataTask *)AppNoPushRedPackageRabFilterWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:redBagId,@"id",loginName,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/basic/basicBagFilter",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];

}
//普通个人红包抢包接口
+(NSURLSessionDataTask *)AppNoPushRabRedPackageWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:redBagId,@"id",loginName,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/basic/getBasicBag",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//普通群红包过滤
+(NSURLSessionDataTask *)AppNoPushQunRedPackageRabFilterrWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:redBagId,@"redBagId",loginName,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/crowd/rabFilter",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//普通群红包抢包
+(NSURLSessionDataTask *)AppNoPushQunRabRedPackageWithRedBagId:(NSString *)redBagId WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:redBagId,@"redBagId",loginName,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/crowd/rab",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//查看个人主页
+(NSURLSessionDataTask *)AppSeeOtherCustomerWithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:loginName,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/customer/seeOtherCustomer",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
   
}
//获取用户加入的所有房间
+(NSURLSessionDataTask *)AppGetUserJoinRoomWithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:loginName,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/getRoomsByCustomer",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

+(NSURLSessionDataTask *)AppGetUserInviteRoomWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"pageNum",@"20",@"pageSize",nil];
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/room/listUserInviteRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

+(void)AppGetRoomBossListWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/findRoomBoos",mainUrl_Base] Param:nil Result:SUCCESS FailureBlock:FAILURE];
}

+(void)AppGetRoomNoticesWithRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    if (roomId.length > 0) {
        [params setObject:@([roomId integerValue]) forKey:@"roomId"];
    }
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/sysNotice/roomNotice",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}
//批量添加成员到房间
+(NSURLSessionDataTask *)AppBatchAddCustomerWithRoomId:(NSString *)roomid WithNames :(NSString *)names WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSDictionary *params = @{@"id":roomid,@"names":names,@"type":type};
    NSLog(@"ssss%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/batchDelCustomer",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//轮播图
+(NSURLSessionDataTask *)AppGetBannerListWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/carouselFigure/list",mainUrl_Base] params:@{} success:SUCCESS failure:FAILURE];
}
//房间查询
+(NSURLSessionDataTask *)AppSearchWithWhereText:(NSString *)whereText WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:whereText,@"whereText",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/search",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 添加好友
+(NSURLSessionDataTask *)AppAddFriendWithFriendId:(NSString *)friendId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:friendId,@"friendId",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userFriend/saveUserFriend",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
#pragma mark - 删除好友
+(NSURLSessionDataTask *)AppDeleteFriendWithFriendId:(NSString *)friendId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:friendId,@"friendId",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userFriend/deleteUserFriend",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 获取首页房间列表
+(void)AppGetHomeListDataWithPage:(NSString *)page WithType:(NSString *)type WithPersonal:(NSString *)personal WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:page forKey:@"pageNum"];
    [params setObject:@"20" forKey:@"pageSize"];
//    [params setObject:type forKey:@"type"];
//    if (![MyTool isNULL:personal]) {
//        [params setObject:personal forKey:@"personal"];
//    }
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/room/list",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/room/list",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 获取排行榜--自己的
+(NSURLSessionDataTask *)AppGetUserListDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userCenter/getUserCenter",mainUrl_Base] params:[NSDictionary dictionary] success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取红包记录列表
+(void)AppRedRecordDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"pageNum",@"20",@"pageSize",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/redPacket/listRedPacketLog",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/redPacket/listRedPacketLog",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取房间详情
+(NSURLSessionDataTask *)AppGetHomeDetailWithRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:roomId,@"roomId",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/getByRoomId",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取个人流水总收入
+(NSURLSessionDataTask *)AppPeopleIncomeWithObjectTypeStr:(NSString *)objectTypeStr withYears:(NSString *)years withRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    if (![MyTool isNULL:objectTypeStr]) {
        [params setObject:objectTypeStr forKey:@"objectTypeStr"];
    }
    if (![MyTool isNULL:years]) {
        [params setObject:years forKey:@"startTime"];
    }
    if (![MyTool isNULL:roomId]) {
        [params setObject:roomId forKey:@"huanxinGroupId"];
    }
    NSLog(@"%@",params);

    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userMoney/profitLoss",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取个人流水总收入--分条介绍
+(NSURLSessionDataTask *)AppPeopleIncomeGetAllGroupWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];

    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userMoney/get",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
#pragma mark - 获取日收益和月收益
+(NSURLSessionDataTask *)AppGetProfitWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSDate  *currentDate = [NSDate date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [calendar components:NSCalendarUnitMonth|NSCalendarUnitDay fromDate:currentDate];
    
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:[NSString stringWithFormat:@"%ld",(long)[components day]] forKey:@"day"];
    [params setObject:[NSString stringWithFormat:@"%ld",(long)[components month]] forKey:@"month"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userMoney/get",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 申请代理
+(NSURLSessionDataTask *)AppApplyAgencyWithApplyProxy:(NSString *)applyProxy withNickname:(NSString *)nickname withPhone:(NSString *)phone withWeixinNum:(NSString *)weixinNum withRemark:(NSString *)remark WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:applyProxy forKey:@"applyProxy"];
    [params setObject:nickname forKey:@"nickname"];
    [params setObject:phone forKey:@"phone"];
    [params setObject:weixinNum forKey:@"weixinNum"];
    [params setObject:remark forKey:@"remark"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userProxyDetail/apply",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 一级代理审核申请
+(NSURLSessionDataTask *)AppAgencyAuditApplyRecordWithStatus:(NSString *)status withContent:(NSString *)content withUserProxyDetailId:(NSString *)userProxyDetailId  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:status forKey:@"status"];
    [params setObject:content forKey:@"content"];
    [params setObject:userProxyDetailId forKey:@"userProxyDetailId"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userProxyDetail/audit",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 获取申请代理列表
+(NSURLSessionDataTask *)AppApplyAgencyListDataWithPage:(NSString *)page withType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",nil];
    if (![MyTool isNULL:type]) {
         [params setObject:type forKey:@"type"];
    }
   
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userProxyDetail/page",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取平台公告列表
+(void)AppPlatformNoticeListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"pageNum",@"10",@"pageSize",nil];

    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/sysNotice/list",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/sysNotice/list",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取平台公告未读消息数
+(NSURLSessionDataTask *)AppPlatformNoticeListDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/noticeInfo/nonRead",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取收到的未审核数
+(NSURLSessionDataTask *)AppAchieveUnAduitWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userProxyDetail/getCount",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取平台公告未读消息
+(NSURLSessionDataTask *)AppPlatformNoticeUnReadWithNoticeInfoId:(NSString *)noticeInfoId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:noticeInfoId,@"noticeInfoId",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/noticeInfo/updateNumStatus",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 获取推荐会员收益（分页 人）
+(NSURLSessionDataTask *)AppRecommendIncomeListDataWithPage:(NSString *)page withDateType:(NSString *)dateType withType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",nil];
    if (dateType && dateType.length > 0) {
        [params setObject:dateType forKey:@"dateType"];
    }
    if (type && type.length > 0) {
        [params setObject:type forKey:@"type"];
    }
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userMoneyCount/page",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 我的收益
+(void)AppRecommendIncomeListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"pageNum",@"20",@"pageSize",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/award/listAward",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/award/listAward",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 普通会员晋升二级代理
+(NSURLSessionDataTask *)AppPromotionAgencyActionWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/exchange/promote",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取排行榜--用户列表
+(NSURLSessionDataTask *)AppGetListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
      NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userCenter/pageFunMoneyRank",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 充值提现列表
+(void)AppRechargeAndWithdrawalsWithType:(NSString*)type WithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"pageNum",@"20",@"pageSize",nil];
   
    NSLog(@"%@",params);
    NSString * url;
    if ([type isEqualToString:@"0"]) {
        url = [NSString stringWithFormat:@"%@/walletRecord/listUserWalletIn",mainUrl_Base];
    }else if ([type isEqualToString:@"1"]) {
        url = [NSString stringWithFormat:@"%@/walletRecord/listTransferRecord",mainUrl_Base];
    }else if ([type isEqualToString:@"2"]) {
        url = [NSString stringWithFormat:@"%@/walletRecord/listUserWalletOut",mainUrl_Base];
    }else if ([type isEqualToString:@"3"]) {
        url = [NSString stringWithFormat:@"%@/redPacket/listRedPacketLog",mainUrl_Base];
    }
    [MyBaseAPI POST_RAW:url Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/walletRecord/listUserWalletIn",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取用户红包流水
+(NSURLSessionDataTask *)AppRedWaterWithPage:(NSString *)page WithType:(NSString *)type WithObjectTypeStr:(NSString *)objectTypeStr WithYears:(NSString *)years WithDay:(NSString *)day  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",nil];
    if (![MyTool isNULL:type]) {
        [params setObject:type forKey:@"type"];
    }
    if (![MyTool isNULL:objectTypeStr]) {
        [params setObject:objectTypeStr forKey:@"objectTypeStr"];
    }
    if (![MyTool isNULL:years]) {
        [params setObject:years forKey:@"years"];
    }
    if (![MyTool isNULL:day]) {
        [params setObject:day forKey:@"day"];
    }
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userMoney/page",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取用户下级代理和用户数据
+(void)AppProxyAndUserDataWithPage:(NSString *)page WithProxy:(NSString *)proxy withSearch:(NSString *)searchPhone WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"pageNum",@"20",@"pageSize",nil];
    if (![MyTool isObjectNULL:proxy]) {
        [params setObject:[NSString stringWithFormat:@"%@",proxy] forKey:@"userId"];
    }
    if (![MyTool isObjectNULL:searchPhone]) {
        [params setObject:[NSString stringWithFormat:@"%@",searchPhone] forKey:@"phone"];
    }
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/listUserInvite",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
//    return [MyBaseAPI get:[NSString stringWithFormat:@"%@/api/frontBase/user/getMyInvitePage",mainUrl_Base] params:params header:@{@"token":[MyTool getToken]} success:SUCCESS failure:FAILURE];
}

#pragma mark - 微信登陆后，进行登录
+(NSURLSessionDataTask *)AppWXLoginSuccessWithCode:(NSString *)code SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:code forKey:@"code"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userThirdLogin/thirdLogin",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 微信登陆失效后，可进行自动登录
+(NSURLSessionDataTask *)AppWXAutoLoginWithPhone:(NSString *)phone SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:phone forKey:@"phone"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userThirdLogin/refreshLogin",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}


#pragma mark - 微信登陆后，首次登陆注册
+(NSURLSessionDataTask *)AppWXRegisterWithCode:(NSString *)code WithPhone:(NSString *)phone WithInviteCode:(NSString *)inviteCode WithPhoneCode:(NSString *)phoneCode SuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:code forKey:@"code"];
     [params setObject:phone forKey:@"phone"];
     [params setObject:inviteCode forKey:@"inviteCode"];
     [params setObject:phoneCode forKey:@"phoneCode"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userThirdLogin/saveLogin",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取用户下二级代理或者用户的数据
+(NSURLSessionDataTask *)AppGetMemberNumDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];

    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/user/getCountByRecommend",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取系统蜜柑词汇和限时发言
+(NSURLSessionDataTask *)AppSystemWordInfoWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/wordInfo/list",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取客服列表
+(void)AppGetKeFuListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
//    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",nil];
//    [params setObject:@"100" forKey:@"rows"];
//    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/%@",mainUrl_Base,page] Param:nil Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/customerServe/list",mainUrl_Base] params:nil success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取积分列表
+(NSURLSessionDataTask *)AppGetCreditListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/exchange/page",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 兑换积分
+(NSURLSessionDataTask *)AppExchangeCreditWithExchangeId:(NSString *)exchangeId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:exchangeId,@"exchangeId",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/exchange/exchange",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取积分兑换列表
+(NSURLSessionDataTask *)AppGetExchangeListDataWithPage:(NSString *)page WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"page",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/exchange/pageDetail",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取转账记录列表
+(void)AppTransferMoneyListDataWithPage:(NSString *)page withFriendUserId:(NSString *)friendUserId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:page,@"pageNum",@"20",@"pageSize",nil];
//    if (friendUserId && friendUserId.length > 0) {
//        [params setObject:friendUserId forKey:@"friendUserId"];
//    }
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/walletRecord/listTransferRecord",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/walletRecord/listTransferRecord",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}



#pragma mark - 获取所有屏蔽群
+(NSURLSessionDataTask *)AppGetAllHomeMessageIsEnablePushDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/roomMessage/getAll",mainUrl_Base] params:[NSDictionary dictionary] success:SUCCESS failure:FAILURE];
}

#pragma mark - 获取用户信息
+(void)AppGetUserModelDataWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/getUserInfo",mainUrl_Base] Param:nil Result:SUCCESS FailureBlock:FAILURE];
}


#pragma mark - 添加支付密码
+(void)AppAddPayPsd:(NSString *)payPsdStr WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:payPsdStr,@"payPassword",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/create",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/wallet/create",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 修改支付密码
+(void)AppChangePayPsd:(NSString *)payPsdStr WithOldPayPsdStr:(NSString *)oldPassword WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:payPsdStr,@"newPayPassword",oldPassword,@"payPassword",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/update",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/user/updatePassword",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 忘记支付密码
+(void)AppForgetPayPsd:(NSString *)payPsdStr WithPhoneCode:(NSString *)phoneCode WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:payPsdStr,@"newPayPwd",phoneCode,@"authCode",[NSString stringWithFormat:@"%@",dAppManager.currentUser.phone],@"phone",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/forgetPwd",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/wallet/forgetPwd",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 忘记支付密码（登录密码校验）
+(void)AppForgetPayPsd:(NSString *)payPsdStr WithLoginPwd:(NSString *)loginPwd WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:payPsdStr,@"newPayPwd",loginPwd ?: @"",@"loginPwd",[NSString stringWithFormat:@"%@",dAppManager.currentUser.phone],@"phone",nil];
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/wallet/forgetPwd",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

#pragma mark - 校验登录密码
+(void)AppVerifyLoginPwdWithPhone:(NSString *)phone WithPwd:(NSString *)pwd WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSDictionary *params = @{@"phone":phone ?: @"", @"pwd":pwd ?: @""};
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/verifyPwd",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

#pragma mark - 忘记密码
+(void)AppForGetPasswordWithPhone:(NSString *)phone WithpassWord:(NSString *)passWord Withcode:(NSString *)code WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:phone,@"phone",passWord,@"newPwd",code,@"authCode",nil];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/forgetPwd",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

+(void)AppForGetPasswordWithPhone:(NSString *)phone WithpassWord:(NSString *)passWord WithCaptcha:(NSString *)captcha WithRandom:(NSString *)random WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAILURE_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:phone forKey:@"phone"];
    [params setObject:passWord forKey:@"newPwd"];
    [params setObject:captcha forKey:@"captcha"];
    [params setObject:random forKey:@"random"];
    NSLog(@"%@",params);
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/user/forgetPwd",mainUrl_Base] Param:params Result:SUCCESS FailureBlock:FAILURE];
}

#pragma mark - 签到
+(NSURLSessionDataTask *)AppSignWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{

    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userSign/create",mainUrl_Base] params:[NSDictionary dictionary] success:SUCCESS failure:FAILURE];
}

#pragma mark - 签到查询
+(NSURLSessionDataTask *)AppSignSearchWithTime:(NSString *)time WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    //time:yyyy-MM
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:time,@"years",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/userSign/list",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

//踩雷红包群
+(NSURLSessionDataTask *)AppCreateRoomThunderWithName:(NSString *)name WithBagAmount:(NSString *)bagAmount WithMoney:(NSString *)money WithMultiple:(NSString *)multiple WithRoomPwd:(NSString *)roomPwd WithLoginName:(NSString *)loginName WithCardNum:(NSString *)cardNum WithType:(NSString *)type WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSString *username = [MyTool GetInfoWith:@"username"];
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",bagAmount,@"bagAmount",money,@"money",roomPwd,@"roomPwd",multiple,@"multiple",cardNum,@"cardNum",username,@"loginName",type,@"type",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/createRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//修改踩雷房间
+(NSURLSessionDataTask *)AppChangeRoomThunderWithName:(NSString *)name WithBagAmount:(NSString *)bagAmount WithMoney:(NSString *)money WithMultiple:(NSString *)multiple  WithCardNum:(NSString *)cardNum WithId:(NSString *)roomid WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSDictionary *params = @{@"id":roomid,@"name":name,@"bagAmount":bagAmount,@"money":money,@"multiple":multiple};
    if (cardNum != nil) {
         params = @{@"id":roomid,@"cardNum":cardNum};
    }
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/updateBombRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
    
}
//修改踩雷房间名称
+(NSURLSessionDataTask *)AppChageRoomThunderNameInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",roomid,@"id",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/updateBombRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//修改踩雷房间公告
+(NSURLSessionDataTask *)AppChageRoomThunderNoticeInfoWithRoomId:(NSString *)roomid WithName:(NSString *)name WithNotice:(NSString *)notice WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:name,@"name",roomid,@"id",notice,@"notice",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/room/updateBombRoom",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//发踩雷红包
+(NSURLSessionDataTask *)AppsendRedBagThunderWithId:(NSString *)roomId WithType:(NSString *)type WithbombPoint:(NSString *)bombPoint WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSString *username = [MyTool GetInfoWith:@"username"];
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:roomId,@"id",type,@"type",bombPoint,@"bombPoint",username,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/send/sendRedBag",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];

}
//批量删除人
+(NSURLSessionDataTask *)AppDeleteRoomPeopleWithRoomId:(NSString *)roomid WithNames :(NSString *)names  WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:roomid,@"groupId",names,@"userId",nil];
//
     NSLog(@"%@",params);
    
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/redPacket/room/shotUserFromGroup",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//APP状态
+(NSURLSessionDataTask *)AppStatusWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    //return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/main/appStatus",URLString] params:@{} success:SUCCESS failure:FAILURE];
    
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    // app版本
    NSString *app_Version = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
    NSDictionary *params = @{@"device":@"IOS",@"verify":app_Version};
    NSLog(@"===AppStatusWithSuccessBlock:%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/main/verify",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//投诉
+(NSURLSessionDataTask *)AppComplainWithDesc:(NSString *)desc WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:desc,@"content",nil];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/complaintProposal/save",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

#pragma mark - 投诉举报
+(NSURLSessionDataTask *)AppComplainToThePlatformWithPhone:(NSString *)phone withContent:(NSString *)content withUsername:(NSString *)username WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:phone forKey:@"phone"];
    [params setObject:content forKey:@"content"];
    [params setObject:username forKey:@"username"];
    NSLog(@"%@",params);
    
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/frontBase/complaintProposal/save",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}
//获取token
+(NSURLSessionDataTask *)AppGetTokenWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/token/getToken",mainUrl_Base] params:@{} success:SUCCESS failure:FAILURE];
}
+(NSURLSessionDataTask *)AppGetUrlWithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
     return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/main/payGold",mainUrl_Base] params:@{} success:SUCCESS failure:FAILURE];
}
+(NSURLSessionDataTask *)AppWeiXinWithPrice:(NSString *)price WithLoginName:(NSString *)loginName WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:price,@"price",loginName,@"loginName",nil];
    NSLog(@"%@",params);
    return [MyBaseAPI post:[NSString stringWithFormat:@"%@/mobile/zfpay/appPay",mainUrl_Base] params:params success:SUCCESS failure:FAILURE];
}

+(void)AppGetRoomUserListWithRoomId:(NSString *)roomId WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSDictionary *params = @{@"roomId":roomId ?: @"", @"pageNum":@"1", @"pageSize":@"200"};
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/roomUser/list",mainUrl_Base] Param:params Result:^(id _Nullable responseObject, NSError * _Nonnull error) {
        if (SUCCESS) SUCCESS(nil, error);
    } FailureBlock:^(NSError * _Nonnull error) {
        if (FAILURE) FAILURE(nil, error);
    }];
}
+(void)AppSetRoomUserRankWithRoomId:(NSString *)roomId userId:(NSString *)userId rank:(NSString *)rank WithSuccessBlock:(SUCCESS_BLOCK)SUCCESS WithFailure:(FAIL_BLOCK)FAILURE{
    NSDictionary *params = @{@"roomId":roomId ?: @"", @"userId":userId ?: @"", @"userRank":rank ?: @""};
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/roomUser/setRank",mainUrl_Base] Param:params Result:^(id _Nullable responseObject, NSError * _Nonnull error) {
        if (SUCCESS) SUCCESS(nil, error);
    } FailureBlock:^(NSError * _Nonnull error) {
        if (FAILURE) FAILURE(nil, error);
    }];
}
@end
