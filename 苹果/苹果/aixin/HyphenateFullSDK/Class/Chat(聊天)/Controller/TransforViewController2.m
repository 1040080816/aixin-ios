//
//  TransforViewController2.m
//  hongbao
//
//  Created by luoping on 2017/3/17.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "TransforViewController2.h"
#import "MyAPI.h"
#import "PeoPleInfo.h"
#import "ZCZTransferMoneyController.h"
#import "ForgetPdViewController.h"

@interface TransforViewController2 ()<UITextFieldDelegate>
@property (nonatomic,strong)UITextField *tf2;
@property (nonatomic,strong)UILabel *label;
@property (nonatomic,strong)UIView *view1;
@property (nonatomic,assign)BOOL isCtr;
@property (nonatomic,copy)NSString *oldString ;
@property (nonatomic,copy)NSString *turnInName;
@property (nonatomic,copy)NSString *nickname;

@property (nonatomic,strong) ZCZPeopleHXModel *peopleModel;

@end
#define myDotNumbers     @"0123456789.\n"
#define myNumbers          @"0123456789\n"
@implementation TransforViewController2

static ZCZPeopleHXModel *extracted(TransforViewController2 *object) {
    return [MyTool getPeopleMsgFromHomeId:object->_name];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    _peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:extracted(self)];
    
    self.navigationItem.rightBarButtonItem = ({
        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeRoundedRect];
        [clickBtn setTitle:@"转账记录" forState:UIControlStateNormal];
        [clickBtn.titleLabel setFont:[UIFont systemFontOfSize:15]];
        
        [clickBtn setBackgroundColor:[UIColor clearColor]];
        [clickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        
        clickBtn.frame = CGRectMake(0, 0, 80, 20);
        WS(weakSelf)
        clickBtn.block = ^(BlockButton *btn) {
            ZCZTransferMoneyController *vc = [[ZCZTransferMoneyController alloc]init];
            vc.transferMoneyId = weakSelf.peopleModel.userid;
            [weakSelf.navigationController pushViewController:vc animated:YES];
        };
        UIBarButtonItem * naviButtonItem = [[UIBarButtonItem alloc] initWithCustomView:clickBtn];
        naviButtonItem;
    });
    
    
    [self configUI];
    
}

-(void)back1{
    [self dismissViewControllerAnimated:YES completion:nil];
}
-(void)cancelEdit{
    [self.view endEditing:YES];
}

#pragma mark - 打开密码界面
-(void)inputPsdAction{
   [self ZhuanZhang:@""];
}

-   (void)ZhuanZhang:(NSString*)str
{
    if (self.tf2.text.length==0){
        [MBProgressHUD showError:@"请输入转账金额"];
        return;
    }else{
        [self showHudInView:self.view hint:@"正在转账..."];
        WS(weakSelf)
        [MyAPI AppTranforMoneyWithPayPassword:str WithFriendUserId:_peopleModel.userid WithMoney:_tf2.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            
            NSDictionary *dic = (NSDictionary *)json;
            NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
            NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
            NSLog(@"---------%@",dic);
            if ([result isEqualToString:@"0"]){
                
                ZCZUserModel *userModel = [ZCZUserModel mj_objectWithKeyValues:[MyTool getUserModel]];
                userModel.funMoney = [NSString stringWithFormat:@"%.2f",[userModel.funMoney floatValue]-[_tf2.text floatValue]];
                [MyTool saveUserModel:userModel];
                
                [weakSelf sendMsg:weakSelf.tf2.text WithNameId:weakSelf.name];
                [weakSelf.navigationController popViewControllerAnimated:YES];
            }else{
                [weakSelf hideHud];
                [MBProgressHUD showError:message];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            NSLog(@"error=%@",error);
            [self hideHud];
        }];
    }

}

