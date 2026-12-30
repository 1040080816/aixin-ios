//
//  CWCardViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/19.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWCardViewController.h"

@interface CWCardViewController ()
{
    UITextField* _nameTF;
    
    UITextField* _cardTF;
    
    UITextField* _cnTF;
}
@end

@implementation CWCardViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    if (![self.userModel.alipay isEqualToString:@""]) {
        self.title=@"查看支付宝";
    }
    else
    {
        self.title=@"绑定支付宝";
    }
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    [self createView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createView
{
    UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(15, 12, SCREEN_WIDTH-30, 15)];
    label.text=@"请绑定本人支付宝账号";
    label.font=[UIFont systemFontOfSize:13.0f];
    label.textColor=DH_Color_UIColorFromRGB(0x666666);
    [self.view addSubview:label];
    
    UIView* bgView=[[UIView alloc] initWithFrame:CGRectMake(0, 45, SCREEN_WIDTH, 120)];
    bgView.backgroundColor=[UIColor whiteColor];
    [self.view addSubview:bgView];
    
    NSArray* array=[NSArray arrayWithObjects:@"支付宝账号",@"真实姓名",nil];
    for (int i=0; i<2; i++) {
        UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(15, 20+60*i, 80, 20)];
        label.text=array[i];
        label.font=[UIFont fontWithName:@"PingFangSC-Medium" size:15];
        label.textColor=DH_Color_UIColorFromRGB(0x333333);
        [bgView addSubview:label];
        
        if (i!=0) {
            UIView* line=[[UIView alloc] initWithFrame:CGRectMake(0, 60*i, SCREEN_WIDTH, 0.5)];
            line.backgroundColor=DH_Color_UIColorFromRGB(0xEDEDED);
            [bgView addSubview:line];
        }
    }
    
    _cardTF=[[UITextField alloc] initWithFrame:CGRectMake(110, 20, SCREEN_WIDTH-110-15, 20)];
    _cardTF.textColor=DH_Color_UIColorFromRGB(0x333333);
    _cardTF.font=[UIFont systemFontOfSize:15.0f];
    _cardTF.placeholder=@"请输入支付宝账号";
    _cardTF.textAlignment=NSTextAlignmentRight;
    [bgView addSubview:_cardTF];
    
    _nameTF=[[UITextField alloc] initWithFrame:CGRectMake(110, 80, SCREEN_WIDTH-110-15, 20)];
    _nameTF.textColor=DH_Color_UIColorFromRGB(0x333333);
    _nameTF.font=[UIFont systemFontOfSize:15.0f];
    _nameTF.placeholder=@"请输入真实姓名";
    _nameTF.textAlignment=NSTextAlignmentRight;
    [bgView addSubview:_nameTF];
    
    UILabel* timeLabel=[[UILabel alloc] initWithFrame:CGRectMake(30, SCREEN_HEIGHT-100-SCREEN_NavigationBarHeight, SCREEN_WIDTH-60, 40)];
    timeLabel.text=@"支付宝只可绑定一次，请确认信息无误后进行绑定。\n如绑定错误请联系客服";
    timeLabel.numberOfLines=0;
    timeLabel.textAlignment=NSTextAlignmentCenter;
    timeLabel.textColor=DH_Color_UIColorFromRGB(0x999999);
    timeLabel.font=[UIFont systemFontOfSize:13.0f];
    [self.view addSubview:timeLabel];
    
    UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame=CGRectMake(15, SCREEN_HEIGHT-60-SCREEN_NavigationBarHeight, SCREEN_WIDTH-30, 50);
    btn.backgroundColor=DH_Color_UIColorFromRGB(0xF13C27);
    [btn setTitle:@"确认绑定" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font=[UIFont systemFontOfSize:15.0f];
    [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
    
    if (![self.userModel.alipay isEqualToString:@""]) {
        _nameTF.text=self.userModel.realname;
        _nameTF.userInteractionEnabled=NO;
        
        _cardTF.text=self.userModel.alipay;
        _cardTF.userInteractionEnabled=NO;
        
        [btn setTitle:@"已绑定" forState:UIControlStateNormal];
        btn.userInteractionEnabled=NO;
    }
}

-   (void)btnAct:(UIButton*)btn
{
    if ([MyTool isNULL:_nameTF.text]) {
        [self showHint:_nameTF.placeholder];
        return;
    }
    if ([MyTool isNULL:_cardTF.text]) {
        [self showHint:_cardTF.placeholder];
        return;
    }
    WS(weakSelf)
    [self showHudInView:self.view hint:@"正在加载"];
    [MyAPI AppAlipayCreateWithNum:_cardTF.text WithName:_nameTF.text WithMoney:nil WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        [MyTool saveUserModel:weakSelf.userModel];
        if ([result isEqualToString:@"0"]){
            [weakSelf showHint:message];
            
            weakSelf.userModel.realname = _nameTF.text;
            weakSelf.userModel.alipay = _cardTF.text;
            
            [MyTool saveUserModel:weakSelf.userModel];
            
            [self.navigationController popViewControllerAnimated:YES];
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        [weakSelf hideHud];
        [MBProgressHUD showError:@"请求失败，请稍后重试"];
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
