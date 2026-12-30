//
//  CWEWMViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWEWMViewController.h"
#import "DHSheetView.h"

@interface CWEWMViewController ()
{
    UIImageView* _QRCodeView;
    
    DHSheetView* _sheetView;
}
@end

@implementation CWEWMViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"我的二维码";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    [self createView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createView
{
    UIView* bgView=[[UIView alloc] initWithFrame:CGRectMake(15, 50, SCREEN_WIDTH-30, SCREEN_WIDTH+60)];
    bgView.backgroundColor=[UIColor whiteColor];
    bgView.layer.cornerRadius=5.0f;
    bgView.layer.masksToBounds=YES;
    [self.view addSubview:bgView];
    
    UIImageView* headView=[[UIImageView alloc] initWithFrame:CGRectMake(15, 20, 60, 60)];
    [headView sd_setImageWithURL:[NSURL URLWithString:dAppManager.currentUser.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    [bgView addSubview:headView];
    
    UILabel* nameLabel=[[UILabel alloc] initWithFrame:CGRectMake(85, 25, SCREEN_WIDTH/2, 20)];
    nameLabel.text=dAppManager.currentUser.nickName;
    nameLabel.textColor=RGBA(70, 70, 70, 1);
    [bgView addSubview:nameLabel];
    
    UILabel* phoneLabel=[[UILabel alloc] initWithFrame:CGRectMake(85, 55, SCREEN_WIDTH/2, 20)];
    phoneLabel.text=[NSString stringWithFormat:@"爱信号：%@",dAppManager.currentUser.phone];
    phoneLabel.textColor=[UIColor grayColor];
    [bgView addSubview:phoneLabel];
    
    _QRCodeView=[[UIImageView alloc] initWithFrame:CGRectMake(50, 120, SCREEN_WIDTH-130, SCREEN_WIDTH-130)];
    _QRCodeView.userInteractionEnabled=YES;
    [bgView addSubview:_QRCodeView];
    
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    // 2. 恢复滤镜的默认属性
    [filter setDefaults];
    // 3. 将字符串转换成NSData
    ZCZUserModel* model=[MyTool getUserModel];
    
//    NSString *urlStr = [NSString stringWithFormat:@"%@%@",dAppManager.commonModel.shareUrl,dAppManager.currentUser.inviteCode];
    NSDictionary* dic=@{@"name":dAppManager.currentUser.nickName,
                        @"phone":dAppManager.currentUser.phone,
                        @"headImg":dAppManager.currentUser.avatarUrl
                        };
    NSString* jsonStr=[MyTool dictionaryToJson:dic];
    jsonStr = [DH_EncryptAndDecrypt encryptWithContent:jsonStr key:AppAesKey];

    NSData *data = [jsonStr dataUsingEncoding:NSUTF8StringEncoding];
    
    // 4. 通过KVO设置滤镜inputMessage数据
    [filter setValue:data forKey:@"inputMessage"];
    // 5. 获得滤镜输出的图像
    CIImage *outputImage = [filter outputImage];
    // 6. 将CIImage转换成UIImage，并显示于imageView上 (此时获取到的二维码比较模糊,所以需要用下面的createNonInterpolatedUIImageFormCIImage方法重绘二维码)
    UIImage *uiimage = [self createNonInterpolatedUIImageFormCIImage:outputImage withSize:_QRCodeView.frame.size.width];//重绘二维码,使其显示清晰
    // 5.开启图形上下文
    UIGraphicsBeginImageContext(uiimage.size);
    // 6.画二维码的图片
    [uiimage drawInRect:CGRectMake(0, 0, uiimage.size.width, uiimage.size.height)];
    // 7.图片
    UIImage *meImage = headView.image;
    CGFloat meImageW = 40;
    CGFloat meImageH = 40;
    CGFloat meImageX = (uiimage.size.width - meImageW) * 0.5;
    CGFloat meImageY = (uiimage.size.height - meImageH) * 0.5;
    [meImage drawInRect:CGRectMake(meImageX, meImageY, meImageW, meImageH)];
    // 8.获取图片
    UIImage *finalImage = UIGraphicsGetImageFromCurrentImageContext();
    // 9.关闭图形上下文
    UIGraphicsEndImageContext();
    // 10.给imageView赋值
    _QRCodeView.image = finalImage;
    
    UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(_QRCodeView.frame)+10, SCREEN_WIDTH-30, 20)];
    label.text=@"扫一扫上面的二维码，加我爱信";
    label.textColor=[UIColor grayColor];
    label.textAlignment=NSTextAlignmentCenter;
    label.font=[UIFont systemFontOfSize:12.0f];
    [bgView addSubview:label];
}

- (UIImage *)createNonInterpolatedUIImageFormCIImage:(CIImage *)image withSize:(CGFloat) size
{
    CGRect extent = CGRectIntegral(image.extent);
    CGFloat scale = MIN(size/CGRectGetWidth(extent), size/CGRectGetHeight(extent));
    // 1.创建bitmap;
    size_t width = CGRectGetWidth(extent) * scale;
    size_t height = CGRectGetHeight(extent) * scale;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(nil, width, height, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:image fromRect:extent];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, extent, bitmapImage);
    // 2.保存bitmap到图片
    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    CGContextRelease(bitmapRef);
    CGImageRelease(bitmapImage);
    return [UIImage imageWithCGImage:scaledImage];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
