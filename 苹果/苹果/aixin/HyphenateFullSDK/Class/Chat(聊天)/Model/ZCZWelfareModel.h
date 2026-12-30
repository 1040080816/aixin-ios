//
//  ZCZWelfareModel.h
//  hongbao
//
//  Created by admin on 2017/12/12.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZWelfareModel : NSObject

//children =             (
//);
//id = 11;
//itemCode = "WELFARE_SHUN_ZI";
//itemName = "\U987a\U5b50";
//orderby = 1;
//parentCode = WELFARE;
//parentName = "\U798f\U5229";
//remartk = "9.99";
//status = 0;

@property (nonatomic,strong) NSArray * children;
@property (nonatomic,copy) NSString * id;
@property (nonatomic,copy) NSString * itemCode ;
@property (nonatomic,copy) NSString * itemName;
@property (nonatomic,copy) NSString * orderby;
@property (nonatomic,copy) NSString * parentCode ;
@property (nonatomic,copy) NSString * parentName;
@property (nonatomic,copy) NSString * remartk;
@property (nonatomic,copy) NSString * status;

@end
