//
//  LoginModel.h
//  hongbao
//
//  Created by luoping on 2017/2/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>
@class LoginModelData;
@interface LoginModel : JSONModel
@property(nonatomic,copy)NSString<Optional> *code;
@property(nonatomic,strong)LoginModelData <Optional> *data;
@property(nonatomic,copy)NSString<Optional> *info;
@property(nonatomic,copy)NSString<Optional> *status;
@end
@interface LoginModelData : JSONModel
@property(nonatomic,copy)NSString<Optional> *password;
@property(nonatomic,copy)NSString<Optional> *username;
@property(nonatomic,copy)NSString<Optional> *head;
@property(nonatomic,copy)NSString<Optional> *nickname;
@end
