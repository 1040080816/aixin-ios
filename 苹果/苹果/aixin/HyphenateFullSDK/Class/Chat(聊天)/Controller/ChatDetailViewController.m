//
//  ChatDetailViewController.m
//  hongbao
//
//  Created by admin on 2019/3/16.
//  Copyright © 2019 luoping. All rights reserved.
//

#import "ChatDetailViewController.h"
#import "ContactView.h"
#import "ExitCell.h"
#import "AddFViewController.h"
#import "DeleteViewController.h"
#import "MyAPI.h"
#import "RoomViewController.h"
#import "ShareView.h"
#import <UMShare/UMShare.h>
#import <UShareUI/UShareUI.h>

#import "RoomHeadTableViewCell.h"
#import "EQViewController.h"
#import "UserProfileViewController.h"
#import "UserProfileManager.h"
#import "RoomViewController.h"
#import "GroupSettingViewController.h"

#import "SolitaireViewController.h"
#import "ZCZCreateCLHomeController.h"
#import "ZCZCreateJLHomeController.h"

#import "ZCZHomeListModel.h"

#import "ZCZShareModel.h"

#import <SDWebImage/UIImageView+WebCache.h>

#pragma mark - 群二维码

@interface CWGroupQRCodeVC : UIViewController
@property (nonatomic, copy) NSString *roomName;
@property (nonatomic, copy) NSString *roomNumber;
@property (nonatomic, copy) NSString *roomAvatar;
@property (nonatomic, copy) NSString *roomChatId;
@property (nonatomic, copy) NSString *roomPassword;
@property (nonatomic, assign) NSInteger roomType;
@end

@implementation CWGroupQRCodeVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"群二维码";
    self.view.backgroundColor = DH_Color_UIColorFromRGB(0xF7F7F7);

    CGFloat cardX = 20.0f;
    CGFloat cardW = self.view.bounds.size.width - cardX * 2.0f;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(cardX, 24.0f, cardW, 0)];
    card.backgroundColor = [UIColor whiteColor];
    card.layer.cornerRadius = 10.0f;
    card.layer.masksToBounds = YES;
    [self.view addSubview:card];

    UIImageView *avatar = [[UIImageView alloc] initWithFrame:CGRectMake(16.0f, 18.0f, 56.0f, 56.0f)];
    avatar.backgroundColor = DH_Color_UIColorFromRGB(0xF0F0F0);
    avatar.layer.cornerRadius = 8.0f;
    avatar.layer.masksToBounds = YES;
    avatar.contentMode = UIViewContentModeScaleAspectFill;
    if (self.roomAvatar.length > 0) {
        [avatar sd_setImageWithURL:[NSURL URLWithString:self.roomAvatar] placeholderImage:[UIImage imageNamed:@"em_groups_icon"]];
    } else {
        avatar.image = [UIImage imageNamed:@"em_groups_icon"];
    }
    [card addSubview:avatar];

    CGFloat textX = CGRectGetMaxX(avatar.frame) + 12.0f;
    CGFloat textW = cardW - textX - 16.0f;

    UILabel *nameLabel = [[UILabel alloc] initWithFrame:CGRectMake(textX, 26.0f, textW, 22.0f)];
    nameLabel.font = [UIFont boldSystemFontOfSize:17.0f];
    nameLabel.textColor = DH_UIColorFromRGB(0x333333);
    nameLabel.text = self.roomName.length > 0 ? self.roomName : @"房间";
    nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [card addSubview:nameLabel];

    UILabel *numberLabel = [[UILabel alloc] initWithFrame:CGRectMake(textX, CGRectGetMaxY(nameLabel.frame) + 4.0f, textW, 18.0f)];
    numberLabel.font = [UIFont systemFontOfSize:13.0f];
    numberLabel.textColor = DH_UIColorFromRGB(0x999999);
    numberLabel.text = [NSString stringWithFormat:@"房间号：%@", self.roomNumber.length > 0 ? self.roomNumber : @"--"];
    numberLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [card addSubview:numberLabel];

    CGFloat qrSize = MIN(cardW - 96.0f, 220.0f);
    UIImageView *qrView = [[UIImageView alloc] initWithFrame:CGRectMake((cardW - qrSize) / 2.0f, CGRectGetMaxY(avatar.frame) + 26.0f, qrSize, qrSize)];
    qrView.backgroundColor = [UIColor whiteColor];
    [card addSubview:qrView];

    NSString *json = [MyTool dictionaryToJson:@{@"type": @"room",
                                                @"roomName": self.roomName ?: @"",
                                                @"roomNumber": self.roomNumber ?: @"",
                                                @"chatId": self.roomChatId ?: @"",
                                                @"password": self.roomPassword ?: @"",
                                                @"roomType": [NSString stringWithFormat:@"%ld", (long)self.roomType]}];
    NSString *payload = [DH_EncryptAndDecrypt encryptWithContent:json key:AppAesKey];
    qrView.image = [self cw_qrImageWithSize:qrSize content:payload];

    UILabel *hintLabel = [[UILabel alloc] initWithFrame:CGRectMake(16.0f, CGRectGetMaxY(qrView.frame) + 14.0f, cardW - 32.0f, 18.0f)];
    hintLabel.font = [UIFont systemFontOfSize:12.0f];
    hintLabel.textColor = DH_UIColorFromRGB(0x999999);
    hintLabel.textAlignment = NSTextAlignmentCenter;
    hintLabel.text = @"扫一扫上面的二维码，加入房间";
    [card addSubview:hintLabel];

    UILabel *tipLabel = [[UILabel alloc] initWithFrame:CGRectMake(16.0f, CGRectGetMaxY(hintLabel.frame) + 10.0f, cardW - 32.0f, 18.0f)];
    tipLabel.font = [UIFont systemFontOfSize:12.0f];
    tipLabel.textColor = DH_UIColorFromRGB(0xBBBBBB);
    tipLabel.textAlignment = NSTextAlignmentCenter;
    tipLabel.text = @"该二维码仅用于加入本房间";
    [card addSubview:tipLabel];

    CGRect frame = card.frame;
    frame.size.height = CGRectGetMaxY(tipLabel.frame) + 22.0f;
    card.frame = frame;
}

