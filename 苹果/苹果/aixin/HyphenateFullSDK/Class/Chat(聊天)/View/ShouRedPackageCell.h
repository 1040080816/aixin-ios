//
//  ShouRedPackageCell.h
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
@protocol RadRedPackageDelegate<NSObject>

-(void)RadRedPackageClick:(id<IMessageModel>)value;
-(void)RadIconRedPackageClick:(id<IMessageModel>)value;
-(void)RadLongAction:(id<IMessageModel>)value WithIndexPath:(NSIndexPath *)indexPath;
@end
@interface ShouRedPackageCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) IBOutlet UIImageView *iconImage;
@property (weak, nonatomic) IBOutlet UIImageView *redPackage;
@property (assign, nonatomic) id<IMessageModel> model;
@property (strong, nonatomic) EaseBubbleView *bubbleView;
@property(nonatomic,weak)id <RadRedPackageDelegate> delegate;
@property (weak, nonatomic) IBOutlet UILabel *cellContentLb
;

@property (weak, nonatomic) IBOutlet UILabel *cellSubContentLb;

@property (weak, nonatomic) IBOutlet UILabel *cellPromptLb;

@property (nonatomic,weak)NSIndexPath *indexPath;
-(void)fuzhi:(id<IMessageModel>)model WithIndexPath:(NSIndexPath *)indexPath;
- (void)cw_setRedPacketOpened:(BOOL)opened;
+ (CGFloat)cw_heightForWidth:(CGFloat)width;
@end
