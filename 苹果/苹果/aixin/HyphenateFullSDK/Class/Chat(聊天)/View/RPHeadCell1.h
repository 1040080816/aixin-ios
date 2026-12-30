//
//  RPHeadCell1.h
//  hongbao
//
//  Created by luoping on 2017/3/20.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface RPHeadCell1 : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *iconImg;
@property (weak, nonatomic) IBOutlet UILabel *userName;
@property (weak, nonatomic) IBOutlet UILabel *msg;
+ (CGFloat)cw_heightForWidth:(CGFloat)width;
@end
