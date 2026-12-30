//
//  TranforMoneyCell2.m
//  hongbao
//
//  Created by luoping on 2017/3/17.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "TranforMoneyCell2.h"

@implementation TranforMoneyCell2

- (void)awakeFromNib {
    [super awakeFromNib];
    [super awakeFromNib];
    self.iconImage.image = [UIImage imageNamed:@"defaoutUser"];
//    self.iconImage.layer.cornerRadius = 20;
//    self.iconImage.layer.masksToBounds = YES;
    self.iconImage.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(click)];
    [self.iconImage addGestureRecognizer:tap];
    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(click1)];
    self.redPackage.userInteractionEnabled = YES;
    [self.redPackage addGestureRecognizer:tap1];
     self.nameLabel.textColor = [UIColor grayColor];
}
-(void)click{
    
     [self.delegate TranforIconRedPackageClick1:self.model];

}
-(void)fuzhi:(id<IMessageModel>)model{
    self.model = model;
}
-(void)click1{
    
    
   
}
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
