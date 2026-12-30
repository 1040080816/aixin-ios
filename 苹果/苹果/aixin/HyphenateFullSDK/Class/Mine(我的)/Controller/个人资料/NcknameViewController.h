//
//  NcknameViewController.h
//  danche
//
//  Created by luoping on 2017/1/7.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^giveNcikName)(NSString * );

@interface NcknameViewController : BaseViewController

@property (nonatomic,strong)UITextField *nckNameTF;
@property (nonatomic ,strong)void (^block)(NSString *);
//@property (nonatomic,copy)NSString *nickNameString1;

@end
