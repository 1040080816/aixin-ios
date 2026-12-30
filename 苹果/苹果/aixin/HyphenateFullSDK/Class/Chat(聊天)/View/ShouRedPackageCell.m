//
//  ShouRedPackageCell.m
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ShouRedPackageCell.h"

@implementation ShouRedPackageCell
@synthesize bubbleView = _bubbleView;
- (void)awakeFromNib {
    [super awakeFromNib];
    self.nameLabel.textColor = [UIColor grayColor];
    self.iconImage.image = [UIImage imageNamed:@"defaoutUser"];
//    self.iconImage.layer.cornerRadius = 20;
//    self.iconImage.layer.masksToBounds = YES;
    self.iconImage.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(click)];
    [self.iconImage addGestureRecognizer:tap];
    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(click1)];
    self.redPackage.userInteractionEnabled = YES;
    [self.redPackage addGestureRecognizer:tap1];
    UILongPressGestureRecognizer *longTap = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(click3)];
    [self.redPackage addGestureRecognizer:longTap];
    self.nameLabel.textColor = [UIColor grayColor];
}

-(void)click{
    [self.delegate RadIconRedPackageClick:self.model];
}

-(void)click1{
   [self.delegate RadRedPackageClick:self.model];
    
    NSMutableDictionary * dict = [NSMutableDictionary dictionaryWithDictionary:self.model.message.ext];
    
    [dict setObject:@"1" forKey:@"isclick"];
    self.model.message.ext = dict;
    [[EMClient sharedClient].chatManager updateMessage:self.model.message completion:^(EMMessage *aMessage, EMError *aError) {
        
    }];
    
    if ([dict[@"type"] isKindOfClass:[NSNull class]]) {
        self.redPackage.image=[UIImage imageNamed:@"hongbao_ylqy"];
    }
    else
    {
        self.redPackage.image=[UIImage imageNamed:@"hongbao_ylqy"];
    }
}

-(void)click3{
    [self.delegate RadLongAction:self.model WithIndexPath:self.indexPath];
}

-(void)fuzhi:(id<IMessageModel>)model WithIndexPath:(NSIndexPath *)indexPath{
    self.indexPath= indexPath;
    self.model = model;
    
    NSMutableDictionary * dict = [NSMutableDictionary dictionaryWithDictionary:self.model.message.ext];
    
    if ([dict[@"type"] isKindOfClass:[NSNull class]]) {
        if (![MyTool isObjectNULL:dict[@"isclick"]]) {
            self.redPackage.image=[UIImage imageNamed:@"hongbao_ylqy"];
        }
        else
        {
            self.redPackage.image=[UIImage imageNamed:@"hongbao_wlq"];
        }
    }
    else
    {
        if (![MyTool isObjectNULL:dict[@"isclick"]]) {
            
            self.redPackage.image=[UIImage imageNamed:@"hongbao_ylqy"];
            
        }else{
            self.redPackage.image=[UIImage imageNamed:@"hongbao_wlq"];
        }
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
