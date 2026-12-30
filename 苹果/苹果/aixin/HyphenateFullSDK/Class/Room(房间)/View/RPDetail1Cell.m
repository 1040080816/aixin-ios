//
//  RPDetail1Cell.m
//  hongbao
//
//  Created by luoping on 2017/2/8.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "RPDetail1Cell.h"

@implementation RPDetail1Cell

-(void)setStatusViewShowWithStatus:(NSInteger)status{
    if (status == 0) {
        [self.cellStatusIV setImage:[UIImage imageNamed:@"img_sqzj"]];
        self.cellStatusLb.text = @"手气最佳";
        self.cellStatusLb.textColor = RGB(255, 118, 57);
    }
//    }else{
//        [self.cellStatusIV setImage:[UIImage imageNamed:@"img_sqzc"]];
//        self.cellStatusLb.text = @"手气最差";
//        self.cellStatusLb.textColor = RGBJ(163);
//    }
}

- (void)awakeFromNib {
    [super awakeFromNib];
    self.iconImag.layer.cornerRadius = 5;
    self.iconImag.layer.masksToBounds = YES;
    
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    
}

@end
