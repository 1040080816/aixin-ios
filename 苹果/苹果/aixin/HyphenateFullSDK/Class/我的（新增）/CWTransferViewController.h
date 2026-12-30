//
//  CWTransferViewController.h
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@protocol CWTransferViewControllerDelegate<NSObject>

-(void)TransforDelegateWithParams:(NSDictionary *)dic;

@end

@interface CWTransferViewController : BaseViewController

@property (nonatomic, copy) NSDictionary* dict;
@property (nonatomic, copy) NSString *userid;


@property (weak, nonatomic) IBOutlet UIImageView *userIcon;
@property (weak, nonatomic) IBOutlet UILabel *userNameLB;
@property (weak, nonatomic) IBOutlet UITextField *moneyTF;

@property (nonatomic,weak) id<CWTransferViewControllerDelegate>delegate;
@property (nonatomic,copy)NSString *name;
@end

NS_ASSUME_NONNULL_END
