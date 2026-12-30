//
//  InfoSetViewController.m
//  RedPackage
//
//  Created by luoping on 2017/1/20.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "InfoSetViewController.h"
#import "NavView.h"
#import "ZCZFirDerailMRModel.h"
#import "UIView+Util.h"
#import "InfoSetCell.h"
#import "InfoSet2Cell.h"
#import "HeadPortrait.h"
#import <MobileCoreServices/MobileCoreServices.h>
#import "MBProgressHUD+Add.h"
#import "NcknameViewController.h"
#import "PhoneNumController.h"
#import "ZCZSettingPayPsdController.h"
#import "ZCZChangePayPSDController.h"
#import "CWEWMViewController.h"
#import "MyAPI.h"
#import "InfoSet3Cell.h"
#import "PeoPleInfo.h"
#import <SDWebImage/SDImageCache.h>
#import <SDWebImage/SDWebImageManager.h>
#import "BackCell.h"
#import "PushNotificationViewController.h"
#import "InfoSet5Cell.h"
#import "ZCZAlipayCertificationController.h"
#import "AppDelegate.h"
#import "ZCZLoginViewController.h"
#import "DHRealNameVC.h"


@interface InfoSetViewController ()<UITableViewDelegate,UITableViewDataSource,UIImagePickerControllerDelegate,UINavigationControllerDelegate>
@property(nonatomic,strong)UITableView *tableView;
@property(nonatomic,strong)UIView *bgView;
@property(nonatomic,strong)UIView *bgView1;
@property (nonatomic,strong)HeadPortrait *hdView;
@property(nonatomic,strong)NSString *iconUrl;
@property(nonatomic,strong)UIImagePickerController* imagePicker;

@property (nonatomic,strong) NSArray *arr1;
@end

@implementation InfoSetViewController
-(UITableView *)tableView{
    if (nil == _tableView){
         _arr1 = @[@"头像",@"昵称",@"手机号"];
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT) style:UITableViewStylePlain];
        _tableView.backgroundColor = DH_UIColorFromRGB(0xF7F7F7);
        _tableView.tableHeaderView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, CGFLOAT_MIN)];
        _tableView.tableFooterView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, CGFLOAT_MIN)];
        _tableView.separatorColor = DH_UIColorFromRGB(0xEDEDED);
        _tableView.separatorInset = UIEdgeInsetsMake(0, 20, 0, 20);
    }
    return _tableView;
}
-(HeadPortrait *)hdView{
    if (nil == _hdView){
        _hdView = [[HeadPortrait alloc]initWithFrame:CGRectMake(0, self.view.height, self.view.width, self.view.height*0.33)];
        _hdView.backgroundColor = [UIColor whiteColor];
        [_hdView createHeadPortraitWithfirstSEL:@selector(phoneChaneg:) WithVC:self];
        [self.view addSubview:_hdView];
    }
    return _hdView;
}

-   (void)phoneChaneg:(UIButton*)sender
{
    NSLog(@"%ld",sender.tag);
    if (sender.tag==100) {
        //相册
        _imagePicker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        [self presentViewController:_imagePicker animated:YES completion:nil];
        
        [self cancelView];
    }
    else if (sender.tag==101)
    {
        //照相机(判断是否有摄像头)
        if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
            _imagePicker.sourceType = UIImagePickerControllerSourceTypeCamera;
            [self presentViewController:_imagePicker animated:YES completion:nil];
        }else{
            [MBProgressHUD showMessage:@"该设备没有摄像头"];
        }
        
        [self cancelView];
    }
    else
    {
        [self.bgView removeFromSuperview];
        [self.bgView1 removeFromSuperview];
        [UIView animateWithDuration:0.2 animations:^{
            self.hdView.y = self.view.height;
            
        }];
    }
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self config];
    
    _imagePicker = [[UIImagePickerController alloc] init];
    _imagePicker.editing = YES;
    _imagePicker.allowsEditing = YES;
    _imagePicker.delegate = self;
}

-(void)config{
    self.view.backgroundColor  = [UIColor whiteColor];
    self.navigationItem.title = @"个人资料";
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerNib:[UINib nibWithNibName:@"InfoSet2Cell" bundle:nil] forCellReuseIdentifier:@"InfoSet2Cell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"InfoSetCell" bundle:nil] forCellReuseIdentifier:@"InfoSetCell"];
    
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.tableView];
    
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 2;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section==0) {
        return _arr1.count;
    }
    return 1;
}

