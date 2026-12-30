//
//  ZCZApplyListModel.h
//  hongbao
//
//  Created by admin on 2018/1/4.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZApplyListModel : NSObject

//applyBeforeProxy = 0;
//applyProxy = 1;
//applyUserId = 77;
//approverUserId = 0;
//content = "";
//createTime = "2018-01-02 15:46:32";
//id = 32;
//nickname = 122;
//phone = 18055885585;
//remark = vghy;
//status = 2;

@property (nonatomic,copy) NSString* applyBeforeProxy;
@property (nonatomic,copy) NSString* applyProxy;
@property (nonatomic,copy) NSString* applyUserId;
@property (nonatomic,copy) NSString* approverUserId;
@property (nonatomic,copy) NSString* content;
@property (nonatomic,copy) NSString* createTime;
@property (nonatomic,copy) NSString* weixinNum;
@property (nonatomic,copy) NSString* id;
@property (nonatomic,copy) NSString* nickname;
@property (nonatomic,copy) NSString* phone;
@property (nonatomic,copy) NSString* remark;
@property (nonatomic,copy) NSString* status;

@property (nonatomic,assign) BOOL isRead;

@end
