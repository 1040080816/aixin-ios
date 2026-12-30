//
//  RedPackageDetail.h
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "BaseViewController.h"

#import "HBFilterModel.h"

#import "ZCZHXRedSuccessModel.h"

@interface RedPackageDetail : BaseViewController
@property (nonatomic,copy)NSString *name;
@property (nonatomic,copy)NSString *redPackageId;
@property (nonatomic,copy)NSString *type;

@property (nonatomic,strong)HBFilterModel *model1;
@property (nonatomic,assign)BOOL isLoadData;
@property (nonatomic,copy)NSString *redPackageMaster;
@property (nonatomic,copy)NSString *roomType;

@property (nonatomic,strong)ZCZHXRedMsgModel *redMsgModel;
@property (nonatomic,strong) ZCZHomeListModel *homeListModel;

@property (nonatomic,strong)ZCZHXRedSuccessModel *redSuccessModel;
@end
