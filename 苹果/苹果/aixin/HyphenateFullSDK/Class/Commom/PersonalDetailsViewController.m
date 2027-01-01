//
//  PersonalDetailsViewController.m
//  hongbao
//
//  Created by admin on 2019/3/22.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "PersonalDetailsViewController.h"
#import "MyAPI.h"

@interface PersonalDetailsViewController ()

@property (nonatomic,strong) UIButton *addFriendButton;

@end

@implementation PersonalDetailsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=@"个人资料";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    [self createView];
    [self checkFriendStatus];
    
    // Do any additional setup after loading the view.
}

- (void)checkFriendStatus {
    NSString *targetId = [NSString stringWithFormat:@"%@", self.dic[@"id"] ?: @""];
    NSString *targetPhone = [NSString stringWithFormat:@"%@", self.dic[@"phone"] ?: @""];
    WS(weakSelf)
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/userfriendship/list",mainUrl_Base] Param:nil Result:^(id _Nullable responseObject, NSError * _Nonnull error) {
        NSDictionary *dict = error;
        if ([dict[@"code"] integerValue] == 200) {
            NSArray *array = dict[@"data"];
            if ([array isKindOfClass:[NSArray class]]) {
                for (NSDictionary *item in array) {
                    NSString *uid = [NSString stringWithFormat:@"%@", item[@"id"] ?: @""];
                    NSString *phone = [NSString stringWithFormat:@"%@", item[@"phone"] ?: @""];
                    if ((targetId.length > 0 && [uid isEqualToString:targetId]) || (targetPhone.length > 0 && [phone isEqualToString:targetPhone])) {
                        weakSelf.addFriendButton.hidden = YES;
                        break;
                    }
                }
            }
        }
    }];
}

- (void)viewWillDisappear:(BOOL)animated
{
    if ([self.navigationController.viewControllers indexOfObject:self]==NSNotFound)
    {
        [self.navigationController popToRootViewControllerAnimated:YES];
    }
}

-   (void)createView
{
    UIView* bgView=[[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 100)];
    bgView.backgroundColor=[UIColor whiteColor];
    bgView.layer.cornerRadius=5.0f;
    bgView.layer.masksToBounds=YES;
    [self.view addSubview:bgView];
    
    UIImageView* headView=[[UIImageView alloc] initWithFrame:CGRectMake(15, 20, 60, 60)];
    [headView sd_setImageWithURL:[NSURL URLWithString:_dic[@"headImg"]] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    [bgView addSubview:headView];
    
    UILabel* nameLabel=[[UILabel alloc] initWithFrame:CGRectMake(85, 25, SCREEN_WIDTH/2, 20)];
    nameLabel.text=_dic[@"name"];
    nameLabel.textColor=RGBA(70, 70, 70, 1);
    [bgView addSubview:nameLabel];
    
    UILabel* phoneLabel=[[UILabel alloc] initWithFrame:CGRectMake(85, 55, SCREEN_WIDTH/2, 20)];
    phoneLabel.text=[NSString stringWithFormat:@"爱信号：%@",_dic[@"phone"]];
    phoneLabel.textColor=[UIColor grayColor];
    [bgView addSubview:phoneLabel];
    
    UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame=CGRectMake(0, CGRectGetMaxY(bgView.frame)+30, SCREEN_WIDTH, 50);
    btn.backgroundColor=[UIColor whiteColor];
    [btn setTitle:@"加好友" forState:UIControlStateNormal];
    [btn setTitleColor:RGBA(70, 70, 70, 1) forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
    self.addFriendButton = btn;
}

-   (void)btnAct:(UIButton*)btn
{
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/userfriendship/add",mainUrl_Base] Param:@{@"phone":_dic[@"phone"]} Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
        NSDictionary* dict=error;
        
        if ([dict[@"code"] integerValue]==200) {
            self.addFriendButton.hidden = YES;
            [SVProgressHUD showSuccessWithStatus:dict[@"message"]];
        }
        else
        {
            [SVProgressHUD showErrorWithStatus:dict[@"message"]];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"请求失败"];
    }];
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