-(void)gotoSetPsd{
    //    ZCZSettingPayPsdController *vc = [[ZCZSettingPayPsdController alloc]init];
    //    [self.navigationController pushViewController:vc animated:YES];
    ForgetPdViewController *vc = [ForgetPdViewController new];
    [self.navigationController pushViewController:vc animated:YES];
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
-(void)configUI{
    
    
    self.view.backgroundColor = [UIColor colorWithRed:242.0/255 green:242.0/255 blue:242.0/255 alpha:1.0];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(cancelEdit)];
    [self.view addGestureRecognizer:tap];
    
    self.title = @"转账";
    
    UIView *view1 = [[UIView alloc]init];
    self.view1 = view1;
    view1.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:view1];
    [view1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view).offset(20);
        make.top.equalTo(self.view).offset(50);
        make.right.equalTo(self.view).offset(-20);
        make.height.mas_equalTo(320);
    }];
    
    
    //头像
    UIImageView *indexIV = ({
        UIImageView *imageView = [[UIImageView alloc]init];
        
        [imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(self.peopleModel.avatarUrl)] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
        [imageView setContentMode:UIViewContentModeScaleAspectFit];
        imageView;
    });
    [view1 addSubview:indexIV];
    [indexIV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view1).offset(40);
        make.width.mas_equalTo(60);
        make.height.mas_equalTo(60);
        make.centerX.equalTo(self.view1);
    }];
    // 手机号
    UILabel *phoneLb = [[UILabel alloc]init];
    if (_peopleModel.phone.length<11) {
        phoneLb.text=_peopleModel.phone;
    }
    else
    {
        phoneLb.text = [_peopleModel.phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
    }
    phoneLb.textAlignment = NSTextAlignmentCenter;
    phoneLb.font = [MyTool FONT:15];
    phoneLb.textColor = [UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1.0];
    [view1 addSubview:phoneLb];
    [phoneLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(indexIV.mas_bottom).offset(10);
        make.left.equalTo(view1).offset(20);
        make.right.equalTo(view1).offset(-20);
        make.height.mas_equalTo(20);
    }];
    
    // 昵称
    UILabel *nicknameLb = [[UILabel alloc]init];
    nicknameLb.text = _peopleModel.nickname;
    nicknameLb.font = [MyTool FONT:15];
    nicknameLb.textColor = [UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1.0];
    nicknameLb.textAlignment = NSTextAlignmentCenter;
    [view1 addSubview:nicknameLb];
    [nicknameLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(phoneLb.mas_bottom).offset(5);
        make.left.equalTo(view1).offset(20);
        make.right.equalTo(view1).offset(-20);
        make.height.mas_equalTo(20);
    }];
    
    // 转账
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = @"转账金额";
    label1.font = [MyTool FONT:15];
    label1.textColor = [UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1.0];
    [view1 addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(nicknameLb.mas_bottom).offset(10);
        make.left.equalTo(view1).offset(20);
        
    }];
    self.label = label1;
    UILabel *label2 = [[UILabel alloc]init];
    label2.text = @"￥";
    label2.font = [MyTool FONT:30];
    label2.textColor = [UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1.0];
    [view1 addSubview:label2];
    [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(20);
        make.left.equalTo(view1).offset(20);
        make.width.mas_equalTo(30);
        
    }];
    UITextField *tf2 = [[UITextField alloc]init];
    tf2.placeholder = @"请输入转账金额";
    tf2.delegate = self;
    tf2.keyboardType = UIKeyboardTypeDecimalPad;
    [view1 addSubview:tf2];
    self.tf2 = tf2;
    [tf2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(label1.mas_bottom).offset(20);
        make.left.equalTo(label2.mas_right).offset(10);
        make.height.mas_equalTo(30);
        make.right.equalTo(self.view1.mas_right).offset(-20);
    }];
    
    UIView *lineView1 = [[UIView alloc]init];
    lineView1.backgroundColor = [ UIColor colorWithRed:218/255.0 green:218/255.0 blue:218/255.0 alpha:0.6];
    [view1 addSubview:lineView1];
    [lineView1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tf2.mas_bottom).offset(5);
        make.left.equalTo(label2.mas_right).offset(10);
        make.height.mas_equalTo(1);
        make.right.equalTo(view1.mas_right).offset(-20);
    }];
    //转账的点击事件
    UIButton *btn2 = [[UIButton alloc]init];
    [btn2 setTitle:@"转账" forState:UIControlStateNormal];
    btn2.titleLabel.font = [MyTool FONT:15];
    [btn2 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn2.backgroundColor = main_btnColor;
    [btn2 setRadio];
    [btn2 addTarget:self action:@selector(tranforMoney) forControlEvents:UIControlEventTouchUpInside];
    [view1 addSubview:btn2];
    [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(view1).offset(-20);
        make.left.equalTo(view1).offset(20);
        make.top.equalTo(lineView1.mas_bottom).offset(20);
        make.height.mas_equalTo(40);
    }];
    
    
}
//新的视图
-(void)createNew:(PeoPleInfo *)model{
    NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,model.head]];
    UIImageView *img1 = [[UIImageView alloc]init];
    [img1 sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
    [self.view1 addSubview:img1];
    img1.layer.cornerRadius = 30;
    img1.layer.masksToBounds = YES;
    [img1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.width.mas_equalTo(60);
        make.centerX.equalTo(self.view1);
        make.top.equalTo(self.view1).offset(20);
    }];
    UILabel *label1 = [[UILabel alloc]init];
    label1.text = [NSString stringWithFormat:@"用户名: %@",model.loginName];
    self.nickname = model.nickName;
    label1.font = [MyTool FONT:15];
    label1.textColor = [UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1.0];
    [self.view1 addSubview:label1];
    [label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(img1.mas_bottom).offset(10);
        make.centerX.equalTo(self.view1);
        
    }];
    if (![MyTool JudgeIsEmpty:model.nickName]) {
        UILabel *label2 = [[UILabel alloc]init];
        label2.text = [NSString stringWithFormat:@"昵称: %@",model.nickName];
        label2.font = [MyTool FONT:15];
        label2.textColor = [UIColor colorWithRed:51/255.0 green:51/255.0 blue:51/255.0 alpha:1.0];
        [self.view addSubview:label2];
        [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(label1.mas_bottom).offset(10);
            make.centerX.equalTo(self.view1);
            
        }];
        [self.label mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(label2.mas_bottom).offset(40);
            make.left.equalTo(self.view1).offset(20);
        }];
        [self.view1 mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.view).offset(20);
            make.top.equalTo(self.view).offset(84);
            make.right.equalTo(self.view).offset(-20);
            make.height.mas_equalTo(370);
        }];
        
    }else{
        [self.label mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(label1.mas_bottom).offset(40);
            make.left.equalTo(self.view1).offset(20);
        }];
        [self.view1 mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.view).offset(20);
            make.top.equalTo(self.view).offset(84);
            make.right.equalTo(self.view).offset(-20);
            make.height.mas_equalTo(350);
        }];
    }
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string  {
    
    if (textField == self.tf2) {
        NSLog(@"判断是否执行");
        if (textField.text.length > 10) {
            return range.location < 11;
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

#pragma mark - 转账
-(void)tranforMoney{
    
    [self inputPsdAction];
}

-(void)sendMsg:(NSString *)money WithNameId:(NSString *)nameId{
    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel mj_objectWithKeyValues:[MyTool getPeopleMsgFromHomeId:nameId]];
    
    NSMutableDictionary *params = [[NSMutableDictionary alloc]initWithObjectsAndKeys:@"turn",@"msgType",money,@"money",@"对方已收到转账",@"MsgContent",peopleModel.nickname,@"nickname", peopleModel.avatarUrl,@"avatarurl",peopleModel.phone,@"phone",nil];
    [self.delegate TransforDelegateWithParams:params];
    
}
-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [self.view endEditing:YES];
    return YES;
}

-(void)textFieldDidBeginEditing:(UITextField *)textField{
    if (self.isCtr == YES) {
        [self.view1 mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.view).offset(20);
            make.top.equalTo(self.view).offset(-100);
            make.right.equalTo(self.view).offset(-20);
            make.height.mas_equalTo(420);
        }];
    }
}

-(BOOL)textFieldShouldEndEditing:(UITextField *)textField{
    if (self.isCtr ==YES) {
        [self.view1 mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.view).offset(20);
            make.top.equalTo(self.view).offset(84);
            make.right.equalTo(self.view).offset(-20);
            make.height.mas_equalTo(420);
        }];
        
    }
    
    
    return YES;
}

@end

