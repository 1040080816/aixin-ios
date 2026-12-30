//
//  ZCZPlatformNoticeModel.h
//  hongbao
//
//  Created by admin on 2018/1/10.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZPlatformNoticeModel : NSObject

//content = "\U6d4b\U8bd5\U5e73\U53f0\U516c\U544a\U6d4b\U8bd5\U5e73\U53f0\U516c\U544a\U6d4b\U8bd5\U5e73\U53f0\U516c\U544a";
//createTime = "2017-12-30 16:30:05";
//createUserId = 0;
//id = 3;
//status = 0;
//title = "\U6d4b\U8bd5\U5e73\U53f0\U516c\U544a";

@property (nonatomic,copy) NSString * content;
@property (nonatomic,copy) NSString * createTime;
@property (nonatomic,copy) NSString * createUserId ;
@property (nonatomic,copy) NSString * id ;
@property (nonatomic,copy) NSString * status ;//0未读 1已读
@property (nonatomic,copy) NSString * title ;



@end
