//
//  WXPayViewController.h
//  hongbao
//
//  Created by luoping on 2017/5/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface WXPayViewController : UIViewController
@property (weak, nonatomic) IBOutlet UITextField *tf1;
@property (weak, nonatomic) IBOutlet UITextField *tf2;
- (IBAction)btnClick:(UIButton *)sender;
@property (weak, nonatomic) IBOutlet UIImageView *duiImage;
@property (weak, nonatomic) IBOutlet UIButton *btn;
- (IBAction)payClick:(UIButton *)sender;
@property (weak, nonatomic) IBOutlet UIButton *btn1;

@end
