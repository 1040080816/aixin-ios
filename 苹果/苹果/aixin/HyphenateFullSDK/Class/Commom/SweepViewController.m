//
//  SweepViewController.m
//  hongbao
//
//  Created by admin on 2019/3/22.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "SweepViewController.h"
#import "PersonalDetailsViewController.h"
#import "MyAPI.h"
#import "ChatViewController2.h"
#import "SGQRCodeAlbumManager.h"

@interface SweepViewController () <SGQRCodeAlbumManagerDelegate>
@property (nonatomic, strong) UIButton *cwAlbumButton;
@property (nonatomic, assign) BOOL cwQRHandled;
@end

@implementation SweepViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"扫一扫";
    
    self.view.backgroundColor = [UIColor grayColor];
    
    UIImageView * imageView = [[UIImageView alloc]initWithFrame:CGRectMake(30, 100, SCREEN_WIDTH-60, SCREEN_WIDTH-10)];
    imageView.image = [UIImage imageNamed:@"方框1"];
    [self.view addSubview:imageView];
    
    UILabel * labIntroudction= [[UILabel alloc] initWithFrame:CGRectMake((SCREEN_WIDTH-300)/2, CGRectGetMaxY(imageView.frame)+10, 300, 40)];
    labIntroudction.backgroundColor = [UIColor clearColor];
    labIntroudction.numberOfLines=0;
    labIntroudction.font=[UIFont systemFontOfSize:13.0f];
    labIntroudction.textAlignment=NSTextAlignmentCenter;
    labIntroudction.textColor=[UIColor whiteColor];
    labIntroudction.text=@"将二维码图像置于矩形方框内,即可自动扫描";
    [self.view addSubview:labIntroudction];
    
    upOrdown = NO;
    num =0;
    _line = [[UIImageView alloc] initWithFrame:CGRectMake((SCREEN_WIDTH-220)/2, 110, 220, 2)];
    _line.backgroundColor=RGB(242, 242, 242);
    [self.view addSubview:_line];
    
    timer = [NSTimer scheduledTimerWithTimeInterval:.02 target:self selector:@selector(animation1) userInfo:nil repeats:YES];
    
    // 相册选择二维码
    UIButton *albumButton = [UIButton buttonWithType:UIButtonTypeCustom];
    albumButton.backgroundColor = [UIColor colorWithWhite:0.0f alpha:0.45f];
    albumButton.layer.cornerRadius = 22.0f;
    albumButton.layer.masksToBounds = YES;
    albumButton.titleLabel.font = [UIFont systemFontOfSize:16.0f];
    [albumButton setTitle:@"从相册选择" forState:UIControlStateNormal];
    [albumButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [albumButton addTarget:self action:@selector(cw_chooseFromAlbum) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:albumButton];
    self.cwAlbumButton = albumButton;
    
    // Do any additional setup after loading the view.
}

- (void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    CGFloat safeBottom = self.view.safeAreaInsets.bottom;
    CGFloat btnW = 160.0f;
    CGFloat btnH = 44.0f;
    CGFloat btnY = self.view.bounds.size.height - safeBottom - btnH - 30.0f;
    self.cwAlbumButton.frame = CGRectMake((self.view.bounds.size.width - btnW) / 2.0f, btnY, btnW, btnH);
}

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    self.cwQRHandled = NO;
    [self cw_resumeScanning];
    [self setupCamera];
}

-(void)animation1
{
    if (upOrdown == NO) {
        num ++;
        _line.frame = CGRectMake((SCREEN_WIDTH-220)/2, 110+2*num, 220, 2);
        if (2*num == 280) {
            upOrdown = YES;
        }
    }
    else {
        num --;
        _line.frame = CGRectMake((SCREEN_WIDTH-220)/2, 110+2*num, 220, 2);
        if (num == 0) {
            upOrdown = NO;
        }
    }
}

-   (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    
    [timer invalidate];
    timer = nil;
}