- (UIImage *)cw_qrImageWithSize:(CGFloat)size content:(NSString *)content
{
    if (content.length == 0 || size <= 0) {
        return nil;
    }
    NSData *data = [content dataUsingEncoding:NSUTF8StringEncoding];
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    [filter setDefaults];
    [filter setValue:data forKey:@"inputMessage"];
    CIImage *outputImage = filter.outputImage;
    if (!outputImage) {
        return nil;
    }
    CGRect extent = CGRectIntegral(outputImage.extent);
    CGFloat scale = MIN(size / CGRectGetWidth(extent), size / CGRectGetHeight(extent));
    size_t width = CGRectGetWidth(extent) * scale;
    size_t height = CGRectGetHeight(extent) * scale;
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(nil, width, height, 8, 0, colorSpace, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:outputImage fromRect:extent];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, extent, bitmapImage);
    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    CGContextRelease(bitmapRef);
    CGColorSpaceRelease(colorSpace);
    CGImageRelease(bitmapImage);
    UIImage *image = [UIImage imageWithCGImage:scaledImage];
    CGImageRelease(scaledImage);
    return image;
}

@end

@interface ChatDetailViewController ()<UITableViewDelegate,UITableViewDataSource,EMGroupManagerDelegate,EMChatroomManagerDelegate>
{
    UITableView* _tabView;
    
    NSMutableArray* _dataArr;
    
    NSArray* _listArr;
    
    UIScrollView* _scrollView;
    
    EMChatroom *_group;
}

@property (nonatomic,assign)int kColOfRow;
@property (nonatomic,assign)int kContactSize;
@property (nonatomic,strong) ZCZHomeListModel *homeListModel;

@end

@implementation ChatDetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title=self.text;
    
    self.view.backgroundColor = DH_UIColorFromRGB(0xF5F5F5);
    
    EMError *error = nil;
    
    _group=[[EMClient sharedClient].roomManager getChatroomSpecificationFromServerWithId:self.groupId error:nil];
    
    _homeListModel = [ZCZHomeListModel mj_objectWithKeyValues:[MyTool getHomeMsgFromHomeId:self.groupId]];
    
    _listArr=[NSArray array];
    _dataArr=@[@[@"群聊名称",@"群二维码",@"群公告"],@[@"聊天小程序"],@[@"查找聊天记录",@"聊天文件"],@[@"消息免打扰",@"置顶聊天",@"保存到通讯录"],@[@"设置当前聊天背景"],@[@"清空聊天记录"],@[@"投诉"]];
    
    [self createTabView];
    
    [self getListUser];
    
    // Do any additional setup after loading the view.
}

