//
//  QRCodeController.m
//  hongbao
//
//  Created by Apple on 2018/8/15.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "QRCodeController.h"
#import "UINavigationController+FDFullscreenPopGesture.h"
#import "DHSheetView.h"

@interface QRCodeController ()
{
    NSString* _objStr;
    
    UIScrollView* _scView;
    
    UIImageView* _QRCodeView;
    
    UIButton* _leftBtn;
}
@property (nonatomic,strong) DHSheetView * sheetView;

@end

@implementation QRCodeController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    self.title=@"推广海报";
    
    self.view.backgroundColor=[UIColor whiteColor];
    
    _objStr=mainUrl_Base;
    
    [self getMianData];
    
//    [self createView];
}

-   (void)getMianData
{
    [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/dictionary/getByParentAndItem",mainUrl_Base] params:@{@"parentCode":@"COMMON_CONFIG",@"itemCode":@"YU_MING"} success:^(NSURLSessionDataTask * _Nonnull task, id  _Nonnull responseObject) {
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess && retmodel.retData && ![retmodel.retData isKindOfClass:[NSNull class]]) {
            _objStr = [NSString stringWithFormat:@"%@", retmodel.retData];
        }
        [self createView];
    } failure:^(NSURLSessionDataTask * _Nonnull task, NSError * _Nonnull error) {
        [MBProgressHUD showError:[error description]];
    }];
}

-   (void)createView
{
    UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight)];
    iView.image=[UIImage imageNamed:@"tuhb_bg"];
    iView.userInteractionEnabled=YES;
    [self.view addSubview:iView];
    
    _QRCodeView=[[UIImageView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2-60, SCREEN_HEIGHT*0.2, 120, 120)];
    _QRCodeView.userInteractionEnabled=YES;
    [iView addSubview:_QRCodeView];
    
    UILongPressGestureRecognizer* lp=[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(lpAct:)];
    [_QRCodeView addGestureRecognizer:lp];
    
//    UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
//    btn.frame=CGRectMake(30, SCREEN_HEIGHT*0.7+135, 120, 20);
//    [btn setTitle:@"保存二维码" forState:UIControlStateNormal];
//    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
//    btn.titleLabel.font=DH_FONT(15.0f);
//    [btn addTarget:self action:@selector(keepAct:) forControlEvents:UIControlEventTouchUpInside];
//    [self.view addSubview:btn];
    
    ZCZUserModel* model=[MyTool getUserModel];
    
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    // 2. 恢复滤镜的默认属性
    [filter setDefaults];
    // 3. 将字符串转换成NSData
    NSString *urlStr = [NSString stringWithFormat:@"%@?inviteCode=%@",_objStr,model.inviteCode];
    
    NSData *data = [urlStr dataUsingEncoding:NSUTF8StringEncoding];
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
    UIImage *meImage = [UIImage imageNamed:@"AppIcon"];
    CGFloat meImageW = 30;
    CGFloat meImageH = 30;
    CGFloat meImageX = (uiimage.size.width - meImageW) * 0.5;
    CGFloat meImageY = (uiimage.size.height - meImageH) * 0.5;
    [meImage drawInRect:CGRectMake(meImageX, meImageY, meImageW, meImageH)];
    // 8.获取图片
    UIImage *finalImage = UIGraphicsGetImageFromCurrentImageContext();
    // 9.关闭图形上下文
    UIGraphicsEndImageContext();
    // 10.给imageView赋值
    _QRCodeView.image = finalImage;
    
    self.sheetView = [[DHSheetView alloc]init];
    [self.sheetView title:@"选择类型" Buttons:@[@"保存二维码"] block:^(NSInteger selectIndex) {
        if (selectIndex != DHSheetViewEnumCancelButton) {
            UIImageWriteToSavedPhotosAlbum([self convertViewToImage:iView],self, @selector(image:didFinishSavingWithError:contextInfo:),nil);
        }
    }];
}

-(UIImage *)convertViewToImage:(UIView*)v{
    _leftBtn.hidden=YES;
    CGSize s = v.bounds.size;
    // 下面方法，第一个参数表示区域大小。第二个参数表示是否是非透明的。如果需要显示半透明效果，需要传NO，否则传YES。第三个参数就是屏幕密度了，调整清晰度。
    UIGraphicsBeginImageContextWithOptions(s, NO, [UIScreen mainScreen].scale);
    [v.layer renderInContext:UIGraphicsGetCurrentContext()];
    UIImage*image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    _leftBtn.hidden=NO;
    return image;
}

- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error
  contextInfo:(void *)contextInfo
{
    // Was there an error?
    if (error != NULL)
    {
        // Show error message…
        [self showHint:@"图片保存失败"];
    }
    else  // No errors
    {
        // Show message image successfully saved
        [self showHint:@"图片保存成功"];
    }
}

-   (void)lpAct:(UILongPressGestureRecognizer*)lp
{
    [self.sheetView show];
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

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)leftAct:(UIButton*)btn {
    [self.navigationController popViewControllerAnimated:YES];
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
