//
//  CWHomeViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/18.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWHomeViewController.h"

@interface CWHomeViewController ()
{
    UIScrollView* _scView;
    
    UIImageView* _iView;
}
@end

@implementation CWHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
        
    self.view.backgroundColor=[UIColor whiteColor];
    
    [self createView];
    
    [self getmoney];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)getmoney
{
    [MyBaseAPI post:[NSString stringWithFormat:@"%@/api/dictionary/getByParentAndItem",mainUrl_Base] params:@{@"parentCode":@"COMMON_CONFIG",@"itemCode":@"HEAD_PICTURE"} success:^(NSURLSessionDataTask * _Nonnull task, id  _Nonnull responseObject) {
        NSDictionary *dic = (NSDictionary *)responseObject;
        
        if ([dic[@"result"] integerValue]==0&&![dic[@"obj"] isEqualToString:@""]){
            
            [_iView sd_setImageWithURL:[NSURL URLWithString:dic[@"obj"]] placeholderImage:[UIImage imageNamed:@"shouyebg"]];
            
            NSData *data = [NSData dataWithContentsOfURL:[NSURL URLWithString:dic[@"obj"]]];
            UIImage *image = [UIImage imageWithData:data];
            CGSize size = image.size;
            CGFloat w = size.width;
            CGFloat H = size.height;
            
            if (w!=0) {
                _iView.frame=CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH/w*H);
                
                _scView.contentSize=CGSizeMake(SCREEN_WIDTH, SCREEN_WIDTH/w*H);
            }
            else
            {
                _iView.image=[UIImage imageNamed:@"shouyebg"];
                
                _iView.frame=CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH/375*630);
                
                _scView.contentSize=CGSizeMake(SCREEN_WIDTH, SCREEN_WIDTH/375*630);
            }
        }
    } failure:^(NSURLSessionDataTask * _Nonnull task, NSError * _Nonnull error) {
        [MBProgressHUD showError:[error description]];
    }];
}

-   (void)createView
{
    _scView=[[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight-SCREEN_TabBarHeight)];
    _scView.backgroundColor=[UIColor whiteColor];
    _scView.showsVerticalScrollIndicator=NO;
    _scView.showsHorizontalScrollIndicator=NO;
    _scView.bounces=NO;
    if (@available(iOS 11.0, *)){
        _scView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_scView];
    
    _iView=[[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 0)];
    [_scView addSubview:_iView];
    
    _scView.contentSize=CGSizeMake(SCREEN_WIDTH, 0);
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
