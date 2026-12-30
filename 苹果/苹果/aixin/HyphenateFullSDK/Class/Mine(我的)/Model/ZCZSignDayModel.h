//
//  ZCZSignDayModel.h
//  hongbao
//
//  Created by admin on 2017/12/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZSignDayModel : NSObject

//createTime = "2017-12-04 15:02:06";
//id = 32;
//lastTime = "<null>";
//seriesCount = 1;
//signCredit = 100;
//userId = 8;

@property (nonatomic,copy) NSString *createTime;
@property (nonatomic,copy) NSString *id;
@property (nonatomic,copy) NSString *lastTime;
@property (nonatomic,copy) NSString *seriesCount;
@property (nonatomic,copy) NSString *signCredit;
@property (nonatomic,copy) NSString *userId ;

@end
