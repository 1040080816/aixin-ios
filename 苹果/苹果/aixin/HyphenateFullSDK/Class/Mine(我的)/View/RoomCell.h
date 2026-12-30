//
//  RoomCell.h
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface RoomCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *fangka;
@property (weak, nonatomic) IBOutlet UILabel *jinbi;
@property (weak, nonatomic) IBOutlet UILabel *sign;
@property (weak, nonatomic) IBOutlet UIButton *buy;

- (IBAction)buyClick:(UIButton *)sender;
@property (nonatomic,strong) void (^buyBlock)();
@property (weak, nonatomic) IBOutlet UIImageView *bgImage;
@end