-   (void)getListUser
{
    NSDictionary* param=@{@"roomId":self.roomId,@"pageNum":@"1",@"pageSize":@"100"};
    
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/roomUser/list",mainUrl_Base] Param:param Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
        NSDictionary* dic=error;
        
        if ([dic[@"code"] integerValue]==200) {
            _listArr=dic[@"data"][@"list"];
            
            [self reloadScview];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
}

-   (void)reloadScview
{
    if ([UIScreen mainScreen].bounds.size.height<= 568.000000) {
        self.kColOfRow  = 4;
    }else{
        self.kColOfRow  = 5;
    }
    self.kContactSize  = (self.view.width -20 )/ self.kColOfRow;
    NSString *usernameId = self.userModel.userid;
    [_scrollView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    int tmp = ([_listArr count] + 1) % self.kColOfRow;
    int row = (int)([_listArr count] + 1) / self.kColOfRow;
    if (![self.homeListModel.userId isEqualToString:self.userModel.userid]) {
        tmp = ([_listArr count]) % self.kColOfRow;
        row = (int)([_listArr count]) / self.kColOfRow;
    }
    
    row += tmp == 0 ? 0 : 1;
    _scrollView.tag = row;
    _scrollView.frame = CGRectMake(10, 0, _tabView.frame.size.width - 20, row * self.kContactSize+10);
    
    _scrollView.contentSize = CGSizeMake(_scrollView.frame.size.width, row * self.kContactSize+10);
//    self.showAddButton = showAddButton;
    int i = 0;
    int j = 0;
    BOOL isEnd = NO;
    for (i = 0; i < row; i++) {
        for (j = 0; j < self.kColOfRow; j++) {
            NSInteger index = i * self.kColOfRow + j;
            if (index < [_listArr count]) {
                NSDictionary *dict = [_listArr objectAtIndex:index];
                ContactView *contactView = [[ContactView alloc] initWithFrame:CGRectMake(j * self.kContactSize, i * self.kContactSize, self.kContactSize, self.kContactSize)];
                contactView.tag =  i * self.kColOfRow + j;
                contactView.index = i * self.kColOfRow + j;
                
                contactView.label1.text = dict[@"nickName"];
                [contactView.imageView sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(dict[@"headImg"])] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
                [_scrollView addSubview:contactView];
            }
        }
        if (isEnd) {
            break;
        }
    }
    
    [_tabView reloadData];
}

-   (void)createTabView
{
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight)];
    _tabView.backgroundColor=[UIColor clearColor];
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
    
    _scrollView=[[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 0)];
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return _dataArr.count+2;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section==1||section==4) {
        return 3;
    }
    else if (section==3)
    {
        return 2;
    }
    return 1;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section==0) {
        return _scrollView.frame.size.height;
    }
    return 50;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 10;
}

-   (UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView* vv=[[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 10)];
    vv.backgroundColor=[UIColor clearColor];
    return vv;
}

