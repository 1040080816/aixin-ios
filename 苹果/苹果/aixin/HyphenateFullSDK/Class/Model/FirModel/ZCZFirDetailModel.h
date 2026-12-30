//
//  ZCZFirDetailModel.h
//  hongbao
//
//  Created by admin on 2018/1/22.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ZCZFirDerailMRModel.h"

@interface ZCZFirDetailModel : NSObject

//"bundle_id" = "com.haoniu.ZCZ.QuQiangHongBao";
//"combo_app_info" =             {
//    "bundle_id" = "com.haoniu.qwhb";
//    "created_at" = 1516354908;
//    "genre_id" = 0;
//    "has_combo" = 1;
//    "icon_url" = "https://oivkbuqoc.qnssl.com/519f47e1864a765258ea2c1018abb51707f19df9?tmp=1516615253.3630557";
//    id = 5a61bd5c959d693a87d63b0b;
//    "is_opened" = 1;
//    name = "\U8da3\U62a2\U7ea2\U5305";
//    short = qqhb666;
//    type = android;
//    "user_id" = 5805ed1d959d6965de00057c;
//    "web_template" = default;
//};
//"created_at" = 1516368217;
//"custom_market_url" = "";
//"expired_at" = 1524150125;
//"genre_id" = 0;
//"has_combo" = 1;
//"icon_url" = "https://oivkbuqoc.qnssl.com/e5ba34066ba78e6f0851d63d4c61b0b9ebd24130?tmp=1516615253.362544";
//id = 5a61f159548b7a7f9734e476;
//"is_opened" = 1;
//"master_release" =             {
//    build = 1;
//    "created_at" = 1516372942;
//    "distribution_name" = "xdfy: Epas Interactive (Shanghai)";
//    "minimum_os_version" = "9.0";
//    "release_type" = inhouse;
//    "supported_platform" = "<null>";
//    "ui_device_family" = "<null>";
//    "ui_required_device_capabilities" = "<null>";
//    version = "1.1.7";
//};
//name = "\U8da3\U62a2\U7ea2\U5305";
//"org_id" = 5805ec247e4ff0357a562cbc;
//short = qqhb888;
//type = ios;
//"updated_at" = 1516374125;
//"user_id" = 5805ed1d959d6965de00057c;
//"web_template" = default;


@property (nonatomic,copy) NSString * bundle_id;
//combo_app_info
//" =             {
//    "bundle_id" = "com.haoniu.qwhb";
//    "created_at" = 1516354908;
//    "genre_id" = 0;
//    "has_combo" = 1;
//    "icon_url" = "https://oivkbuqoc.qnssl.com/519f47e1864a765258ea2c1018abb51707f19df9?tmp=1516615253.3630557";
//    id = 5a61bd5c959d693a87d63b0b;
//    "is_opened" = 1;
//    name = "\U8da3\U62a2\U7ea2\U5305";
//    short = qqhb666;
//    type = android;
//    "user_id" = 5805ed1d959d6965de00057c;
//    "web_template" = default;
//};
@property (nonatomic,copy) NSString * created_at;
@property (nonatomic,copy) NSString * custom_market_url;
@property (nonatomic,copy) NSString * expired_at;
@property (nonatomic,copy) NSString * genre_id;
@property (nonatomic,copy) NSString * has_combo;
@property (nonatomic,copy) NSString * icon_url;
@property (nonatomic,copy) NSString * id;
@property (nonatomic,copy) NSString * is_opened;
@property (nonatomic,strong) ZCZFirDerailMRModel *master_release;
//"master_release" =             {
//    build = 1;
//    "created_at" = 1516372942;
//    "distribution_name" = "xdfy: Epas Interactive (Shanghai)";
//    "minimum_os_version" = "9.0";
//    "release_type" = inhouse;
//    "supported_platform" = "<null>";
//    "ui_device_family" = "<null>";
//    "ui_required_device_capabilities" = "<null>";
//    version = "1.1.7";
//};
@property (nonatomic,copy) NSString * name ;
@property (nonatomic,copy) NSString * org_id;

@property (nonatomic,copy) NSString * type;
@property (nonatomic,copy) NSString * updated_at;
@property (nonatomic,copy) NSString * user_id;
@property (nonatomic,copy) NSString * web_template;


@end
