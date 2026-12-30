//
//  BannerModel.h
//  hongbao
//
//  Created by luoping on 2017/3/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <JSONModel/JSONModel.h>

@interface BannerModel : JSONModel

@property(nonatomic,copy)NSString<Optional> *url;
@property(nonatomic,copy)NSString<Optional> *status;
@property(nonatomic,copy)NSString<Optional> *name;
@property(nonatomic,copy)NSString<Optional> *Id;

@end
