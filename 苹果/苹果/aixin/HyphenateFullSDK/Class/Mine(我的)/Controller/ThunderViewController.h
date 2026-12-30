//
//  ThunderViewController.h
//  hongbao
//
//  Created by luoping on 2017/4/10.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ThunderViewController : UIViewController
@property (weak, nonatomic) IBOutlet UITextField *roomName;
@property (weak, nonatomic) IBOutlet UITextField *redPackageNum;
@property (weak, nonatomic) IBOutlet UITextField *money;
@property (weak, nonatomic) IBOutlet UILabel *peilvLabel;
@property (weak, nonatomic) IBOutlet UITextField *roomCardNum;
@property (weak, nonatomic) IBOutlet UITextField *roomPd;
@property (weak, nonatomic) IBOutlet UIButton *createRoomBtn;
- (IBAction)btnClick:(UIButton *)sender;
@property (nonatomic,copy)NSString *roomCardNumString;
@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;
@end
