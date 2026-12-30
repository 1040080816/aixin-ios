//
//  TranforMoneyCell2.h
//  hongbao
//
//  Created by luoping on 2017/3/17.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FaRedPackageCell.h"
@protocol TranforDeleagte1<NSObject>
-(void)TranforClick1:(id<IMessageModel>)value;
-(void)TranforIconRedPackageClick1:(id<IMessageModel>)value;
-(void)TranforLongAction1:(id<IMessageModel>)value WithIndexPath:(NSIndexPath *)indexPath;
@end
@interface TranforMoneyCell2 : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) IBOutlet UIImageView *iconImage;
@property (weak, nonatomic) IBOutlet UIImageView *redPackage;
@property(nonatomic,assign)id <TranforDeleagte1> delegate;
@property (retain, nonatomic) id<IMessageModel> model;
-(void)fuzhi:(id<IMessageModel>)model;
@property (weak, nonatomic) IBOutlet UILabel *label1;
@property (weak, nonatomic) IBOutlet UILabel *label2;
@property (strong, nonatomic) EaseBubbleView *bubbleView;
@end
