//
//  InfoSet3Cell.h
//  hongbao
//
//  Created by luoping on 2017/3/2.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface InfoSet3Cell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *title;
- (IBAction)SwitchClick:(id)sender;
@property (weak, nonatomic) IBOutlet UISwitch *stch;
@property (strong, nonatomic) NSDate *lastPlaySoundDate;

@property (nonatomic,assign) BOOL isMessageControl;
@end
