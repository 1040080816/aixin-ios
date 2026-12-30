//
//  NIMaTableViewCell.h
//  hongbao
//
//  Created by luoping on 2017/3/22.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface NIMaTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIView *bgView;
@property (weak, nonatomic) IBOutlet UILabel *redLabel;
@property (retain, nonatomic) id<IMessageModel> model;
@property (strong, nonatomic) EaseBubbleView *bubbleView;
-(void)fuzhi:(id<IMessageModel>)model;
@end
