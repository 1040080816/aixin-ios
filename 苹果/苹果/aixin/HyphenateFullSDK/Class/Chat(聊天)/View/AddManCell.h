//
//  AddManCell.h
//  hongbao
//
//  Created by luoping on 2017/3/6.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AddManCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *label1;
@property (weak, nonatomic) IBOutlet UIView *bgView;
@property (assign, nonatomic) id<IMessageModel> model;
@property (strong, nonatomic) EaseBubbleView *bubbleView;
-(void)fuzhi:(id<IMessageModel>)model;
@end
