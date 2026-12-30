//
//  ExitCell.h
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ExitCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIButton *btn;
- (IBAction)btnClick:(UIButton *)sender;
@property (nonatomic,strong)void (^backCount)();
@end
