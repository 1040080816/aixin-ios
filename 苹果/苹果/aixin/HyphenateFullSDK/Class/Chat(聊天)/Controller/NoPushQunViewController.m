//
//  NoPushQunViewController.m
//  hongbao
//
//  Created by luoping on 2017/3/18.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "NoPushQunViewController.h"
#import "MyAPI.h"

@interface NoPushQunViewController ()<UITextFieldDelegate>

@property (nonatomic,strong)UITextField *tf1;
@property (nonatomic,strong)UITextField *tf2;
@property (nonatomic,strong)UITextField *tf3;
@property (nonatomic,strong)UILabel *label1;

@end

@implementation NoPushQunViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"发红包";
    [self configUI];
}
-(void)endEditing1{
    [self.view endEditing:YES];
}
-(void)configUI{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(endEditing1)];
    [self.view addGestureRecognizer:tap];
    self.view.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];
    UIImageView *view1 = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, 0)];
    [self.view addSubview:view1];
//    view1.image = [UIImage imageNamed:@"矩形-lp"];
//    UIButton *btn1 = [[UIButton alloc]init];
//    [btn1 setImage:[UIImage imageNamed:@"back"] forState:UIControlStateNormal];
//    [btn1 addTarget:self action:@selector(back1) forControlEvents:UIControlEventTouchUpInside];
//
//    [view1 addSubview:btn1];
//    btn1.userInteractionEnabled = YES;
//    [btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(view1).offset(5);
//        make.top.equalTo(view1).offset(24);
//        make.height.mas_equalTo(30);
//        make.width.mas_equalTo(20);
//
//    }];
//    UILabel *label1 = [[UILabel alloc]init];
//    label1.text = @"返回";
//    label1.textColor = [UIColor whiteColor];
//    [view1 addSubview:label1];
//    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(btn1.mas_right).offset(5);
//        make.height.mas_equalTo(30);
//        make.width.mas_equalTo(40);
//        make.centerY.equalTo(btn1.mas_centerY);
//    }];
//    UILabel *label21 = [[UILabel alloc]init];
//    label21.text = @"发红包";
//    label21.textColor = [UIColor whiteColor];
//    [view1 addSubview:label21];
//    [label21 mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerY.equalTo(btn1.mas_centerY);
//        make.centerX.equalTo(view1.mas_centerX);
//    }];
//
//    UIButton *btn2 = [[UIButton alloc]init];
//
//    [btn2 addTarget:self action:@selector(back1) forControlEvents:UIControlEventTouchUpInside];
//    view1.userInteractionEnabled = YES;
//    [view1 addSubview:btn2];
//    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.left.equalTo(view1);
//        make.height.mas_equalTo(64);
//        make.width.mas_equalTo(100);
//    }];
    //金额视图
    UIView *view2 = [[UIView alloc]init];
    view2.backgroundColor = [UIColor whiteColor];
    [view2 setRadio];
    [self.view addSubview:view2];
    [view2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view1.mas_bottom).offset(20);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(50);
    }];
    UILabel *label2 = [[UILabel alloc]init];
    label2.text = @"单个金额";
    label2.font = [MyTool FONT:15];
    [view2 addSubview:label2];
    [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(view2);
        make.left.equalTo(view2).offset(10);
    }];
    UILabel *label4 = [[UILabel alloc]init];
    label4.text = moneyStr_normal;
    label4.font = [MyTool FONT:12];
    [view2 addSubview:label4];
    [label4 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(view2.mas_right).offset(-10);
        make.top.bottom.equalTo(view2);
    }];
    UITextField *tf1 = [[UITextField alloc]init];
    tf1.placeholder = @"0.00";
    tf1.textAlignment = NSTextAlignmentRight;
    tf1.delegate = self;
    tf1.keyboardType = UIKeyboardTypeDecimalPad;
    tf1.font = [MyTool FONT:20];
    [tf1 addTarget:self action:@selector(change) forControlEvents:UIControlEventEditingChanged];
    self.tf1 = tf1;
    [view2 addSubview:tf1];
    [tf1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(label4.mas_left).offset(-5);
        make.top.bottom.equalTo(view2);
        make.width.mas_equalTo(120);
        
    }];
    //红包个数
    UIView *view4 = [[UIView alloc]init];
    view4.backgroundColor = [UIColor whiteColor];
    [view4 setRadio];
    [self.view addSubview:view4];
    [view4 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view2.mas_bottom).offset(20);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(50);
    }];
    UILabel *label41 = [[UILabel alloc]init];
    label41.text = @"红包个数";
    label41.font = [MyTool FONT:15];
    [view4 addSubview:label41];
    [label41 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(view4);
        make.left.equalTo(view4).offset(10);
    }];
    UILabel *label42 = [[UILabel alloc]init];
    label42.text = @"个";
    label42.font = [MyTool FONT:12];
    [view4 addSubview:label42];
    [label42 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(view4.mas_right).offset(-10);
        make.top.bottom.equalTo(view4);
    }];
    UITextField *tf3 = [[UITextField alloc]init];
    tf3.placeholder = @"填写个数";
    tf3.textAlignment = NSTextAlignmentRight;
    tf3.delegate = self;
    tf3.keyboardType = UIKeyboardTypeNumberPad;
    self.tf3 = tf3;
    [view4 addSubview:tf3];
    [tf3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(label42.mas_left).offset(-5);
        make.top.bottom.equalTo(view4);
        make.width.mas_equalTo(120);
        
    }];

    //留言视图
    UIView *view3 = [[UIView alloc]init];
    view3.backgroundColor = [UIColor whiteColor];
    [view3 setRadio];
    [self.view addSubview:view3];
    [view3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view4.mas_bottom).offset(20);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(50);
    }];
    UILabel *label3 = [[UILabel alloc]init];
    label3.text = @"留言";
    label3.font = [MyTool FONT:15];
    [view3 addSubview:label3];
    [label3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(view3);
        make.left.equalTo(view3).offset(10);
    }];
    UITextField *tf2 = [[UITextField alloc]init];
    tf2.placeholder = @"恭喜发财，大吉大利";
    self.tf2 = tf2;
    tf2.textAlignment = NSTextAlignmentRight;
    tf2.font = [MyTool FONT:17];
    [view3 addSubview:tf2];
    [tf2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(view3).offset(-10);
        make.top.bottom.equalTo(view3);
        make.left.equalTo(label3.mas_right).offset(10);
    }];
    //    //底下视图
    UILabel *money = [[UILabel alloc]init];
    money.text = @"￥0.00";
    self.label1 = money;
    money.font = [MyTool FONT:25];
    money.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:money];
    [money mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.top.equalTo(view3.mas_bottom).offset(40);
        
    }];
    UIButton *btn = [[UIButton alloc]init];
    [btn setRadio];
    btn.titleLabel.font = [MyTool FONT:15];
    [btn addTarget:self action:@selector(inputPsdAction) forControlEvents:UIControlEventTouchUpInside];
    [btn setTitle:@"塞钱进红包" forState:UIControlStateNormal];
    [btn setBackgroundImage:[UIImage imageNamed:@"矩形-lp"] forState:UIControlStateNormal];
    [self.view addSubview:btn];
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(money.mas_bottom).offset(40);
        make.left.equalTo(self.view).offset(10);
        make.right.equalTo(self.view).offset(-10);
        make.height.mas_equalTo(40);
    }];
    UILabel *label5 = [[UILabel alloc]init];
    label5.text = @"未领取的红包，将于24小时后发起退款";
    label5.textAlignment = NSTextAlignmentCenter;
    
    label5.textColor = [UIColor colorWithRed:111/255.0 green:111/255.0 blue:111/255.0 alpha:1.0];
    label5.font = [MyTool FONT:15];
    [self.view addSubview:label5];
    [label5 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-20);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
    }];
}
-(void)back1{
    
    [self dismissViewControllerAnimated:YES completion:nil];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string  {
    
    if (textField == self.tf1) {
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

-(void)change{
    float f1 =  self.tf1.text.floatValue;
    self.label1.text = [NSString stringWithFormat:@"￥%.2f",f1];
}

#pragma mark - 输入密码
-(void)inputPsdAction{
    float f1 = self.tf1.text.floatValue;
    float f2 = self.tf3.text.floatValue;
    if ([MyTool JudgeIsEmpty:self.tf1.text]) {
        [MBProgressHUD showError:@"请输入红包金额"];
        return;
    }
    if ([MyTool JudgeIsEmpty:self.tf3.text]) {
        [MBProgressHUD showError:@"请输入红包红包个数"];
        return;
    }
    if (f1/f2<0.00999999977) {
        [MBProgressHUD showError:@"单个红包金额不可低于0.01"];
        return;
    }
    NSString *tf2String = [MyTool JudgeIsEmpty:self.tf2.text] ? @"恭喜发财，大吉大利":self.tf2.text;
    if ([MyTool isContainsTwoEmoji:tf2String]) {
        [MBProgressHUD showError:@"留言含有非法字符"];
        return;
    }
    
    [self redPackAge:@""];
}

#pragma mark - 保存用户数据
-(void)raloadUserModel{
    WS(weakSelf)
    [MyAPI AppGetUserModelDataWithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
        if (retmodel.retSuccess) {
            [dAppManager.currentUser mj_setKeyValues:retmodel.retData];
            [dAppManager saveToUSERDEFAULT];
            weakSelf.userModel = dAppManager.currentUser;
        }else{
            [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
        }
    } WithFailure:^(NSError * _Nonnull error) {
        NSLog(@"%@",[error description]);
    }];
}

-(void)redPackAge{
    [self redPackAge:nil];
}

#pragma mark - 点击发红包
-(void)redPackAge:(NSString *)payStr{
    float f1 = self.tf1.text.floatValue;
    float f2 = self.tf3.text.floatValue;
    if ([MyTool JudgeIsEmpty:self.tf1.text]) {
        [MBProgressHUD showError:@"请输入红包金额"];
        return;
    }
    if ([MyTool JudgeIsEmpty:self.tf3.text]) {
        [MBProgressHUD showError:@"请输入红包红包个数"];
        return;
    }
    if (f1/f2<0.00999999977) {
        [MBProgressHUD showError:@"单个红包金额不可低于0.01趣币"];
        return;
    }
    NSString *tf2String = [MyTool JudgeIsEmpty:self.tf2.text] ? @"恭喜发财，大吉大利":self.tf2.text;
    if ([MyTool isContainsTwoEmoji:tf2String]) {
        [MBProgressHUD showError:@"留言含有非法字符"];
        return;
    }
    [self showHudInView:self.view hint:@"正在发红包..."];
    WS(weakSelf)
    [MyAPI AppNoPushRedPackageQunWithHuanxinGroupId:self.roomId WithMoney:self.tf1.text WithAmount:self.tf3.text WithPayPassword:payStr WithRemark:tf2String WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [self hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        if ([result isEqualToString:@"0"]){
            
            if (weakSelf.noPushQunViewControllerBlock_reloadData) {
                weakSelf.noPushQunViewControllerBlock_reloadData();
            }
            
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
            [weakSelf showHint:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [self hideHud];
    }];
}

@end
