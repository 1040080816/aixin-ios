#import "MyBaseAPI.h"
#import "AppDelegate.h"
#import "ZCZLoginViewController.h"

#define SECURITYPOLICY NO
#define AFNET_CachePolicy NSURLRequestReloadIgnoringLocalCacheData


@implementation MyBaseAPI


+ (NSURLSessionDataTask *)get:(NSString *)url params:(NSDictionary *)params success:(void (^)(NSURLSessionDataTask *task, id))success failure:(void (^)(NSURLSessionDataTask *, NSError *))failure
{
   AFHTTPRequestSerializer *requestSerializer = [AFHTTPRequestSerializer serializer];
    
    [requestSerializer setTimeoutInterval:20];
     [requestSerializer setCachePolicy:AFNET_CachePolicy];
    
    AFHTTPSessionManager * manager = [AFHTTPSessionManager manager];
    NSString * cerPath = [[NSBundle mainBundle] pathForResource:@"https" ofType:@"cer"];
    NSData * data = [NSData dataWithContentsOfFile:cerPath];
    NSLog(@"%@",data);
    manager.securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html", nil];
    [manager setRequestSerializer:requestSerializer];
     manager.securityPolicy.allowInvalidCertificates = YES;
    manager.securityPolicy.validatesDomainName = NO;
    [[UIApplication sharedApplication] setNetworkActivityIndicatorVisible:YES] ;
    NSURLSessionDataTask * task = [manager GET:url parameters:params progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        if(success){
            NSDictionary *dic = responseObject;
            NSLog(@"dic = %@",dic);
            NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:@"result"]];
            if ([result isEqualToString:@"-8"]) {
                AppDelegate *appDele = [UIApplication sharedApplication].delegate;
                appDele.window.rootViewController = [[UINavigationController alloc]initWithRootViewController:[ZCZLoginViewController new]];
                EMError *error = [[EMClient sharedClient] logout:YES];
                if (!error) {
                    NSLog(@"退出成功");
                }
                [MyTool saveUserModel:nil];
            }else{
                success(task,responseObject);
            }
//            0"成功"; -1"发送手机验证码失败"（请求失败）; -2"手机格式错误"; -3"手机验证码错误"; -4"密码由英文字母或者数字组成，并且长度在6-18个字符之间"; -5"手机号重复";
//            -6"用户名或者密码错误"; -7"微信号重复"; -8"未登录"; -9"长度错误"; -10"文件类型错误"; -11"文件太大"; -12"文件不能为空"; -13"推荐人必须是代理"; -14"参数不完整";
//            -15"无权限"; -16"无需重复添加"; -17"密码错误"; -18"无需重复签到"; -19"账号余额不足"; -20"请设置支付密码"; -21"支付密码有误"; -22"用户被禁用";  -23"红包已退回";
//            -24"已抢过红包"; 25"未抢过红包"; -26"参与抢红包"; -27"未参与抢红包";
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if(failure){
            failure(task,error);
            NSLog(@"===failure:%@",error);
            NSLog(@"taskDescription = %@",error.localizedDescription);
            }
    }];
    return task;
}


+ (NSURLSessionDataTask *)get:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *, id))success failure:(void (^)(NSURLSessionDataTask *, NSError *))failure{

    AFHTTPRequestSerializer *requestSerializer = [AFHTTPRequestSerializer serializer];
    [requestSerializer setTimeoutInterval:20];
    [requestSerializer setCachePolicy:AFNET_CachePolicy];
    AFHTTPSessionManager * manager = [AFHTTPSessionManager manager];
    manager.securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html", nil];
    [manager setRequestSerializer:requestSerializer];
    NSString * cerPath = [[NSBundle mainBundle] pathForResource:@"https" ofType:@"cer"];
    NSData * data = [NSData dataWithContentsOfFile:cerPath];
    NSLog(@"%@",data);
    manager.securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeCertificate withPinnedCertificates:[NSSet setWithObjects:data, nil]];
    
    
    manager.securityPolicy.allowInvalidCertificates = YES;
   manager.securityPolicy.validatesDomainName = NO;
    if(headers != nil){
        for(id key in headers){
            [manager.requestSerializer setValue:[headers objectForKey:key] forHTTPHeaderField:key];
        }
    
    }
    manager.securityPolicy.allowInvalidCertificates = YES;
     manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html", nil];
    
    NSURLSessionDataTask * task = [manager GET:url parameters:params progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        if(success){
            success(task,responseObject);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if(failure){
            failure(task,error);
        }
    }];
    
    return task;
    
}

