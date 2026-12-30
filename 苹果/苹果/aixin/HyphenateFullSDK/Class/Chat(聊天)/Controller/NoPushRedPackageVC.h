//
//  NoPushRedPackageVC.h
//  hongbao
//
//  Created by luoping on 2017/3/17.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"
@protocol NoPushRedPackageDelegate<NSObject>
-(void)NoPushRedPackageDelegateWithParms:(NSDictionary *)dic;
@end

@interface NoPushRedPackageVC : BaseViewController
@property (nonatomic,weak) id<NoPushRedPackageDelegate>delegate;
@property (nonatomic,copy)NSString *name1;
@end
