//
//  InfoSet3Cell.m
//  hongbao
//
//  Created by luoping on 2017/3/2.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "InfoSet3Cell.h"
#import <AudioToolbox/AudioToolbox.h>
#import "LpPlaySound.h"
@implementation InfoSet3Cell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (IBAction)SwitchClick:(id)sender {
    UISwitch *switch1 = (UISwitch *)sender;
    
    if (_isMessageControl) {
        return;
        if(switch1.on){
            LpPlaySound *playSound =[[LpPlaySound alloc]initForPlayingVibrate];
            [playSound play];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"Off" object:nil];
            [MyTool SetInfoWith:@"switch" AndValue:@"off"];
            [self savePushOptionsWithIsPush:NO];
            
        }else{
            [[EMCDDeviceManager sharedInstance] playNewMessageSound];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"On" object:nil];
            [MyTool SetInfoWith:@"switch" AndValue:@"on"];
            [self savePushOptionsWithIsPush:YES];
        }
    }else{
        if(switch1.on){
            [[EMCDDeviceManager sharedInstance] playNewMessageSound];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"On" object:nil];
            [MyTool SetInfoWith:@"switch" AndValue:@"on"];
            [self savePushOptionsWithIsPush:YES];
        }else{
            LpPlaySound *playSound =[[LpPlaySound alloc]initForPlayingVibrate];
            [playSound play];
            [[NSNotificationCenter defaultCenter]postNotificationName:@"Off" object:nil];
            [MyTool SetInfoWith:@"switch" AndValue:@"off"];
            [self savePushOptionsWithIsPush:NO];
        }
    }
    
    
    
}
//推送设置
- (void)savePushOptionsWithIsPush:(BOOL)ctr{
    EMPushOptions *options = [[EMClient sharedClient] pushOptions];
    options.displayStyle = EMPushDisplayStyleSimpleBanner;
    //接收推送
    if (ctr == NO) {
        options.noDisturbStatus = EMPushNoDisturbStatusDay;
        options.noDisturbingStartH = 0;
        options.noDisturbingEndH = 24;
        
    }else{
        //不接收推送
        options.noDisturbStatus = EMPushNoDisturbStatusClose;
        options.noDisturbingStartH = -1;
        options.noDisturbingEndH = -1;
        
    }
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        EMError *error = nil;
        
        error = [[EMClient sharedClient] updatePushOptionsToServer];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!error) {
                NSLog(@"成功");
            } else {
                NSLog(@"%@",error.errorDescription);
            }
        });
        
    });
    
    
    
    
}
@end
