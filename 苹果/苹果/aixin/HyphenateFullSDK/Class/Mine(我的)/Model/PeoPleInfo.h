//
//  PeoPleInfo.h
//  hongbao
//
//  Created by luoping on 2017/2/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>

@interface PeoPleInfo : JSONModel
@property(nonatomic,copy)NSString<Optional> *gold;
@property(nonatomic,strong)NSString <Optional> *head;
@property(nonatomic,copy)NSString<Optional> *loginName;
@property(nonatomic,copy)NSString<Optional> *nickName;
@property(nonatomic,copy)NSMutableString<Optional> *phone;
@property(nonatomic,copy)NSString<Optional> *score;
@end

