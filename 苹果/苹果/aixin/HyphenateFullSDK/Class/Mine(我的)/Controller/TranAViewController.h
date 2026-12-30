//
//  TranAViewController.h
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface TranAViewController : UIViewController
@property (weak, nonatomic) IBOutlet UILabel *bzLabel;
@property (weak, nonatomic) IBOutlet UITextView *bzTV;
@property (weak, nonatomic) IBOutlet UITextField *countTF;
@property (weak, nonatomic) IBOutlet UIButton *btn1;
- (IBAction)btnClick:(UIButton *)sender;
- (IBAction)backClick:(UIButton *)sender;

@end
