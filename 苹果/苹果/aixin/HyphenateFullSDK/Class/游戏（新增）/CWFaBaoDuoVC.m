//
//  CWFaBaoDuoVC.m
//  hongbao
//
//  Created by Apple on 2019/1/26.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "CWFaBaoDuoVC.h"
#import "SendSingleView.h"
#import "ZCZChangePayPSDController.h"
#import "ZCZSixPsdView.h"
#import "ZCZSettingPayPsdController.h"
#import "ForgetPdViewController.h"

@interface CWFaBaoDuoVC ()<UITextFieldDelegate,ZCZChangePayPSDControllerDelegate>{
    UITextField* _moneyTF;
    
    UITextField* _numTF;
    
    UIScrollView* _scView;
    
    UIButton* _selectedBtn;
    
    UILabel* _blLabel;
    
    NSInteger _flag;
    
    NSMutableArray* _selectedArr;
    
    UIView* _leiView;
}
@property (nonatomic,strong) ZCZSixPsdView * pwdView;

/**雷点*/
@property (nonatomic,copy) NSString *inputRayPointStr;

@property (nonatomic,assign) BOOL isEnableSendRed;

@end

@implementation CWFaBaoDuoVC

-(ZCZSixPsdView *)pwdView{
    if (!_pwdView) {
        _pwdView = [[ZCZSixPsdView alloc]initCreateViewWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
        __weak typeof(self) weakSelf = self;
        _pwdView.sixPsdView_sureAction = ^(NSString *payPsdStr) {
            [weakSelf sureMethod:payPsdStr];
        };
        _pwdView.sixPsdView_forgetPwdAction = ^{
            ForgetPdViewController *vc = [[ForgetPdViewController alloc]init];
            vc.isPayPsd = YES;
            [weakSelf.navigationController pushViewController:vc animated:YES];
        };
    }
    return _pwdView;
}

-(void)sureMethod:(NSString *)paypwd{
    __weak typeof(self) weakSelf = self;
    [SVProgressHUD showWithStatus:@"正在发包..."];
    NSString* numstr=@"";
    if (_selectedArr.count==1) {
        numstr=[_selectedArr firstObject];
    }
    else
    {
        numstr = [_selectedArr componentsJoinedByString:@","];
    }
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/redPacket/createMineRedPacket",mainUrl_Base] Param:@{@"type":@"2",@"thunderPoint":numstr,@"payPassword":paypwd,@"huanXinGroupId":self.huanxinGroupId,@"money":_moneyTF.text} Result:^(id obj, id  _Nullable responseObject) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
        if (retmodel.retSuccess) {
            [SVProgressHUD dismiss];
            //[SVProgressHUD showSuccessWithStatus:@"发包成功"];
            if (weakSelf.block) {
                weakSelf.block();
            }
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        [SVProgressHUD showErrorWithStatus:@"发包失败"];
    }];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    self.title=@"发红包";
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    _selectedArr=[NSMutableArray array];
    
    _flag=0;
    
    _isEnableSendRed = YES;
    
    [self createView];
}

-(void)waitReloadEnableSendRed{
    _isEnableSendRed = YES;
}


#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        
    }];
}

