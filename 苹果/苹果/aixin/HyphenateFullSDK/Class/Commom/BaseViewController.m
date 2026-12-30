//
//  BaseViewController.m
//  danche
//
//  Created by luoping on 2017/1/16.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "BaseViewController.h"
#import <AFNetworking/AFNetworking.h>

@interface BaseViewController ()

@end

@implementation BaseViewController

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    return self;
}

-(ZCZUserModel *)userModel{
    if (!_userModel) {
        if ([MyTool isObjectNULL:[MyTool getUserModel] ]) {
            _userModel = [ZCZUserModel new];
        }else{
              _userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
        }
        
    }
    return _userModel;
}

-(UIView *)tableHeadView{
    if (!_tableHeadView) {
        _tableHeadView = ({
            UIView *view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, kScreen_Height-64)];
            UIImageView *indexIV = ({
                UIImageView *imageView = [[UIImageView alloc]init];
                float index_width = 160;
                imageView.frame = CGRectMake(view.frame.size.width/2.0-index_width/2, view.frame.size.height/2.0-index_width/2-20, index_width, index_width);
                [imageView setImage:[UIImage imageNamed:@"img_no_data"]];
                [imageView setContentMode:UIViewContentModeScaleAspectFit];
                imageView;
            });
            [view addSubview:indexIV];
            view;
        });
    }
    return _tableHeadView;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    UIBarButtonItem *barButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"" style:UIBarButtonItemStyleDone target:nil action:nil];
    self.navigationItem.backBarButtonItem = barButtonItem;
    
}
-(void)textNetWorking{
    AFNetworkReachabilityManager *manager = [AFNetworkReachabilityManager sharedManager];
    [manager setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status) {
        switch (status) {
            case -1:
                NSLog(@"未识别的网络");
                break;
                
            case 0:
                [self configAlert];
                break;
                
            case 1:
                NSLog(@"2G,3G,4G...的网络");
                break;
                
            case 2:
                NSLog(@"wifi的网络");
                break;
            default:
                break;
        }
    }];
    [manager startMonitoring];
}
-(void)configAlert{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"网络错误" message:@"当前网络不可用，请检测你的网络设置" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }]];
    
    [self presentViewController:alert animated:YES completion:nil];
    
}


#pragma mark 初始化数据
-(void)initData{
    
}

#pragma mark 绘制页面
//绘制view
-(void)drawView{
    
}



//页面是否处于显示状态
-(BOOL)isVisable{
    return (self.isViewLoaded && self.view.window);
}

//取消键盘
-(void)cancelKeyboard{
    [self.view endEditing:YES];
}

//取消键盘
-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

@end
