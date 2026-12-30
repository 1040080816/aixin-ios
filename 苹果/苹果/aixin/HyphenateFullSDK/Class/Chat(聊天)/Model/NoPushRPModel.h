//
//  NoPushRPModel.h
//  hongbao
//
//  Created by luoping on 2017/3/20.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>
@class NoPushRPModelDetail;
@interface NoPushRPModel : JSONModel

@property(nonatomic,copy)NoPushRPModelDetail<Optional> *data;
@property(nonatomic,copy)NSString<Optional> *mark;
@end
@interface NoPushRPModelDetail : JSONModel

@property(nonatomic,copy)NSString<Optional> *getHead;
@property(nonatomic,copy)NSString<Optional> *money;
@property(nonatomic,copy)NSString<Optional> *sendHead;
@property(nonatomic,copy)NSString<Optional> *sendNickName;
@property(nonatomic,copy)NSString<Optional> *sendWord;
@property(nonatomic,copy)NSString<Optional> *updTime;


@end
