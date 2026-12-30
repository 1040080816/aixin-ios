//
//  ZCZFirDerailMRModel.h
//  hongbao
//
//  Created by admin on 2018/1/22.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZFirDerailMRModel : NSObject

//build = 1;
//"created_at" = 1516372942;
//"distribution_name" = "xdfy: Epas Interactive (Shanghai)";
//"minimum_os_version" = "9.0";
//"release_type" = inhouse;
//"supported_platform" = "<null>";
//"ui_device_family" = "<null>";
//"ui_required_device_capabilities" = "<null>";
//version = "1.1.7";

@property (nonatomic,copy) NSString * build;
@property (nonatomic,copy) NSString * created_at;
@property (nonatomic,copy) NSString * distribution_name;
@property (nonatomic,copy) NSString * minimum_os_version;
@property (nonatomic,copy) NSString * release_type;
@property (nonatomic,copy) NSString * supported_platform;
@property (nonatomic,copy) NSString * ui_device_family;
@property (nonatomic,copy) NSString * ui_required_device_capabilities;
@property (nonatomic,copy) NSString * version;
@property (nonatomic,copy) NSString * versionShort;

@end
