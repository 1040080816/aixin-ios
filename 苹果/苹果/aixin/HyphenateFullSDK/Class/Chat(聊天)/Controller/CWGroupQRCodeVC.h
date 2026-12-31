//
//  CWGroupQRCodeVC.h
//  hongbao
//
//  房间二维码页面（实现位于 ChatDetailViewController.m）
//

#import <UIKit/UIKit.h>

@interface CWGroupQRCodeVC : UIViewController
@property (nonatomic, copy) NSString *roomName;
@property (nonatomic, copy) NSString *roomNumber;
@property (nonatomic, copy) NSString *roomAvatar;
@property (nonatomic, copy) NSString *roomChatId;
@property (nonatomic, copy) NSString *roomPassword;
@property (nonatomic, assign) NSInteger roomType;
@end
