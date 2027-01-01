//
//  ZCZSixPsdView.m
//  hongbao
//
//  Created by admin on 2017/11/27.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZSixPsdView.h"
#import "ZCZTextField.h"
#import "IQKeyboardManager.h"
#import "IQBarButtonItem.h"

@interface ZCZSixPsdView ()<ZCZTextFieldDelegate,UIGestureRecognizerDelegate,UITextFieldDelegate>

@property (strong, nonatomic) UIView *payPsdMainView;

@property (strong, nonatomic) ZCZTextField *payPsdTF_one;

@property (strong, nonatomic) ZCZTextField *payPsdTF_two;

@property (strong, nonatomic) ZCZTextField *payPsdTF_three;

@property (strong, nonatomic)  ZCZTextField *payPsdTF_four;

@property (strong, nonatomic) ZCZTextField *payPsdTF_five;

@property (strong, nonatomic) ZCZTextField *payPsdTF_six;

@property (nonatomic,assign) float keyboard_height;

@property (nonatomic,assign) BOOL isStart;

@property (strong, nonatomic) UIAlertController *alertController;

@end

@implementation ZCZSixPsdView

-(id)initCreateViewWithFrame:(CGRect)frame{
    if(self = [super initWithFrame:frame]){
        self.frame = CGRectMake(0, 0, frame.size.width, frame.size.height);
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.3];//RGBA(255, 255, 255, 0);
//        _isStart = YES;
//        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
//        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHidden:) name:UIKeyboardWillHideNotification object:nil];
        
//        UITextField *keyword = [UITextField new];
//        [self addSubview: keyword];
//
//        [keyword becomeFirstResponder];
       
        [self createUI];
    }
    return self;
}

-(void)createUI{
    UIView * contview = [[UIView alloc]init];
    contview.backgroundColor = [UIColor whiteColor];
    [self addSubview:contview];
    //点击手势
    UITapGestureRecognizer *r5 = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(doTapChange:)];
    r5.numberOfTapsRequired = 1;
    [contview addGestureRecognizer:r5];
    
    UILabel * lab = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, kScreen_Width, 44)];
    lab.text = @"输入密码";
    lab.textAlignment = NSTextAlignmentCenter;
    lab.font = [MyTool FONT:16];
    [contview addSubview:lab];
    
    UIButton * cancelBtn = [[UIButton alloc]initWithFrame:CGRectMake(kScreen_Width-55, 0, 50, 44)];
    //[cancelBtn setImage:[UIImage imageNamed:@""] forState:0];
    [cancelBtn setTitle:@"×" forState:0];
    [cancelBtn setTitleColor:DH_UIColorFromRGB(0x333333) forState:0];
    cancelBtn.titleLabel.font = [MyTool FONT:25];
    [cancelBtn addTarget:self action:@selector(cancelBtn) forControlEvents:UIControlEventTouchUpInside];
    [contview addSubview:cancelBtn];
    
    UIView * line1 = [[UILabel alloc]initWithFrame:CGRectMake(0, 44, kScreen_Width, 0.5)];
    line1.backgroundColor = DH_UIColorFromRGB(0xbbbbbb);
    [contview addSubview:line1];
    
    self.inputStr = [[NSMutableString alloc]init];
    self.inputView = [[UIView alloc]initWithFrame:CGRectMake((kScreen_Width-243.5)/2.0, CGRectGetMaxY(line1.frame)+12, 243.5, 41)];
    [contview addSubview:self.inputView];