- (void)setupCamera
{
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (status == AVAuthorizationStatusDenied || status == AVAuthorizationStatusRestricted) { [SVProgressHUD showInfoWithStatus:@"请在系统设置中允许相机权限"]; return; }
    if (status == AVAuthorizationStatusNotDetermined) {
        __weak typeof(self) weakSelf = self;
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) { dispatch_async(dispatch_get_main_queue(), ^{ if (granted) [weakSelf setupCamera]; else [SVProgressHUD showInfoWithStatus:@"请允许相机权限后扫码"]; }); }];
        return;
    }
    _device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    if (!_device) { [SVProgressHUD showErrorWithStatus:@"当前设备无法使用相机"]; return; }
    NSError *cameraError = nil;
    _input = [AVCaptureDeviceInput deviceInputWithDevice:self.device error:&cameraError];
    if (!_input || cameraError) { [SVProgressHUD showErrorWithStatus:@"相机启动失败"]; return; }
    
    // Output
    _output = [[AVCaptureMetadataOutput alloc]init];
    [_output setMetadataObjectsDelegate:self queue:dispatch_get_main_queue()];
    
    // Session
    _session = [[AVCaptureSession alloc]init];
    [_session setSessionPreset:AVCaptureSessionPresetHigh];
    if ([_session canAddInput:self.input])
    {
        [_session addInput:self.input];
    }
    
    if ([_session canAddOutput:self.output])
    {
        [_session addOutput:self.output];
    }
    
    // 条码类型 AVMetadataObjectTypeQRCode
    
    NSString*code = AVMetadataObjectTypeQRCode;
    _output.metadataObjectTypes =@[AVMetadataObjectTypeQRCode];
    
    // Preview
    _preview =[AVCaptureVideoPreviewLayer layerWithSession:self.session];
    _preview.videoGravity = AVLayerVideoGravityResizeAspectFill;
    _preview.frame =CGRectMake(0,0,self.view.frame.size.width,self.view.frame.size.height);
    [self.view.layer insertSublayer:self.preview atIndex:0];
    
    
    
    // Start
    [_session startRunning];
}
#pragma mark AVCaptureMetadataOutputObjectsDelegate
- (void)captureOutput:(AVCaptureOutput *)captureOutput didOutputMetadataObjects:(NSArray *)metadataObjects fromConnection:(AVCaptureConnection *)connection
{
    if (self.cwQRHandled) {
        return;
    }
    NSString *stringValue = nil;
    if ([metadataObjects count] > 0) {
        AVMetadataMachineReadableCodeObject * metadataObject = [metadataObjects objectAtIndex:0];
        stringValue = metadataObject.stringValue;
    }
    if ([MyTool JudgeIsEmpty:stringValue]) {
        return;
    }
    [self cw_handleQRString:stringValue];
}

- (void)cw_chooseFromAlbum
{
    [SGQRCodeAlbumManager sharedManager].delegate = self;
    [[SGQRCodeAlbumManager sharedManager] SG_readQRCodeFromAlbumWithCurrentController:self];
}

#pragma mark - SGQRCodeAlbumManagerDelegate

- (void)QRCodeAlbumManagerDidCancelWithImagePickerController:(SGQRCodeAlbumManager *)albumManager
{
    [self cw_resumeScanning];
}

- (void)QRCodeAlbumManager:(SGQRCodeAlbumManager *)albumManager didFinishPickingMediaWithResult:(NSString *)result
{
    [self cw_handleQRString:result];
}

- (void)cw_resumeScanning
{
    if (timer == nil || !timer.isValid) {
        timer = nil;
        upOrdown = NO;
        num = 0;
        timer = [NSTimer scheduledTimerWithTimeInterval:.02 target:self selector:@selector(animation1) userInfo:nil repeats:YES];
    }
    if (self.session && !self.session.isRunning) {
        [self.session startRunning];
    }
}

- (void)cw_handleQRString:(NSString *)stringValue
{
    if (self.cwQRHandled || [MyTool JudgeIsEmpty:stringValue]) {
        return;
    }
    self.cwQRHandled = YES;
    [self.session stopRunning];
    [timer invalidate];
    timer = nil;

    NSDictionary *dict = [MyTool dictionaryWithJsonString:[DH_EncryptAndDecrypt decryptWithContent:stringValue key:AppAesKey]];
    if (![dict isKindOfClass:[NSDictionary class]] || dict.count == 0) {
        self.cwQRHandled = NO;
        [self cw_resumeScanning];
        [SVProgressHUD showInfoWithStatus:@"无法识别该二维码"];
        return;
    }
    if ([dict[@"type"] isEqualToString:@"room"]) {
        [self cw_joinRoomWithDict:dict];
        return;
    }
    PersonalDetailsViewController* pd=[[PersonalDetailsViewController alloc] init];
    pd.dic=dict;
    [self.navigationController pushViewController:pd animated:YES];

    NSLog(@"dic=%@",dict);
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/


#pragma mark - 扫码加入房间

- (void)cw_joinRoomWithDict:(NSDictionary *)dict
{
    NSString *chatId = dict[@"chatId"];
    if ([MyTool JudgeIsEmpty:chatId]) {
        [SVProgressHUD showInfoWithStatus:@"房间信息异常"];
        return;
    }
    [SVProgressHUD showWithStatus:@"正在加入房间"];
    __weak typeof(self) weakSelf = self;
    [MyAPI AppJoinRoomWithGroupId:chatId withPassword:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [SVProgressHUD dismiss];
        DHResultModel *retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            ChatViewController2 *chatVC = [[ChatViewController2 alloc] initWithConversationChatter:chatId conversationType:EMConversationTypeChatRoom roomType:[dict[@"roomType"] integerValue]];
            [weakSelf.navigationController pushViewController:chatVC animated:YES];
        } else {
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            weakSelf.cwQRHandled = NO;
            [weakSelf cw_resumeScanning];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [SVProgressHUD dismiss];
        [SVProgressHUD showErrorWithStatus:@"连接超时"];
        weakSelf.cwQRHandled = NO;
        [weakSelf cw_resumeScanning];
    }];
}

@end
