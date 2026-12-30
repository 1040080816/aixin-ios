//
//  SeachViewController.m
//  hongbao
//
//  Created by luoping on 2017/3/30.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "SeachViewController.h"
#import "MyAPI.h"
#import "ChatRoomModel1.h"
#import "RoomListCell.h"
#import "ChatViewController2.h"
@interface SeachViewController ()<UITextFieldDelegate,EMChatroomManagerDelegate>
@property (nonatomic,strong)UITextField *textField;
@property (nonatomic,strong)UIView *blackView;
@property (nonatomic,strong)UIView *pdView;
@property (nonatomic,strong)UITextField *tf1;
@property (nonatomic,copy)NSString *pdString;
@property (nonatomic,copy)NSString *roomId;
@property (nonatomic,copy)NSString *roomName;
@end

@implementation SeachViewController
-(UIView *)pdView{
    if (_pdView == nil) {
        _pdView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width-40, 150)];
        _pdView.center = self.tableView.center;
        _pdView.layer.cornerRadius = 5;
        _pdView.layer.masksToBounds = YES;
        _pdView.backgroundColor = [UIColor whiteColor];
        UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0,10 , _pdView.width, 40)];
        label1.text = @"输入密码";
        label1.font = [UIFont systemFontOfSize:22];
        label1.textColor = [UIColor colorWithRed:17/255.0 green:139/255.0 blue:226/255.0 alpha:1.0];
        label1.textAlignment = NSTextAlignmentCenter;
        [_pdView addSubview:label1];
        UITextField *tf1 = [[UITextField alloc]initWithFrame:CGRectMake(10, 60, self.view.width-60, 40)];
        tf1.borderStyle = UITextBorderStyleRoundedRect;
        self.tf1 = tf1;
        self.tf1.delegate = self;
        [_pdView addSubview:tf1];
        UIButton *btn1 = [[UIButton alloc]initWithFrame:CGRectMake(0, 110, _pdView.width/2, 30)];
        [btn1 addTarget:self action:@selector(CancelClick) forControlEvents:UIControlEventTouchUpInside];
        [btn1 setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
        [btn1 setTitle:@"取消" forState:UIControlStateNormal];
        [_pdView addSubview:btn1];
        UIButton *btn2 = [[UIButton alloc]initWithFrame:CGRectMake(_pdView.width/2, 110, _pdView.width/2, 30)];
        [btn2 addTarget:self action:@selector(SureClick) forControlEvents:UIControlEventTouchUpInside];
        [btn2 setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
        [btn2 setTitle:@"确定" forState:UIControlStateNormal];
        [_pdView addSubview:btn2];
    }
    return  _pdView;
}

-(UIView *)blackView{
    if (_blackView == nil) {
        _blackView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height)];
        _blackView.backgroundColor = [UIColor blackColor];
        _blackView.alpha = 0.5;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(cancle)];
        [_blackView addGestureRecognizer:tap];
    }
    return _blackView;
}
-(void)cancle{
    [self.pdView removeFromSuperview];
    self.pdView = nil;
    [self.blackView removeFromSuperview];
    self.blackView  =nil;
}
-(void)CancelClick{
    [self cancle];
}