//    self.inputView.layer.masksToBounds = YES;
//    self.inputView.layer.cornerRadius = 4;
    self.inputView.backgroundColor = DH_UIColorFromRGB(0xcccccc);
    
    for (int i = 0 ;i<6;i++) {
        UITextField *  tf = [[UITextField alloc]initWithFrame:CGRectMake(i*40.5+0.5, 0.5, 40, 40)];
        tf.backgroundColor = [UIColor whiteColor];
        tf.secureTextEntry = YES;
        tf.textAlignment = NSTextAlignmentCenter;
        tf.tag = 100 + i;
        tf.userInteractionEnabled = NO;
        tf.enabled = NO;
        [self.inputView addSubview:tf];
    }
    
    UIButton * btn = [[UIButton alloc]initWithFrame:CGRectMake(kScreen_Width-85, CGRectGetMaxY(self.inputView.frame), 70, 45)];
    [btn setTitle:@"忘记密码?" forState:0];
    [btn setTitleColor:DH_UIColorFromRGB(0xD63D1D) forState:0];
    btn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    btn.titleLabel.font = [MyTool FONT:14];
    [btn addTarget:self action:@selector(forgetMethod) forControlEvents:UIControlEventTouchUpInside];
    [contview addSubview:btn];
    
    UIView * keybodView = [[UIView alloc]initWithFrame:CGRectMake(0, CGRectGetMaxY(btn.frame), kScreen_Width, 45*4+2.5)];
    keybodView.backgroundColor = DH_UIColorFromRGB(0xbbbbbb);
    [contview addSubview:keybodView];
    
    for (int i = 0;i<12;i++) {
        UIButton * btn = [[UIButton alloc]init];
        btn.tag = 100 + i;
        if (i%3 == 1) {
            btn.frame = CGRectMake(kScreen_Width/3.0+0.5, (i/3)*45.5+0.5, kScreen_Width/3.0-1, 45);
        }else{
            btn.frame = CGRectMake(kScreen_Width*(i%3)/3.0, (i/3)*45.5+0.5, kScreen_Width/3.0, 45);
        }
        if (i == 9) {
            [btn setTitle:@"返回" forState:0];
            btn.titleLabel.font = [MyTool FONT:14];
            [btn setTitleColor:[UIColor whiteColor] forState:0];
            btn.backgroundColor = [UIColor clearColor];
        }else if (i == 11) {
            [btn setTitle:@"删除" forState:0];
            btn.titleLabel.font = [MyTool FONT:14];
            [btn setTitleColor:[UIColor whiteColor] forState:0];
            btn.backgroundColor = [UIColor clearColor];
        }else{
            btn.backgroundColor = [UIColor whiteColor];
            btn.titleLabel.font = [MyTool FONT:20];
            [btn setTitleColor:[UIColor blackColor] forState:0];
            [btn setTitle:[NSString stringWithFormat:@"%d",i+1] forState:0];
            if (i == 10) {
                [btn setTitle:@"0" forState:0];
            }
        }
        [btn addTarget:self action:@selector(keybodBtnMethod:) forControlEvents:UIControlEventTouchUpInside];
        [keybodView addSubview:btn];
    }
    
    contview.frame = CGRectMake(0, kScreen_Height-(CGRectGetMaxY(keybodView.frame)+SCREEN_TabBarFootHeight), kScreen_Width, CGRectGetMaxY(keybodView.frame)+SCREEN_TabBarFootHeight);
}
-(void)doTapChange:(UITapGestureRecognizer *)tapGes{
    [self hide];
    if (self.sixPsdView_cancelAction) {
        self.sixPsdView_cancelAction();
    }
}
-(void)cancelBtn{
    [self hide];
    if (self.sixPsdView_cancelAction) {
        self.sixPsdView_cancelAction();
    }
}
-(void)forgetMethod{
    [self hide];
    if (self.sixPsdView_forgetPwdAction) {
        self.sixPsdView_forgetPwdAction();
    }
}
-(void)keybodBtnMethod:(UIButton *)btn{
    if (btn.tag == 109) {
        [self hide];
        if (self.sixPsdView_forgetPwdAction) {
            self.sixPsdView_forgetPwdAction();
        }
    }else if (btn.tag == 111){
        if (self.inputStr.length > 0) {
            [self.inputStr deleteCharactersInRange:NSMakeRange(self.inputStr.length-1, 1)];
            [self reloadTFView];
        }
    }else{
        if (self.inputStr.length < 6) {
            [self.inputStr appendFormat:btn.currentTitle];
            [self reloadTFView];
            if (self.inputStr.length == 6) {
                [self hide];
                if (self.sixPsdView_sureAction) {
                    self.sixPsdView_sureAction(self.inputStr);
                }
            }
        }
    }
}
-(void)reloadTFView{
    NSLog(@"===%@",self.inputStr);
    for (int i = 0;i<6;i++) {
        UITextField * tf = [self.inputView viewWithTag:100+i];
        if (self.inputStr.length <= i) {
            tf.text = @"";
        }else{
            tf.text = [self.inputStr substringWithRange:NSMakeRange(i, 1)];
        }
    }
}

