//
//  SendSingleView.h
//  daijia
//
//  Created by admin on 16/12/1.
//  Copyright © 2016年 haoniu. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef void(^SendSingleViewBlock)(NSInteger selectIndex,NSString *oneRowStr,NSString *twoRowStr);

typedef enum {
    state_homePsd,
    state_CL,
}viewState;

@interface SendSingleView : UIView

@property (nonatomic,copy) SendSingleViewBlock sendSingleViewBlock;

-(id)shareInstance:(NSInteger)state;

@end