-   (void)createView
{
    _scView=[[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight)];
    _scView.backgroundColor=[UIColor clearColor];
    _scView.showsVerticalScrollIndicator=NO;
    _scView.showsHorizontalScrollIndicator=NO;
    _scView.bounces=NO;
    if (@available(iOS 11.0, *)){
        _scView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_scView];
    
    UIView * view1 = [[UIView alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, 50)];
    view1.backgroundColor = [UIColor whiteColor];
    [_scView addSubview:view1];
    UILabel* label1=[[UILabel alloc] initWithFrame:CGRectMake(15, 0, SCREEN_WIDTH/2, 50)];
    label1.text=@"红包个数";
    label1.font=[UIFont systemFontOfSize:15];
    label1.textColor=DH_Color_UIColorFromRGB(0x333333);
    [view1 addSubview:label1];
    UILabel* label2=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 0, SCREEN_WIDTH/2-15, 50)];
    label2.text=[NSString stringWithFormat:@"%@个",self.dict[@"amount"]];
    label2.font=[UIFont systemFontOfSize:15];
    label2.textColor=DH_Color_UIColorFromRGB(0x333333);
    label2.textAlignment = NSTextAlignmentRight;
    [view1 addSubview:label2];
    
    UIView * view2 = [[UIView alloc]initWithFrame:CGRectMake(0, 60, kScreen_Width, 50)];
    view2.backgroundColor = [UIColor whiteColor];
    [_scView addSubview:view2];
    UILabel* label3=[[UILabel alloc] initWithFrame:CGRectMake(15, 0, 80, 50)];
    label3.text=@"金额";
    label3.font=[UIFont systemFontOfSize:15];
    label3.textColor=DH_Color_UIColorFromRGB(0x333333);
    [view2 addSubview:label3];
    
    _moneyTF=[[UITextField alloc] initWithFrame:CGRectMake(100, 0, SCREEN_WIDTH-140, 50)];
    _moneyTF.backgroundColor=[UIColor whiteColor];
    _moneyTF.layer.cornerRadius=3.0f;
    _moneyTF.layer.masksToBounds=YES;
    _moneyTF.delegate=self;
    _moneyTF.font=[UIFont systemFontOfSize:15.0f];
    _moneyTF.placeholder=[NSString stringWithFormat:@"红包范围%@-%@",self.moneyMin,self.moneyMax];
    _moneyTF.keyboardType=UIKeyboardTypeNumberPad;
    _moneyTF.textAlignment = NSTextAlignmentRight;
    [view2 addSubview:_moneyTF];
    
    UILabel* label4=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-30, 0, 30, 50)];
    label4.text=@"元";
    label4.font=[UIFont systemFontOfSize:15];
    label4.textColor=DH_Color_UIColorFromRGB(0x333333);
    [view2 addSubview:label4];
    
    UILabel* setLabel=[[UILabel alloc] initWithFrame:CGRectMake(15, 130, SCREEN_WIDTH-30, 20)];
    setLabel.text=@"雷点选择";
    setLabel.font=[UIFont systemFontOfSize:15];
    setLabel.textColor=DH_Color_UIColorFromRGB(0x333333);
    [_scView addSubview:setLabel];
    
    _leiView=[[UIView alloc] initWithFrame:CGRectMake(0, 160, SCREEN_WIDTH, 110)];
    _leiView.backgroundColor=[UIColor whiteColor];
    _leiView.layer.cornerRadius=3.0f;
    _leiView.layer.masksToBounds=YES;
    [_scView addSubview:_leiView];
    
    CGFloat btnWidth = 40;
    CGFloat btnGap = 7;
    CGFloat gridWidth = btnWidth * 5 + btnGap * 4;
    CGFloat gridStartX = (SCREEN_WIDTH - gridWidth) / 2.0f;
    for (int i=0; i<10; i++) {
        NSInteger rows = (i%10)/5;
        NSInteger lie = (i%10)%5;
        CGFloat btnHeight = 10+(40+10)*rows;
        CGFloat btnX = gridStartX + (btnGap + btnWidth) * lie;
        UIButton* btn=[UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame=CGRectMake(btnX, btnHeight, btnWidth, btnWidth);
        btn.layer.borderColor=[DH_Color_UIColorFromRGB(0xd64f47) CGColor];
        btn.backgroundColor=[UIColor whiteColor];
        btn.layer.borderWidth=1.0f;
        btn.layer.cornerRadius=3.0f;
        btn.layer.masksToBounds=YES;
        [btn setTitle:[NSString stringWithFormat:@"%d",i] forState:UIControlStateNormal];
        [btn setTitleColor:DH_Color_UIColorFromRGB(0xd64f47) forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
        btn.titleLabel.font=[UIFont systemFontOfSize:15.0f];
        btn.tag=600+i;
        [btn addTarget:self action:@selector(btnAct:) forControlEvents:UIControlEventTouchUpInside];
        [_leiView addSubview:btn];
    }
    
    _blLabel=[[UILabel alloc] initWithFrame:CGRectMake(15, CGRectGetMaxY(_leiView.frame)+15, SCREEN_WIDTH-30, 15)];
    _blLabel.text=@"多雷请选择多个数字,游戏倍数0";
    _blLabel.textColor=[UIColor grayColor];
    _blLabel.font=[UIFont systemFontOfSize:12.0f];
    [_scView addSubview:_blLabel];
    
    UIButton* fabtn=[UIButton buttonWithType:UIButtonTypeCustom];
    fabtn.frame=CGRectMake(15, CGRectGetMaxY(_blLabel.frame)+10, SCREEN_WIDTH-30, 45);
    fabtn.backgroundColor=DH_Color_UIColorFromRGB(0xd64f47);
    fabtn.layer.cornerRadius=3.0f;
    fabtn.layer.masksToBounds=YES;
    [fabtn setTitle:@"发红包" forState:UIControlStateNormal];
    [fabtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    fabtn.titleLabel.font=[UIFont systemFontOfSize:15.0f];
    [fabtn addTarget:self action:@selector(faAct:) forControlEvents:UIControlEventTouchUpInside];
    [_scView addSubview:fabtn];
    
    UILabel* tsLabel=[[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(fabtn.frame)+20, SCREEN_WIDTH, 15)];
    tsLabel.text=@"未领取的红包，将3分钟后退款";
    tsLabel.textAlignment=NSTextAlignmentCenter;
    tsLabel.font=[UIFont systemFontOfSize:15.0f];
    [_scView addSubview:tsLabel];
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string  {
    if (textField == _moneyTF) {
        NSLog(@"判断是否执行");
        if (textField.text.length > 7) {
            return range.location < 8;
        }else{
            BOOL isHaveDian = YES;
            if ([textField.text rangeOfString:@"."].location==NSNotFound) {
                isHaveDian=NO;
            }
            if ([string length]>0){
                unichar single=[string characterAtIndex:0];//当前输入的字符13
                if ((single >='0' && single<='9') || single=='.')//数据格式正确
                {
                    //首字母不能为小数点
                    if([textField.text length]==0){
                        if(single == '.'){
                            NSLog(@"手指母为点");
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            textField.text = @"0.";
                            return NO;
                            
                        }
                    }
                    if([textField.text length]==1 && [textField.text isEqualToString:@"0"]){
                        if(single != '.'){
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            return NO;
                            
                        }
                    }
                    if (single=='.')
                    {
                        if(!isHaveDian)//text中还没有小数点
                        {
                            isHaveDian=YES;
                            return YES;
                        }else
                        {
                            [textField.text stringByReplacingCharactersInRange:range withString:@""];
                            return NO;
                        }
                    }
                    else
                    {
                        if (isHaveDian)//存在小数点
                        {
                            //判断小数点的位数
                            NSRange ran=[textField.text rangeOfString:@"."];
                            NSInteger tt=range.location-ran.location;
                            if (tt <= 2){
                                return YES;
                            }else{
                                return NO;
                            }
                        }
                        else
                        {
                            return YES;
                        }
                    }
                }else{//输入的数据格式不正确
                    [textField.text stringByReplacingCharactersInRange:range withString:@""];
                    return NO;
                }
            }
            else
            {
                return YES;
            }
        }
        
    }else{
        return YES;
    }
}

-   (void)faAct:(UIButton*)btn
{
    if ([_moneyTF.text isEqualToString:@""]) {
        [MBProgressHUD showError:@"请先输入红包金额"];
        return;
    }
    if (_selectedArr.count==0) {
        [MBProgressHUD showError:@"请先选择雷点"];
        return;
    }
    if ([_moneyTF.text rangeOfString:@"."].length>0) {
        [MBProgressHUD showError:@"红包金额不能为小数"];
        return;
    }
    [self.view endEditing:YES];
    if (dAppManager.currentUser.isPayPwd != 1) {
        ZCZChangePayPSDController *vc = [[ZCZChangePayPSDController alloc]init];
        vc.isAddPsd = 0;
        [self.navigationController pushViewController:vc animated:YES];
    }
    else
    {
        //需要支付密码
        [self.pwdView show];
    }
}


-(void)gotoSetPsd{
    ZCZSettingPayPsdController *vc = [[ZCZSettingPayPsdController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];
}

-   (void)btnAct:(UIButton*)btn
{
    [_moneyTF resignFirstResponder];
    [_numTF resignFirstResponder];
    if (btn.selected) {
        btn.backgroundColor=[UIColor whiteColor];
        [_selectedArr removeObject:[NSString stringWithFormat:@"%ld",btn.tag-600]];
    }else{
        if (_selectedArr.count >= 9) {
            [SVProgressHUD showInfoWithStatus:@"多雷已达最大值"];
            return;
        }
        btn.backgroundColor=DH_Color_UIColorFromRGB(0xd64f47);
        [_selectedArr addObject:[NSString stringWithFormat:@"%ld",btn.tag-600]];
    }
    btn.selected=!btn.selected;
    NSString* blStr=@"";
    if (_selectedArr.count==1) {
        blStr=self.dict[@"oneLei"];
    }
    else if (_selectedArr.count==2)
    {
        blStr=self.dict[@"twoLei"];
    }
    else if (_selectedArr.count==3)
    {
        blStr=self.dict[@"threeLei"];
    }
    else if (_selectedArr.count==4)
    {
        blStr=self.dict[@"fourLei"];
    }
    else if (_selectedArr.count==5)
    {
        blStr=self.dict[@"fiveLei"];
    }
    else if (_selectedArr.count==6)
    {
        blStr=self.dict[@"sixLei"];
    }
    else if (_selectedArr.count==7)
    {
        blStr=self.dict[@"sevenLei"];
    }
    else if (_selectedArr.count==8)
    {
        blStr=self.dict[@"eightLei"];
    }
    else if (_selectedArr.count==9)
    {
        blStr=self.dict[@"nineLei"];
    }
    else
    {
        blStr=@"0";
    }
    _blLabel.text = [NSString stringWithFormat:@"多雷请选择多个数字,游戏倍数,%0.2f",[blStr floatValue]];
    NSLog(@"arr=%@",_selectedArr);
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
