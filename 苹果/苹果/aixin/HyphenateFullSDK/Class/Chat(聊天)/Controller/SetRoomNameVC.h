//
//  SetRoomNameVC.h
//  hongbao
//
//  Created by luoping on 2017/3/4.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface SetRoomNameVC : UIViewController
@property (weak, nonatomic) IBOutlet UITextField *tf1;
@property (nonatomic,copy)NSString *chatroomId;
@property (nonatomic,copy)NSString *titleName;
@property (nonatomic,copy)NSString *roomMasterName;
@property (nonatomic,copy)NSString *roomType;
@end
