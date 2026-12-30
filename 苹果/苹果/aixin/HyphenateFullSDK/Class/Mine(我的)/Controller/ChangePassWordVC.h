//
//  ChangePassWordVC.h
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ChangePassWordVC : UIViewController
@property (weak, nonatomic) IBOutlet UITextField *oldPdTF;
@property (weak, nonatomic) IBOutlet UITextField *npdTF;
@property (weak, nonatomic) IBOutlet UITextField *anpdTf;
@property (weak, nonatomic) IBOutlet UIButton *btn1;

- (IBAction)sureChange:(UIButton *)sender;
- (IBAction)backClick:(UIButton *)sender;

@end
