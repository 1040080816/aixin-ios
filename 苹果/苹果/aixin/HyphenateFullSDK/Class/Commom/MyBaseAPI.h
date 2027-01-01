#import <Foundation/Foundation.h>
#import <MobileCoreServices/MobileCoreServices.h>
#import <SystemConfiguration/SystemConfiguration.h>  
#import "AFNetworking.h"


#define AFNETWORKING_ALLOW_INVALID_SSL_CERTIFICATES
@interface MyBaseAPI :  NSObject


#pragma mark - HTTP-API
/**
 *  发送一个GET请求
 *
 *  @param url     请求路径
 *  @param params  请求参数
 *  @param success 请求成功后的回调（请将请求成功后想做的事情写到这个block中）
 *  @param failure 请求失败后的回调（请将请求失败后想做的事情写到这个block中）
 *  @return 请求
 */
NS_ASSUME_NONNULL_BEGIN
+ (NSURLSessionDataTask *)get:(NSString *)url params:(NSDictionary *)params success:(void (^)(NSURLSessionDataTask *__unused task, id responseObject))success failure:(void (^)(NSURLSessionDataTask *task, NSError *error))failure;


/**
 *  发送一个GET请求
 *
 *  @param url     请求路径
 *  @param params  请求参数
 *  @param headers 请求头
 *  @param success 请求成功后的回调（请将请求成功后想做的事情写到这个block中）
 *  @param failure 请求失败后的回调（请将请求失败后想做的事情写到这个block中）
 *  @return 请求
 */
+ (NSURLSessionDataTask *)get:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *operation, id responseObject))success failure:(void (^)(NSURLSessionDataTask *operation, NSError *error))failure;


/**
 *  发送一个POST请求
 *
 *  @param url     请求路径
 *  @param params  请求参数
 *  @param success 请求成功后的回调（请将请求成功后想做的事情写到这个block中）
 *  @param failure 请求失败后的回调（请将请求失败后想做的事情写到这个block中）
 *  @return 请求
 */
+ (NSURLSessionDataTask *)post:(NSString *)url
                        params:(NSDictionary *)params
                       success:(void (^)(NSURLSessionDataTask * _Nullable __unused task, id _Nullable responseObject))success
                       failure:(void (^)(NSURLSessionDataTask * __unused _Nullable task, NSError * _Nullable error))failure;

/**
 *  发送一个POST请求
 *
 *  @param url     请求路径
 *  @param params  请求参数
 *  @param headers 请求头
 *  @param success 请求成功后的回调（请将请求成功后想做的事情写到这个block中）
 *  @param failure 请求失败后的回调（请将请求失败后想做的事情写到这个block中）
 *  @return 请求
 */
+ (NSURLSessionDataTask *)post:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *operation, id responseObject))success failure:(void (^)(NSURLSessionDataTask *operation, NSError *error))failure;


/**
 *  发送一个POST 且上传Data数据
 *
 *  @param URLString       请求路径
 *  @param parameters      请求参数
 *  @param timeoutInterval 超时时间
 *  @param cachePolicy     缓存策略
 *  @param block           上传数据
 */
+ (NSURLSessionDataTask *)POST:(NSString *)aURLString
                      parameters:(NSDictionary *)parameters
                 timeoutInterval:(NSTimeInterval)timeoutInterval
                     CachePolicy:(NSURLRequestCachePolicy)cachePolicy
       constructingBodyWithBlock:(void (^)(id <AFMultipartFormData> formData))block
                         success:(void (^)(NSURLSessionDataTask *operation, id responseObject))success
                         failure:(void (^)(NSURLSessionDataTask *operation, NSError *error))failure;



/**
 *  发送一个put请求
 *
 *  @param url     请求路径
 *  @param params  请求参数
 *  @param headers 请求头
 *  @param success 请求成功后的回调（请将请求成功后想做的事情写到这个block中）
 *  @param failure 请求失败后的回调（请将请求失败后想做的事情写到这个block中）
 *  @return 请求
 */

+ (NSURLSessionDataTask *)put:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *operation, id responseObject))success failure:(void (^)(NSURLSessionDataTask *operation, NSError *error))failure;



/**
 *  发送一个deleted请求
 *
 *  @param url     请求路径
 *  @param params  请求参数
 *  @param headers 请求头
 *  @param success 请求成功后的回调（请将请求成功后想做的事情写到这个block中）
 *  @param failure 请求失败后的回调（请将请求失败后想做的事情写到这个block中）
 *  @return 请求
 */

+ (NSURLSessionDataTask *)deleted:(NSString *)url params:(NSDictionary *)params header:(NSDictionary *)headers success:(void (^)(NSURLSessionDataTask *operation, id responseObject))success failure:(void (^)(NSURLSessionDataTask *operation, NSError *error))failure;
NS_ASSUME_NONNULL_END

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
+(void)POST_RAW:(NSString *_Nullable)url Param:(NSDictionary *_Nullable)param Result:(void (^_Nullable)(id _Nullable responseObject,NSError * _Nonnull error))resultBlock FailureBlock:(void (^_Nullable)(NSError * _Nonnull error))failureBlock;
+(void)POST_RAW:(NSString *_Nullable)url Param:(NSDictionary *_Nullable)param Result:(void (^_Nullable)(id _Nullable responseObject,NSError * _Nonnull error))resultBlock;
/**
 *  上传图片/文件的POST请求
 *
 *  @prama url 相对路径
 *  @prama param 参数
 *  @prama resultBlock 请求成功时执行的代码块
 *  @prama failureBlock 请求失败信息时执行的代码块
 *
 */
+(void)POST_RAW_FILE:(NSString *)url Param:(NSDictionary *)param ConstructingBodyWithBlock:(void (^)(id <AFMultipartFormData> formData))block Success:(void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success Failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failureBlock;

@end
