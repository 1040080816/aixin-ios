//
//  RPDetail1Cell.h
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface RPDetail1Cell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *money;
@property (weak, nonatomic) IBOutlet UILabel *name;
@property (weak, nonatomic) IBOutlet UILabel *time;
@property (weak, nonatomic) IBOutlet UIImageView *iconImag;

@property (weak, nonatomic) IBOutlet UIView *cellStatusView;
@property (weak, nonatomic) IBOutlet UIImageView *cellStatusIV;
@property (weak, nonatomic) IBOutlet UILabel *cellStatusLb;
@property (weak, nonatomic) IBOutlet UILabel *cellStatusStrLb;

-(void)setStatusViewShowWithStatus:(NSInteger)status;

+ (CGFloat)cw_rowHeightForWidth:(CGFloat)width;
@end