-   (UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* strID=@"cellID";
    
    UITableViewCell* cell=[tableView dequeueReusableCellWithIdentifier:nil];
    if (cell==nil) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:strID];
    }
    cell.selectionStyle=NO;
    
    if (indexPath.section==0) {
        [cell.contentView addSubview:_scrollView];
    }
    else if (indexPath.section!=8)
    {
        cell.textLabel.text=_dataArr[indexPath.section-1][indexPath.row];
        cell.textLabel.textColor=RGBA(70, 70, 70, 1);
        
        cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
        
        if (indexPath.section==1) {
            if (indexPath.row==0) {
                UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 0, SCREEN_WIDTH/2-55, 50)];
                label.textAlignment=NSTextAlignmentRight;
                label.text=self.homeListModel.name;
                label.textColor=[UIColor grayColor];
                label.font=[UIFont systemFontOfSize:14.0f];
                label.lineBreakMode=NSLineBreakByTruncatingTail;
                label.numberOfLines=1;
                [cell.contentView addSubview:label];
            }
            else if (indexPath.row==1)
            {
                UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-55, cell.frame.size.height/2-10, 20, 20)];
                iView.image=[UIImage imageNamed:@"erweima"];
                [cell.contentView addSubview:iView];
            }
        }
        if (indexPath.section==4) {
            cell.accessoryType=UITableViewCellAccessoryNone;
            
            UISwitch* swich=[[UISwitch alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-15-51, 12, 0, 0)];
            swich.on = NO;
//            if (indexPath.row==0) {
//                if (_group.isBlocked) {
//                    swich.on = YES;
//                }else{
//                    swich.on = NO;
//                }
//            }
            swich.onTintColor=DH_Color_UIColorFromRGB(0xf13d27);
            [swich addTarget:self action:@selector(valueChanged:) forControlEvents:(UIControlEventValueChanged)];
            [cell.contentView addSubview:swich];
        }
    }
    else
    {
        cell.textLabel.text=@"退出群聊";
        cell.textLabel.textColor=RGBA(70, 70, 70, 1);
        cell.textLabel.textAlignment=NSTextAlignmentCenter;
    }
    
    return cell;
}

-   (void)valueChanged:(UISwitch*)swich
{
    __weak typeof(self) weakSelf = self;
//    [self showHudInView:self.view hint:NSLocalizedString(@"group.setting.save", @"set properties")];
    if (swich.on) {
        
//        [[EMClient sharedClient].groupManager blockGroup:self.groupId completion:^(EMGroup *aGroup, EMError *aError) {
//            [weakSelf hideHud];
//            if (aError) {
//                [weakSelf showHint:NSLocalizedString(@"group.setting.fail", @"set failure")];
//            } else {
//                [weakSelf showHint:NSLocalizedString(@"group.setting.success", @"set success")];
//                [[NSUserDefaults standardUserDefaults] setObject:@"1" forKey:self.groupId];
//            }
//        }];
    }
    else
    {
//        [[EMClient sharedClient].groupManager unblockGroup:self.groupId completion:^(EMGroup *aGroup, EMError *aError) {
//            [weakSelf hideHud];
//            if (aError) {
//                [weakSelf showHint:NSLocalizedString(@"group.setting.fail", @"set failure")];
//            } else {
//                [weakSelf showHint:NSLocalizedString(@"group.setting.success", @"set success")];
//                [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:self.groupId];
//            }
//        }];
    }
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 1 && indexPath.row == 1) {
        [self cw_openGroupQRCode];
        return;
    }
    if (indexPath.section==8) {
        
        [self showHudInView:self.view hint:@"正在退出房间"];
        [MyAPI AppDelCustomerWithRoomId:self.groupId  WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
            
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:json];
            if (retmodel.retSuccess) {
                [self.navigationController popToRootViewControllerAnimated:NO];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } WithFailure:^(NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"退出房间失败"];
        }];
    }
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/


#pragma mark - 群二维码

- (void)cw_openGroupQRCode
{
    CWGroupQRCodeVC *vc = [[CWGroupQRCodeVC alloc] init];
    NSString *name = self.homeListModel.name;
    if ([MyTool JudgeIsEmpty:name]) {
        name = self.text;
    }
    vc.roomName = name;
    NSString *number = self.homeListModel.roomNumber;
    if ([MyTool JudgeIsEmpty:number]) {
        number = self.homeListModel.id;
    }
    vc.roomNumber = number;
    if (![MyTool JudgeIsEmpty:self.homeListModel.roomUrl]) {
        vc.roomAvatar = main_ImageURLWithDetail(self.homeListModel.roomUrl);
    } else if (![MyTool JudgeIsEmpty:self.homeListModel.roomImg]) {
        vc.roomAvatar = main_ImageURLWithDetail(self.homeListModel.roomImg);
    }
    vc.roomChatId = self.groupId;
    vc.roomPassword = self.homeListModel.password;
    vc.roomType = [self.homeListModel.type integerValue];
    [self.navigationController pushViewController:vc animated:YES];
}

@end
