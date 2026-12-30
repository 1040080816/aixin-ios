//
//  LpPlaySound.h
//  hongbao
//
//  Created by luoping on 2017/3/13.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <AudioToolbox/AudioToolbox.h>
@interface LpPlaySound : NSObject{
      SystemSoundID soundID;
}
-(id)initForPlayingVibrate;
-(id)initForPlayingSystemSoundEffectWith:(NSString *)resourceName ofType:(NSString *)type;
 -(id)initForPlayingSoundEffectWith:(NSString *)filename;
-(void)play;

@end