//-(void)createUI{
//    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.frame.size.width, self.frame.size.height)];
//    bgView.backgroundColor = RGBA(0, 0, 0, 0);
//    [self addSubview:bgView];
//
//    float indexWidth = (self.frame.size.width-40)/6;
//    float psdView_orignY = self.frame.size.height - indexWidth - _keyboard_height-5 - 40;
//
//
//    BlockButton *blockBtn = ({
//        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeRoundedRect];
//        [clickBtn setTitle:@"" forState:UIControlStateNormal];
//        [clickBtn setBackgroundColor:RGBA(255, 255, 255, 0
//                                          )];
//        [clickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
//
//        clickBtn.frame = CGRectMake(0, 0, self.frame.size.width, psdView_orignY);//大小和位置
//        WS(weakSelf)
//        clickBtn.block = ^(BlockButton *btn) {
//            if(weakSelf.sixPsdView_cancelAction) {
//                weakSelf.sixPsdView_cancelAction();
//            }
//        };
//        [self addSubview:clickBtn];
//        clickBtn;
//    });
//    [self addSubview:blockBtn];
//
//    //背景白色遮罩
//    UIView *whiteView = [[UIView alloc]initWithFrame:CGRectMake(0, psdView_orignY-10, self.frame.size.width, self.frame.size.height - psdView_orignY+10)];
//    whiteView.backgroundColor = [UIColor whiteColor];
//    [self addSubview:whiteView];
//
//    _payPsdMainView = [[UIView alloc]initWithFrame:CGRectMake((self.frame.size.width - indexWidth*6)/2.0, psdView_orignY, indexWidth*6, indexWidth)];
//    _payPsdMainView.backgroundColor = [UIColor whiteColor];
//    [self addSubview:_payPsdMainView];
//
//    _payPsdMainView.layer.masksToBounds = YES;
//    _payPsdMainView.layer.borderWidth = 1;
//    _payPsdMainView.layer.borderColor = RGB(129, 194, 248).CGColor;
//
//    for (int i = 0; i<6; i++) {
//        CGRect indexFrame = CGRectMake(indexWidth*i, 0, indexWidth, indexWidth);
//        switch (i) {
//
//            case 0:
//            {
//                _payPsdTF_one = [[ZCZTextField alloc]initWithFrame:indexFrame];
//                _payPsdTF_one.tag = 1;
//                _payPsdTF_one.textAlignment = NSTextAlignmentCenter;
//                _payPsdTF_one.keyboardType = UIKeyboardTypeNumberPad;
//                _payPsdTF_one.secureTextEntry = YES;
//                [_payPsdMainView addSubview:_payPsdTF_one];
//            }
//                break;
//            case 1:
//            {
//                _payPsdTF_two = [[ZCZTextField alloc]initWithFrame:indexFrame];
//                _payPsdTF_two.tag = 2;
//                _payPsdTF_two.keyboardType = UIKeyboardTypeNumberPad;
//                _payPsdTF_two.secureTextEntry = YES;
//                _payPsdTF_two.textAlignment = NSTextAlignmentCenter;
//                [_payPsdMainView addSubview:_payPsdTF_two];
//            }
//                break;
//            case 2:
//            {
//                _payPsdTF_three = [[ZCZTextField alloc]initWithFrame:indexFrame];
//                _payPsdTF_three.tag = 3;
//                _payPsdTF_three.keyboardType = UIKeyboardTypeNumberPad;
//                _payPsdTF_three.textAlignment = NSTextAlignmentCenter;
//                _payPsdTF_three.secureTextEntry = YES;
//                [_payPsdMainView addSubview:_payPsdTF_three];
//            }
//                break;
//            case 3:
//            {
//                _payPsdTF_four = [[ZCZTextField alloc]initWithFrame:indexFrame];
//                _payPsdTF_four.tag = 4;
//                _payPsdTF_four.keyboardType = UIKeyboardTypeNumberPad;
//                _payPsdTF_four.textAlignment = NSTextAlignmentCenter;
//                _payPsdTF_four.secureTextEntry = YES;
//                [_payPsdMainView addSubview:_payPsdTF_four];
//            }
//                break;
//            case 4:
//            {
//                _payPsdTF_five = [[ZCZTextField alloc]initWithFrame:indexFrame];
//                _payPsdTF_five.tag = 5;
//                _payPsdTF_five.keyboardType = UIKeyboardTypeNumberPad;
//                _payPsdTF_five.textAlignment = NSTextAlignmentCenter;
//                _payPsdTF_five.secureTextEntry = YES;
//                [_payPsdMainView addSubview:_payPsdTF_five];
//            }
//                break;
//            case 5:
//            {
//                _payPsdTF_six = [[ZCZTextField alloc]initWithFrame:indexFrame];
//                _payPsdTF_six.tag = 6;
//                _payPsdTF_six.keyboardType = UIKeyboardTypeNumberPad;
//                _payPsdTF_six.secureTextEntry = YES;
//                _payPsdTF_six.textAlignment = NSTextAlignmentCenter;
//                [_payPsdMainView addSubview:_payPsdTF_six];
//            }
//                break;
//            default:
//                break;
//        }
//
//        if (i!=5) {
//            UILabel *lineLabel = [[UILabel alloc]initWithFrame:CGRectMake(indexWidth*(i+1)-1, 0, 1, indexWidth)];
//            lineLabel.backgroundColor = RGB(129, 194, 248);
//            [_payPsdMainView addSubview:lineLabel];
//        }
//    }
//
//    [_payPsdTF_one addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
//    [_payPsdTF_two addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
//    [_payPsdTF_three addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
//    [_payPsdTF_four addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
//    [_payPsdTF_five addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
//    [_payPsdTF_six addTarget:self action:@selector(checkIsEditAction) forControlEvents:UIControlEventEditingChanged];
//    ///////////////////--------------新方法-----------///////////////////
//
//    _payPsdTF_one.ZCZ_delegate = self;
//    _payPsdTF_two.ZCZ_delegate = self;
//    _payPsdTF_three.ZCZ_delegate = self;
//    _payPsdTF_four.ZCZ_delegate = self;
//    _payPsdTF_five.ZCZ_delegate = self;
//    _payPsdTF_six.ZCZ_delegate = self;
//
//    [self checkIsEditAction];
//
//
////    BlockButton *moreBtn = ({
//        BlockButton *clickBtn = [BlockButton buttonWithType:UIButtonTypeCustom];
//        [clickBtn setTitle:@"忘记密码" forState:UIControlStateNormal];
//        [clickBtn.titleLabel setFont:[MyTool FONT:15]];
//
//        [clickBtn setBackgroundColor:[UIColor whiteColor]];
//        [clickBtn setTitleColor:RGB(42, 53, 212) forState:UIControlStateNormal];
//        clickBtn.frame = CGRectMake(self.frame.size.width - 20-100, _payPsdMainView.frame.origin.y + _payPsdMainView.frame.size.height, 100,40);
//        clickBtn.layer.masksToBounds = YES;
//        clickBtn.layer.cornerRadius = 4;
// WS(weakSelf)
//        clickBtn.block = ^(BlockButton *btn) {
//            if (weakSelf.sixPsdView_forgetPwdAction) {
//                weakSelf.sixPsdView_forgetPwdAction();
//            }
//        };
////        clickBtn;
////    });
//    [self addSubview:clickBtn];
//}
//
//-(void)setEnableWithInteger:(NSInteger)integer{
//    _payPsdTF_one.userInteractionEnabled = NO;
//    _payPsdTF_two.userInteractionEnabled= NO;
//    _payPsdTF_three.userInteractionEnabled = NO;
//    _payPsdTF_four.userInteractionEnabled = NO;
//    _payPsdTF_five.userInteractionEnabled = NO;
//    _payPsdTF_six.userInteractionEnabled= NO;
//    if (integer == 1) {
//        _payPsdTF_one.userInteractionEnabled = YES;
//        [_payPsdTF_one becomeFirstResponder];
//    }else if (integer == 2) {
//        _payPsdTF_two.userInteractionEnabled = YES;
//        [_payPsdTF_two becomeFirstResponder];
//    }else if (integer == 3) {
//        _payPsdTF_three.userInteractionEnabled = YES;
//        [_payPsdTF_three becomeFirstResponder];
//    }else if (integer == 4) {
//        _payPsdTF_four.userInteractionEnabled = YES;
//        [_payPsdTF_four becomeFirstResponder];
//    }else if (integer == 5) {
//        _payPsdTF_five.userInteractionEnabled = YES;
//        [_payPsdTF_five becomeFirstResponder];
//    }else if (integer == 6) {
//        _payPsdTF_six.userInteractionEnabled = YES;
//        [_payPsdTF_six becomeFirstResponder];
//    }
//}
//
//#pragma mark - 协议
//-(void)ZCZTextFieldDeleteBackward:(ZCZTextField *)textField{
//
//    if (![MyTool isNULL:_payPsdTF_six.text]) {
//        _payPsdTF_six.text = nil;
//
//        [self setEnableWithInteger:6];
//    }else if (![MyTool isNULL:_payPsdTF_five.text]) {
//        _payPsdTF_five.text = nil;
//
//        [self setEnableWithInteger:5];
//    }else if (![MyTool isNULL:_payPsdTF_four.text]) {
//        _payPsdTF_four.text = nil;
//
//       [self setEnableWithInteger:4];
//    }else if (![MyTool isNULL:_payPsdTF_three.text]) {
//        _payPsdTF_three.text = nil;
//
//      [self setEnableWithInteger:3];
//    }else if (![MyTool isNULL:_payPsdTF_two.text]) {
//        _payPsdTF_two.text = nil;
//
//        [self setEnableWithInteger:2];
//    }else if (![MyTool isNULL:_payPsdTF_one.text]) {
//        _payPsdTF_one.text = nil;
//
//       [self setEnableWithInteger:1];
//    }
//}
//
//#pragma mark - 键盘开始响应
//-(void)bottomKeywordAction{
//        [self checkIsEditAction];
//}
//
//-(void)checkIsEditAction{
//
//    if ([MyTool isNULL:_payPsdTF_one.text]&&(_payPsdTF_one.text.length<1)) {
//        [self setEnableWithInteger:1];
//        return;
//    }
//    if ([MyTool isNULL:_payPsdTF_two.text]&&(_payPsdTF_two.text.length<1)) {
//        [self setEnableWithInteger:2];
//        return;
//    }
//    if ([MyTool isNULL:_payPsdTF_three.text]&&(_payPsdTF_three.text.length<1)) {
//        [self setEnableWithInteger:3];
//        return;
//    }
//    if ([MyTool isNULL:_payPsdTF_four.text]&&(_payPsdTF_four.text.length<1)) {
//        [self setEnableWithInteger:4];
//        return;
//    }
//    if ([MyTool isNULL:_payPsdTF_five.text]&&(_payPsdTF_five.text.length<1)) {
//        [_payPsdTF_five becomeFirstResponder];
//        [self setEnableWithInteger:5];
//        return;
//    }
//    if ([MyTool isNULL:_payPsdTF_six.text]&&(_payPsdTF_six.text.length<1)) {
//        [self setEnableWithInteger:6];
//        return;
//    }else{
//        _payPsdTF_six.enabled = NO;
//
//        NSString *payPsdStr = [NSString stringWithFormat:@"%@%@%@%@%@%@",_payPsdTF_one.text,_payPsdTF_two.text,_payPsdTF_three.text,_payPsdTF_four.text,_payPsdTF_five.text,_payPsdTF_six.text];
//
//        if (_sixPsdView_sureAction) {
//            _sixPsdView_sureAction(payPsdStr);
//        }
//    }
//}
//
///**
// *  键盘将要显示
// *
// *  @param notification 通知
// */
//-(void)keyboardWillShow:(NSNotification *)notification
//{
//    if (_isStart == YES) {
//        //这样就拿到了键盘的位置大小信息frame，然后根据frame进行高度处理之类的信息
//        CGRect frame = [[[notification userInfo] objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
//        _keyboard_height = frame.size.height;
//        _isStart = NO;
//        [self createUI];
//    }
//}
//
//- (void)doneAction:(IQBarButtonItem *)barButton{
//
//}
//
//- (void)keyboardWillHide:(NSNotification*)aNotification{
//
//}
//
//- (void)keyboardDidHide:(NSNotification*)aNotification{
//
//    if (_sixPsdView_cancelAction) {
//        _sixPsdView_cancelAction();
//    }
//}
//
///**
// *  键盘将要隐藏
// *
// *  @param notification 通知
// */
//-(void)keyboardWillHidden:(NSNotification *)notification
//{
//    CGRect frame = [[[notification userInfo] objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
//
//}