-   (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section==0) {
        if (indexPath.row == 0) {
            InfoSetCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"InfoSetCell" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[InfoSetCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"InfoSetCell"];
            }
            cell.titlelabel.text = @"头像";
            [cell.headImage sd_setImageWithURL:[NSURL URLWithString:dAppManager.currentUser.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }else{
            InfoSet2Cell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"InfoSet2Cell" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[InfoSet2Cell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"InfoSet2Cell"];
            }
            cell.titleLabel.text = _arr1[indexPath.row];
            if (indexPath.row == 1) {
                cell.detailLabel.text = [NSString stringWithFormat:@"%@",dAppManager.currentUser.nickName];
            }else if (indexPath.row == 2) {
                cell.detailLabel.text = [NSString stringWithFormat:@"%@",dAppManager.currentUser.phone];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
    }
    else
    {
        InfoSet2Cell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"InfoSet2Cell" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[InfoSet2Cell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"InfoSetCell"];
        }
        cell.titleLabel.text = @"我的二维码";
        cell.detailLabel.hidden=YES;
        
        UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-55, cell.frame.size.height/2-10, 20, 20)];
        iView.image=[UIImage imageNamed:@"erweima"];
        [cell.contentView addSubview:iView];
        
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section==0) {
        if (indexPath.row == 0) {
            [self createGraView];
            [self createBtnView];
        }else if(indexPath.row == 1){
            [self.navigationController pushViewController:[NcknameViewController new] animated:YES];
        }
    }
    else
    {
        [self.navigationController pushViewController:[CWEWMViewController new] animated:YES];
    }
}

-(void)cancelView{
    [self.bgView removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height;
        
    }];
}
-(void)createGraView{
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height*0.67)];
    bgView.backgroundColor  =[UIColor blackColor];
    bgView.alpha = 0.5;
    self.bgView = bgView;
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(fingerTapped:)];
    [bgView addGestureRecognizer:singleTap];
    [self.view addSubview:bgView];
    UIView *bgView1 = [[UIView alloc]initWithFrame:CGRectMake(0, self.view.height*0.67, self.view.width, self.view.height*0.33)];
    bgView1.backgroundColor  =[UIColor whiteColor];
    self.bgView1 = bgView1;
    [self.view addSubview:bgView1];
}

//单机取消灰色页面
-(void)fingerTapped:(UITapGestureRecognizer *)gestureRecognizer{
    [gestureRecognizer.view removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height;
        
    }];
}

-(void)createBtnView{
    [self.view bringSubviewToFront:self.hdView];
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height*0.67;
    }];
}
-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
    [self.tabBarController.tabBar setHidden:NO];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
//调用相册,相机
-(void)imagePickWithSourceType:(UIImagePickerControllerSourceType )type{
    if (![UIImagePickerController isSourceTypeAvailable:type]) {
        return;
    }
    UIImagePickerController *picker = [[UIImagePickerController alloc]init];
    picker.sourceType = type;
    picker.delegate = self;
    picker.allowsEditing = YES;
    [self presentViewController:picker animated:YES completion:nil];
}

-(void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info{
    if ([(NSString *)info[UIImagePickerControllerMediaType] isEqualToString:(NSString *)kUTTypeImage]){
        UIImage *image = (UIImage *)info[UIImagePickerControllerEditedImage];
        NSData *data = UIImageJPEGRepresentation(image, 0.5);

        __weak typeof(self) weakself = self;
        [MyBaseAPI POST_RAW_FILE:@"user/uploadAvatar" Param:nil ConstructingBodyWithBlock:^(id<AFMultipartFormData> formData) {
            if (data.length >0) {
                [formData appendPartWithFileData:data name:@"file" fileName:@"user_headimgurl.png" mimeType:@"image/png"];
            }
        } Success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
            if (retmodel.retSuccess) {
                NSLog(@"===%@",responseObject);
                NSString *headUrl = [NSString stringWithFormat:@"%@",retmodel.retData];
                dAppManager.currentUser.avatarUrl = headUrl;
                [dAppManager saveToUSERDEFAULT];
                [weakself.tableView reloadData];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } Failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"修改失败"];
        }];
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
}

@end
