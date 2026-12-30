//
//  AllCell.h
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AllCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *label1;

+ (CGFloat)cw_rowHeightForWidth:(CGFloat)width;
@end
