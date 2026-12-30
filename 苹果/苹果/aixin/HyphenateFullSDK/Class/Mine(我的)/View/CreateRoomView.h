//
//  CreateRoomView.h
//  RedPackage
//
//  Created by luoping on 2017/1/21.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CreateRoomView : UIView
-(void)createWithSEL:(SEL)sel WithVC:(UIViewController *)vc;
@property (nonatomic,strong)UITextField *tf1;
@property (nonatomic,strong)UITextField *tf2;
@property (nonatomic,strong)UITextField *tf3;
@property (nonatomic,strong)UITextField *tf4;
@property (nonatomic,strong)UITextField *tf5;
@property (nonatomic,strong)UITextField *tf6;
@property (nonatomic,strong)UITextField *tf7;
@property (nonatomic ,copy)NSString *type;
@end