+ (NSURLSessionDataTask *)post:(NSString *)url params:(NSDictionary *)params success:(void (^)(NSURLSessionDataTask *, id))success failure:(void (^)(NSURLSessionDataTask *, NSError *))failure
{
    
    AFHTTPRequestSerializer *requestSerializer = [AFHTTPRequestSerializer serializer];
    [requestSerializer setTimeoutInterval:40];
    [requestSerializer setCachePolicy:AFNET_CachePolicy];
    AFHTTPSessionManager * manager = [AFHTTPSessionManager manager];
    [manager setRequestSerializer:requestSerializer];
    manager.securityPolicy = [AFSecurityPolicy  policyWithPinningMode:AFSSLPinningModeNone];
     manager.securityPolicy.allowInvalidCertificates = YES;
    manager.securityPolicy.validatesDomainName = NO;
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html",@"text/plain", nil];
//    AFHTTPResponseSerializer * responseSerializer = [AFHTTPResponseSerializer serializer];
//    responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html",@"text/plain", nil];
//    manager.responseSerializer = responseSerializer;
    
    if (dAppManager.currentUser.token) {
        NSLog(@"dAppManager.currentUser.token = %@",dAppManager.currentUser.token);
        
     [manager.requestSerializer setValue:dAppManager.currentUser.token forHTTPHeaderField:@"token"];
    }

     NSURLSessionDataTask * task = [manager POST:url parameters:params progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
         if(success){
             NSDictionary *dic = [NSDictionary dictionaryWithDictionary:responseObject];
             NSLog(@"===rul:%@,%@",url,dic);
             NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:@"result"]];
             if ([result isEqualToString:@"-8"]) {
                 [MyTool saveUserModel:nil];
                 AppDelegate *appDele = [UIApplication sharedApplication].delegate;
                 appDele.window.rootViewController = [[UINavigationController alloc]initWithRootViewController:[ZCZLoginViewController new]];
                 EMError *error = [[EMClient sharedClient] logout:YES];
                 if (!error) {
                     NSLog(@"退出成功");
                 }
        
             }else{
                 success(task,responseObject);
             }
             //            0"成功"; -1"发送手机验证码失败"（请求失败）; -2"手机格式错误"; -3"手机验证码错误"; -4"密码由英文字母或者数字组成，并且长度在6-18个字符之间"; -5"手机号重复";
             //            -6"用户名或者密码错误"; -7"微信号重复"; -8"未登录"; -9"长度错误"; -10"文件类型错误"; -11"文件太大"; -12"文件不能为空"; -13"推荐人必须是代理"; -14"参数不完整";
             //            -15"无权限"; -16"无需重复添加"; -17"密码错误"; -18"无需重复签到"; -19"账号余额不足"; -20"请设置支付密码"; -21"支付密码有误"; -22"用户被禁用";  -23"红包已退回";
             //            -24"已抢过红包"; 25"未抢过红包"; -26"参与抢红包"; -27"未参与抢红包";
         }
     } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
         failure(task,error);
         NSLog(@"===failure:%@",error);
         NSLog(@"taskDescription = %@",error.localizedDescription);
         
     }];
    
    return task;

}

+ (NSURLSessionDataTask *)post:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *, id))success failure:(void (^)(NSURLSessionDataTask *, NSError *))failure{


    
    AFHTTPRequestSerializer *requestSerializer = [AFHTTPRequestSerializer serializer];
    [requestSerializer setTimeoutInterval:40];
    [requestSerializer setCachePolicy:AFNET_CachePolicy];
    
    AFHTTPSessionManager * manager = [AFHTTPSessionManager manager];
    manager.securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    manager.securityPolicy = [AFSecurityPolicy  policyWithPinningMode:AFSSLPinningModeNone];
    manager.securityPolicy.allowInvalidCertificates = YES;
    manager.securityPolicy.validatesDomainName = NO;
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html", nil];
//    [manager setRequestSerializer:requestSerializer];
    
    if (dAppManager.currentUser.token) {
        NSLog(@"dAppManager.currentUser.token = %@",dAppManager.currentUser.token);
        [manager.requestSerializer setValue:dAppManager.currentUser.token forHTTPHeaderField:@"token"];
    }
    if(headers!=nil){
        for(id key in headers){
            [manager.requestSerializer setValue:[headers objectForKey:key] forHTTPHeaderField:key];
        }
    }
    
    NSURLSessionDataTask * task = [manager POST:url parameters:params progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        if(success){
            success(task,responseObject);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        failure(task,error);
    }];
    
    return task;

}

