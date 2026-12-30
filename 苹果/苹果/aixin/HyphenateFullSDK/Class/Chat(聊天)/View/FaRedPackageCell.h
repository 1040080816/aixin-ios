//
//  FaRedPackageCell.h
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
@protocol IconDelegate<NSObject>
-(void)transferValue:(id<IMessageModel>)value;
-(void)FaIconAction:(id<IMessageModel>)value;
-(void)LongAction:(id<IMessageModel>)value WithIndexPath:(NSIndexPath *)indexPath;
@end

@interface FaRedPackageCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) IBOutlet UIImageView *iconImage;
@property (weak, nonatomic) IBOutlet UIImageView *redPackage;

@property (weak, nonatomic) IBOutlet UILabel *cellContentLb
;

@property (weak, nonatomic) IBOutlet UILabel *cellSubContentLb;

@property (weak, nonatomic) IBOutlet UILabel *cellPromptLb;

@property (nonatomic,weak)id <IconDelegate> delegate;
@property (assign, nonatomic) id<IMessageModel> model;
@property (strong, nonatomic) EaseBubbleView *bubbleView;
@property (nonatomic,strong)NSIndexPath *indexPath;
-(void)fuzhi:(id<IMessageModel>)model WithIndexPath:(NSIndexPath *)indexPath;
- (void)cw_setRedPacketOpened:(BOOL)opened;
+ (CGFloat)cw_heightForWidth:(CGFloat)width;
@end