- (UIViewController *)topViewController {
    UIWindow *window = DHKeyWindow();
    UIViewController *vc = window.rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    if ([vc isKindOfClass:[UINavigationController class]]) {
        vc = ((UINavigationController *)vc).visibleViewController;
    } else if ([vc isKindOfClass:[UITabBarController class]]) {
        vc = ((UITabBarController *)vc).selectedViewController;
    }
    return vc;
}

-(void)show{
    if (self.alertController != nil) {
        return;
    }
    UIViewController *topVC = [self topViewController];
    if (topVC == nil) {
        return;
    }
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"输入支付密码" message:@"请输入6位支付密码" preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) weakSelf = self;
    [alert addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.secureTextEntry = YES;
        textField.keyboardType = UIKeyboardTypeNumberPad;
        textField.placeholder = @"请输入6位支付密码";
        textField.delegate = weakSelf;
        [textField addTarget:weakSelf action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    }];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        weakSelf.alertController = nil;
        if (weakSelf.sixPsdView_cancelAction) {
            weakSelf.sixPsdView_cancelAction();
        }
    }];
    UIAlertAction *forget = [UIAlertAction actionWithTitle:@"忘记密码?" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        weakSelf.alertController = nil;
        if (weakSelf.sixPsdView_forgetPwdAction) {
            weakSelf.sixPsdView_forgetPwdAction();
        }
    }];
    UIAlertAction *sure = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        UITextField *tf = alert.textFields.firstObject;
        weakSelf.alertController = nil;
        if (weakSelf.sixPsdView_sureAction) {
            weakSelf.sixPsdView_sureAction(tf.text);
        }
    }];
    sure.enabled = NO;
    [alert addAction:cancel];
    [alert addAction:forget];
    [alert addAction:sure];
    self.alertController = alert;
    [topVC presentViewController:alert animated:YES completion:nil];
}

- (void)textFieldDidChange:(UITextField *)textField {
    for (UIAlertAction *action in self.alertController.actions) {
        if ([action.title isEqualToString:@"确定"]) {
            action.enabled = textField.text.length == 6;
        }
    }
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if (string.length == 0) {
        return YES;
    }
    NSCharacterSet *nonDigits = [[NSCharacterSet decimalDigitCharacterSet] invertedSet];
    if ([string rangeOfCharacterFromSet:nonDigits].location != NSNotFound) {
        return NO;
    }
    NSUInteger newLength = textField.text.length - range.length + string.length;
    return newLength <= 6;
}

-(void)hide{
    if (self.alertController) {
        [self.alertController dismissViewControllerAnimated:YES completion:nil];
        self.alertController = nil;
    }
    [self removeFromSuperview];
}
@end
