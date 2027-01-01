//
//  CreateRoomAll.h
//  hongbao
//
//  Created by luoping on 2017/4/10.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CreateRoomAll : UIViewController
@property (weak, nonatomic) IBOutlet UIView *bgView;
- (IBAction)btn:(UIButton *)sender;
@property (nonatomic,copy)NSString *roomCardNumString;
@property (nonatomic,copy)NSString *customTitle;
@end