+ (NSURLSessionDataTask *)POST:(NSString *)aURLString parameters:(NSDictionary *)parameters timeoutInterval:(NSTimeInterval)timeoutInterval CachePolicy:(NSURLRequestCachePolicy)cachePolicy constructingBodyWithBlock:(void (^)(id<AFMultipartFormData>))block success:(void (^)(NSURLSessionDataTask *, id))success failure:(void (^)(NSURLSessionDataTask *, NSError *))failure
{
    AFHTTPRequestSerializer *requestSerializer = [AFHTTPRequestSerializer serializer];
    [requestSerializer setTimeoutInterval:40];
    [requestSerializer setCachePolicy:AFNET_CachePolicy];
    
    AFHTTPSessionManager * manager = [AFHTTPSessionManager manager];
    manager.securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    manager.securityPolicy.allowInvalidCertificates = YES;
    manager.securityPolicy.validatesDomainName = NO;
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html",@"text/plain", nil];
    
//    [manager setRequestSerializer:requestSerializer];
    if (dAppManager.currentUser.token) {
        NSLog(@"dAppManager.currentUser.token = %@",dAppManager.currentUser.token);
          [manager.requestSerializer setValue:dAppManager.currentUser.token forHTTPHeaderField:@"token"];
    }
    NSURLSessionDataTask * task = [manager POST:aURLString parameters:parameters constructingBodyWithBlock:block progress:nil success:success failure:failure];
    


    return task;
}

+ (NSURLSessionDataTask *)put:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *, id))success failure:(void (^)(NSURLSessionDataTask *, NSError *))failure{

    
    AFHTTPRequestSerializer *requestSerializer = [AFHTTPRequestSerializer serializer];
    [requestSerializer setTimeoutInterval:40];
    [requestSerializer setCachePolicy:AFNET_CachePolicy];
    
    AFHTTPSessionManager * manager = [AFHTTPSessionManager manager];
    manager.securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html", nil];

    manager.securityPolicy.allowInvalidCertificates = YES;
    manager.securityPolicy.validatesDomainName = NO;
//    [manager setRequestSerializer:requestSerializer];
    if (dAppManager.currentUser.token) {
        NSLog(@"dAppManager.currentUser.token = %@",dAppManager.currentUser.token);
        [manager.requestSerializer setValue:dAppManager.currentUser.token forHTTPHeaderField:@"token"];
    }
    
    NSURLSessionDataTask * task = [manager PUT:url parameters:params success:success failure:failure];

    return task;
}

+ (NSURLSessionDataTask *)deleted:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *, id))success failure:(void (^)(NSURLSessionDataTask *, NSError *))failure
{

    
    AFHTTPRequestSerializer *requestSerializer = [AFHTTPRequestSerializer serializer];
    [requestSerializer setTimeoutInterval:40];
    [requestSerializer setCachePolicy:AFNET_CachePolicy];
    
    
    AFHTTPSessionManager * manager = [AFHTTPSessionManager manager];
    manager.securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    manager.securityPolicy.allowInvalidCertificates = YES;
    manager.securityPolicy.validatesDomainName = NO;
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html", nil];
    manager.securityPolicy.allowInvalidCertificates = YES;
    //    [manager setRequestSerializer:requestSerializer];
    if (dAppManager.currentUser.token) {
        NSLog(@"dAppManager.currentUser.token = %@",dAppManager.currentUser.token);
         [manager.requestSerializer setValue:dAppManager.currentUser.token forHTTPHeaderField:@"token"];
    }
    
    NSURLSessionDataTask * task = [manager DELETE:url parameters:params success:success failure:failure];
    return task;
}

#pragma mark - 读取数据 raw方式提交数据

/**
 *  POST请求
 *
 *  @prama url 相对路径
 *  @prama param 参数
 *  @prama resultBlock 请求成功时执行的代码块
 *  @prama failureBlock 请求失败信息时执行的代码块
 *
 */
