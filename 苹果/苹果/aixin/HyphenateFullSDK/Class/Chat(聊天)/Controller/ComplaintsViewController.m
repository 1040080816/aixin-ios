//
//  ComplaintsViewController.m
//  hongbao
//
//  Created by luoping on 2017/4/26.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ComplaintsViewController.h"
#import "MyAPI.h"
@interface ComplaintsViewController ()
@property (nonatomic,strong)NSArray *BtnArray;
@property (nonatomic,strong)NSArray *IconArray;
@property (nonatomic,strong)NSMutableArray *numArray;
@end

@implementation ComplaintsViewController
-(NSArray *)BtnArray{
    if (_BtnArray == nil) {
        _BtnArray = [[NSMutableArray alloc]init];
    }
    return _BtnArray;
}
-(NSMutableArray *)numArray{
    if (_numArray == nil) {
        _numArray = [[NSMutableArray alloc]init];
    }
    return _numArray;
}
-(NSArray *)IconArray{
    if (_IconArray == nil) {
        _IconArray = [[NSMutableArray alloc]init];
    }
    return _IconArray;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = @"投诉";
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWasShown:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector (keyboardHide:) name: UIKeyboardWillHideNotification object:nil];
    self.sureBtn.layer.cornerRadius = 10;
    self.sureBtn.layer.masksToBounds = YES;
    self.BtnArray = @[self.btn1,self.btn2,self.btn3,self.btn4,self.btn5];
    self.IconArray = @[self.icon1,self.icon2,self.icon3,self.icon4,self.icon5];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(endEdit)];
    [self.view addGestureRecognizer:tap];
    
}
-(void)endEdit{
     self.view.y = 0;
    [self.view endEditing:YES];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
#pragma mark - 键盘出现函数
- (void)keyboardWasShown:(NSNotification *)notif
{
    NSDictionary *info = [notif userInfo];
    NSValue *value = [info objectForKey:UIKeyboardFrameEndUserInfoKey];
    CGSize keyboardSize = [value CGRectValue].size;
    NSLog(@"%f",keyboardSize.height);
    //开始动画
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
    self.view.y = -200;
    
    //动画结束
    [UIView commitAnimations];
    
}
#pragma mark - 键盘关闭函数
-(void)keyboardHide:(NSNotification *)notif
{
    NSDictionary *info = [notif userInfo];
    NSValue *value = [info objectForKey:UIKeyboardFrameEndUserInfoKey];
    CGSize keyboardSize = [value CGRectValue].size;
    NSLog(@"%f",keyboardSize.height);
    //开始动画
    [UIView beginAnimations:nil context:nil];
    //设定动画持续时间
    [UIView setAnimationDuration:0.3];
   self.view.y = 0;
    //动画结束
    [UIView commitAnimations];
}
- (IBAction)BtnClick:(UIButton *)sender {
    sender.selected = !sender.selected;
      UIImageView *img = self.IconArray[sender.tag-1];
    if (sender.selected) {
        img.image= [UIImage imageNamed:@"dui1"];
        
        
    }else{
        img.image = [UIImage imageNamed:@"dui2"];
    }
}
- (IBAction)sureBtn:(UIButton *)sender {
    [self.numArray removeAllObjects];
    for (UIButton *btn in self.BtnArray) {
        if (btn.selected) {
            [self.numArray addObject:[NSString stringWithFormat:@"%ld",(long)btn.tag]];
        }
    }

    NSString *tempString = [self.numArray componentsJoinedByString:@","];
    tempString = [NSString stringWithFormat:@"%@,%@",tempString,self.tf1.text];
    __weak typeof(self) weakSelf = self;
    [self showHudInView:self.view hint:@"正在投诉"];
    [MyAPI AppComplainWithDesc:tempString WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = [NSString stringWithFormat:@"%@",[dic objectForKey:result_Paramter]];
        NSString *message = [NSString stringWithFormat:@"%@",[dic objectForKey:message_Paramter]];
        NSLog(@"---------%@",dic);
        
        
        if ([result isEqualToString:@"0"]){
            [weakSelf showHint:message];
            [weakSelf.navigationController popViewControllerAnimated:YES];
        }else{
        
            [MBProgressHUD showError:message];
        }
 
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [MBProgressHUD showError:@"投诉失败请稍后重试"];
    }];
}
@end