-(void)SureClick{
//    ChatRoomModel1 *model = [self.dataArray objectAtIndex:self.index];
//    self.pdString = model.roomPwd ;
//    NSLog(@"%@",self.pdString);
//    if ([self.tf1.text isEqualToString:@""]) {
//        [MBProgressHUD showError:@"密码不为空"];
//    }else{
//        if (![self.pdString isEqualToString:self.tf1.text] ) {
//
//            [MBProgressHUD showError:@"密码输入错误"];
//        }else{
//            [self cancle];
//            NSString *username = [MyTool GetInfoWith:@"username"];
//            [MyAPI AppJoinRoomWithRoomId:model.Id WithName:username WithType: model.type WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//                [self hideHud];
//                NSDictionary *dic = (NSDictionary *)json;
//
//                NSString *result = dic[@"status"];
//                NSString *message = dic[@"info"];
//
//                if ([result boolValue] == YES){
//                    ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.Id conversationType:EMConversationTypeGroupChat];
//                    chatVC.titleName = model.name;
//                    chatVC.roomId =model.Id;
//                    chatVC.roomMasterName = model.loginName;
//                    chatVC.addTime = model.addTime;
//                    chatVC.notices = model.notice;
//                     chatVC.roomType = model.type;
//                    [self.navigationController pushViewController:chatVC animated:YES];
//
//                }else{
//                    if(![message isEqualToString:@"用户已经在房间了，无需再次加入"]){
//                        [MBProgressHUD showError:message];
//                    }
//                }
//            } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//                [self hideHud];
//                [MBProgressHUD showError:@"连接超时"];
//            }];
//
//        }
//
//    }
}
- (void)viewDidLoad {
    [super viewDidLoad];
    [self configUI];
}
-(void)configUI{
    self.view.backgroundColor = [UIColor whiteColor];
    UIView *view1 = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 200, 30)];
    UIImageView *imageView = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, 25, 25)];
    imageView.image = [UIImage imageNamed:@"img_searchs@2x"];
    [view1 addSubview:imageView];
    self.textField = [[UITextField alloc]initWithFrame:CGRectMake(40, 0, 160, 30)];
    UIColor *color = [UIColor whiteColor];
    self.textField.delegate = self;
    self.textField .attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索" attributes:@{NSForegroundColorAttributeName: color}];
    [self.textField becomeFirstResponder];
    self.textField.keyboardType = UIKeyboardTypeNamePhonePad;
    self.textField.returnKeyType = UIReturnKeySearch;
     self.textField.textColor = [UIColor whiteColor];
    [view1 addSubview:self.textField];
    self.navigationItem.titleView = view1;
    [self.tableView registerNib:[UINib nibWithNibName:@"RoomListCell" bundle:nil] forCellReuseIdentifier:@"RoomCell"];
    [[EMClient sharedClient].roomManager addDelegate:self delegateQueue:nil];
    self.tableView.frame = CGRectMake(0, 0,self.view.frame.size.width, self.view.frame.size.height);
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWasShown:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector (keyboardHide:) name: UIKeyboardWillHideNotification object:nil];
    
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
    self.pdView.y = SHeight-keyboardSize.height-self.pdView.height-64-20;
    
    //动画结束
    [UIView commitAnimations];
    
    
    //    _keyboardSize = keyboardSize.height;
    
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
    self.pdView.center = self.view.center;
    //动画结束
    [UIView commitAnimations];
    
    //    _keyboardSize = keyboardSize.height;
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    [self.textField resignFirstResponder];
}
-(void)loadData{
    [self showHudInView:self.view hint:@"正在搜索...."];
    [MyAPI AppSearchWithWhereText:self.textField.text WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [self hideHud];
        NSDictionary *dic = (NSDictionary *)json;
        NSString *result = dic[@"status"];
        NSString *message = dic[@"info"];
        if ([result boolValue] == YES){
            [self.view endEditing:YES];
            NSArray *arr1 = [MyTool ArrayWithJsonString: dic[@"data"]];
            for (NSDictionary *dic1 in arr1) {
                ChatRoomModel1 *model = [[ChatRoomModel1 alloc] initWithDictionary:dic1 error:nil];
                [self.dataArray addObject:model];
            }
            if ([MyTool JudgeIsEmpty:arr1]) {
                UILabel *label1 = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, self.view.width, 80)];
                label1.text = @"该房间不存在";
                label1.font  =[MyTool FONT:15];
                label1.textColor = [UIColor lightGrayColor];
                label1.textAlignment = NSTextAlignmentCenter;
                self.tableView.tableHeaderView = label1;
            }else{
                self.tableView.tableHeaderView = nil;
            }
            [self.tableView reloadData];
                      
        }else{
            [MBProgressHUD showError:message];
        }
    } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
        [self hideHud];
        [MBProgressHUD showError:@"连接超时"];
    }];
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    if (textField == self.textField) {
        if([MyTool JudgeIsEmpty:self.textField.text]){
            [MBProgressHUD showError:@"请输入房间号"];
        }else if (![MyTool isAllNumber:self.textField.text]){
            [MBProgressHUD showError:@"请输入正确格式房间号"];
        }else{
            [self.dataArray removeAllObjects];
           [self.textField resignFirstResponder];
            [self loadData];
        }
    }else{
        [self.tf1 resignFirstResponder];
    }
       return YES;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return [self.dataArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString *CellIdentifier = @"RoomCell";
    RoomListCell *cell = (RoomListCell *)[tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    
    if (cell == nil) {
        cell = [[RoomListCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    ChatRoomModel1 *model = [self.dataArray objectAtIndex:indexPath.row];
    cell.label1.text = model.name;
    if (![MyTool JudgeIsEmpty:model.roomPwd]) {
        cell.suoImg.image = [UIImage imageNamed:@"icon-7"];
    }
    cell.label2.text = [NSString stringWithFormat:@"%@%@/%@个包",model.money,moneyStr_normal,model.bagAmount];
    NSURL *iconUrl = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@",URLIconString,model.head]];
    [cell.icon sd_setImageWithURL:iconUrl placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
    cell.icon.layer.cornerRadius = 5;
    cell.icon.layer.masksToBounds = YES;
    NSString *username = [MyTool GetInfoWith:@"username"];
    if ([username isEqualToString:model.loginName]) {
        cell.label1.textColor = [UIColor redColor];
    }else{
        cell.label1.textColor = [UIColor blackColor];
    }

    return cell;
}

#pragma mark - Table view delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 70;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [self.view endEditing:YES];
     __weak typeof(self) weakself = self;
    NSString *username = [MyTool GetInfoWith:@"username"];
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    ChatRoomModel1 *model = [self.dataArray objectAtIndex:indexPath.row];
    if ( ![MyTool JudgeIsEmpty:model.roomPwd] && ![username isEqualToString:model.loginName]) {
        self.index = indexPath.row;
        [self.view addSubview:self.blackView];
        [self.view addSubview:self.pdView];
    }else{
        
        
        if([model.loginName isEqualToString:username]){
            ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.Id conversationType:EMConversationTypeGroupChat];
            chatVC.roomMasterName = model.loginName;
            chatVC.titleName = model.name;
            chatVC.roomId = model.Id;
            chatVC.addTime = model.addTime;
            chatVC.notices = model.notice;
            chatVC.roomType = model.type;
            [self.navigationController pushViewController:chatVC animated:YES];
        }else{
            
            NSString *str = [MyTool GetInfoWith:model.Id];
            if (![MyTool JudgeIsEmpty:str]) {
                ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.Id conversationType:EMConversationTypeGroupChat];
                weakself.roomId = model.Id;
                chatVC.titleName = model.name;
                chatVC.roomId =weakself.roomId;
                chatVC.roomMasterName = model.loginName;
                chatVC.addTime = model.addTime;
                chatVC.notices = model.notice;
                chatVC.roomNum = model.roomNum;
                chatVC.roomHeadUrl = model.head;
                chatVC.roomType = model.type;
                chatVC.roomName = model.name;
                chatVC.bagAcount = model.bagAmount;
                chatVC.bagMoney = [NSString stringWithFormat:@"%.2f",[model.money floatValue]];
                chatVC.num = model.punishmentRank;
                chatVC.puishMoney = model.punishmentMoney;
                chatVC.multiple = model.multiple;
                chatVC.surplusTime = model.surplusTime;
                chatVC.time = model.surplusTime;
                chatVC.roomPd = model.roomPwd;
                [weakself.navigationController pushViewController:chatVC animated:YES];
                [MyTool SetInfoWith:model.Id AndValue:model.Id];
                
                
            }else{
                
                [KVNProgress showWithStatus:@"正在加入房间"];
                
//                NSString *username = [MyTool GetInfoWith:@"username"];
//                [MyAPI AppJoinRoomWithRoomId:model.Id WithName:username WithType:model.type WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
//                    [KVNProgress dismiss];
//                    NSDictionary *dic = (NSDictionary *)json;
//                    NSString *result = dic[@"status"];
//                    NSString *message = dic[@"info"];
//                    if ([result boolValue] == YES){
//                        ChatViewController2 *chatVC = [[ChatViewController2 alloc]initWithConversationChatter:model.Id conversationType:EMConversationTypeGroupChat];
//                        weakself.roomId = model.Id;
//                        chatVC.titleName = model.name;
//                        chatVC.roomId =weakself.roomId;
//                        chatVC.roomMasterName = model.loginName;
//                        chatVC.addTime = model.addTime;
//                        chatVC.notices = model.notice;
//                        chatVC.roomNum = model.roomNum;
//                        chatVC.roomHeadUrl = model.head;
//                        chatVC.roomType = model.type;
//                        chatVC.roomName = model.name;
//                        chatVC.bagAcount = model.bagAmount;
//                        chatVC.bagMoney = model.money;
//                        chatVC.num = model.punishmentRank;
//                        chatVC.puishMoney = model.punishmentMoney;
//                        chatVC.multiple = model.multiple;
//                        chatVC.surplusTime = model.surplusTime;
//                        chatVC.time = model.surplusTime;
//                        chatVC.roomPd = model.roomPwd;
//                        [weakself.navigationController pushViewController:chatVC animated:YES];
//                        [MyTool SetInfoWith:model.Id AndValue:model.Id];
//
//
//                    }else{
//                        if(![message isEqualToString:@"用户已经在房间了，无需再次加入"]){
//
//                            [MBProgressHUD showError:message];
//                        }
//
//                    }
//                } WithFailure:^(NSURLSessionDataTask *data, NSError *error) {
//
//                    [KVNProgress dismiss];
//                    [MBProgressHUD showError:@"连接超时"];
//                }];
            }
        }
    }

}


@end