+(void)POST_RAW:(NSString *_Nullable)url Param:(NSDictionary *_Nullable)param Result:(void (^_Nullable)(id _Nullable responseObject,NSError * _Nonnull error))resultBlock FailureBlock:(void (^_Nullable)(NSError * _Nonnull error))failureBlock{
    NSLog(@"==%@",param);
    //设置 AFHTTPRequestSerializer
    NSMutableURLRequest *request = [[AFHTTPRequestSerializer serializer] requestWithMethod:@"POST" URLString:url parameters:nil error:nil];
    request.timeoutInterval= 20.0;
    
    NSError *error1;
    NSString *jsonString  = param ? [MyTool dictionaryToJson:param] : [MyTool dictionaryToJson:@{}];
#if PROJECT_VERSION_PRO
    jsonString = [DH_EncryptAndDecrypt encryptWithContent:jsonString key:AppAesKey];
#endif
    NSData *postData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    [request setHTTPBody:postData];
    
    [request setValue:[NSString stringWithFormat:@"%lu",postData.length] forHTTPHeaderField:@"Content-Length"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    
    if (dAppManager.currentUser) {
        [request setValue:[NSString stringWithFormat:@"%@",dAppManager.currentUser.token] forHTTPHeaderField:@"token"];
        NSLog(@"===dAppManager.currentUser.getTokenString:%@",dAppManager.currentUser.token);
    }
    
    //设置 AFHTTPResponseSerializer
    AFHTTPResponseSerializer *responseSerializer = [AFHTTPResponseSerializer serializer];
    responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json",
                                                 @"text/html",
                                                 @"text/json",
                                                 @"text/javascript",
                                                 @"text/plain",
                                                 nil];
    AFHTTPSessionManager * sManager=[[AFHTTPSessionManager alloc]init];
    sManager.responseSerializer = responseSerializer;
    [[sManager dataTaskWithRequest:request completionHandler:^(NSURLResponse * _Nonnull response, id  _Nullable responseObject, NSError * _Nullable error) {
        if (!error) {
            //id data =[NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&error];
            NSString * data = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
            if (data.length > 0 && [data hasPrefix:@"\""]) {
                data = [data substringWithRange:NSMakeRange(1, data.length-2)];
            }
            //NSLog(@"====DH_EncryptAndDecrypt:%@",data);
#if PROJECT_VERSION_PRO
            data = [DH_EncryptAndDecrypt decryptWithContent:data key:AppAesKey];
#endif
            //NSLog(@"====DH_EncryptAndDecrypt1:%@",data);
            NSDictionary * dict = [MyTool stringTransformationDictionaryByJsonString:data];
            
            //NSLog(@"====DH_EncryptAndDecrypt2:%@",dict);
            resultBlock(nil,dict);
        } else {
            if (failureBlock) {
                failureBlock(error);
            }else{
                [SVProgressHUD showErrorWithStatus:@"请求失败,请稍后尝试"];
            }
            if (error) {
                NSLog(@"%@:%@",url,error);
            }
        }
    }] resume];
}

+(void)POST_RAW:(NSString *_Nullable)url Param:(NSDictionary *_Nullable)param Result:(void (^_Nullable)(id _Nullable responseObject,NSError * _Nonnull error))resultBlock{
    [self POST_RAW:url Param:param Result:resultBlock FailureBlock:nil];
}

/**
 *  上传图片/文件的POST请求
 *
 *  @prama url 相对路径
 *  @prama param 参数
 *  @prama resultBlock 请求成功时执行的代码块
 *  @prama failureBlock 请求失败信息时执行的代码块
 *
 */
+(void)POST_RAW_FILE:(NSString *)url Param:(NSDictionary *)param ConstructingBodyWithBlock:(void (^)(id <AFMultipartFormData> formData))block Success:(void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))successBlock Failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failureBlock{
    //设置 AFHTTPRequestSerializer
    AFHTTPRequestSerializer *requestSerializer =  [AFHTTPRequestSerializer serializer];
    requestSerializer.timeoutInterval= 20.0;
    if (dAppManager.currentUser) {
        [requestSerializer setValue:[NSString stringWithFormat:@"%@",dAppManager.currentUser.token] forHTTPHeaderField:@"token"];
        NSLog(@"===dAppManager.currentUser.getTokenString:%@",dAppManager.currentUser.token);
    }
    //1。创建管理者对象
    AFHTTPSessionManager *manager = [[AFHTTPSessionManager manager] initWithBaseURL:[NSURL URLWithString:mainUrl_Base]];
    manager.requestSerializer = requestSerializer;
    manager.responseSerializer = [AFHTTPResponseSerializer serializer];
    manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html",@"text/plain", nil];
    NSString *fullUrl = url;
    if (![url hasPrefix:@"http"]) {
        fullUrl = [NSString stringWithFormat:@"%@/%@", mainUrl_Base, url];
    }
    [manager POST:fullUrl parameters:nil constructingBodyWithBlock:block progress:^(NSProgress * _Nonnull uploadProgress) {
        //打印下上传进度
        NSLog(@"文件上传进度：%lf",1.0 *uploadProgress.completedUnitCount / uploadProgress.totalUnitCount);
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSString * data = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        if (data.length > 0 && [data hasPrefix:@"\""]) {
            data = [data substringWithRange:NSMakeRange(1, data.length-2)];
        }
#if PROJECT_VERSION_PRO || PROJECT_VERSION_TEST
        data = [DH_EncryptAndDecrypt decryptWithContent:data key:AppAesKey];
#endif
        NSDictionary * dict = [MyTool stringTransformationDictionaryByJsonString:data];
        if (successBlock) {
            successBlock(task,dict);
        }
    } failure:failureBlock];
}

@end
