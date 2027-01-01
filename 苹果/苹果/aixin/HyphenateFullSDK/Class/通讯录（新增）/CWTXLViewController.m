//
//  CWTXLViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/18.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWTXLViewController.h"
#import "CWTransferViewController.h"
#import "CWTXLCell.h"
#import "ChatViewController.h"
#import "MyAPI.h"
#import "ChineseString.h"
#import "pinyin.h"
#import "CWKEFUViewController.h"
#import "ApplyViewController.h"

@interface CWTXLViewController ()<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate>
{
    NSMutableArray* _sectionHeadsKeys;
    
    NSMutableArray* _sortedArrForArrays;
    
    NSMutableArray* _titleArr;
    
    NSMutableArray* _imageArr;
    
    NSMutableArray* _nameArr;
}
@property (nonatomic,strong) UITableView* tabView;
@property (nonatomic,strong) NSMutableArray* dataArr;
@property (nonatomic,assign) NSInteger currentPage;
@property (nonatomic,strong) UITextField* searchBar;
@property (nonatomic,assign) NSTimeInterval lastFriendLoadTime;

@end

@implementation CWTXLViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    _sortedArrForArrays=[NSMutableArray array];
    
    _sectionHeadsKeys=[NSMutableArray array];
    
    _dataArr=[NSMutableArray array];
    
    _nameArr=[NSMutableArray array];
    
    _titleArr=[NSMutableArray arrayWithObjects:@"申请与通知",@"我的上级",@"群主",@"人工充值客服",@"游戏问题客服",nil];
    
    _imageArr=[NSMutableArray arrayWithObjects:@"tongxunl",@"wodeshangji",@"qunzhu",@"rengongcz",@"youxiwenti",nil];
        
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    [self createView];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(getFriendData) name:@"userInfo" object:nil];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];
    if (self.lastFriendLoadTime == 0 || now - self.lastFriendLoadTime >= 5) {
        [self getFriendData];
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    [_searchBar resignFirstResponder];
}

-   (void)getFriendData{
    
    self.lastFriendLoadTime = [[NSDate date] timeIntervalSince1970];
    
    [_dataArr removeAllObjects];
    [_nameArr removeAllObjects];
    [_sortedArrForArrays removeAllObjects];
    [_sectionHeadsKeys removeAllObjects];
    
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/userfriendship/list",mainUrl_Base] Param:nil Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
        NSDictionary* dic=error;
        
        if ([dic[@"code"] integerValue]==200) {
            NSArray* array=dic[@"data"];
            for (NSDictionary* dict in array) {
                if (![MyTool isObjectNULL:dict]) {
                    [_dataArr addObject:dict];
                    [_nameArr addObject:dict[@"nickName"]];
                    
                    ZCZPeopleHXModel *peopleModel = [ZCZPeopleHXModel new];
                    peopleModel.avatarUrl = main_ImageURLWithDetail(dict[@"headImg"]);
                    peopleModel.userid = [NSString stringWithFormat:@"%@-aixin",dict[@"id"]];
                    peopleModel.nickname = dict[@"nickName"];
                    peopleModel.phone = @"";
                    peopleModel.proxy = @"";
                    [MyTool savePeopleMsg:peopleModel AndHomeId:dict[@"id"]];
                }
            }
            
            if (_nameArr.count>0) {
                _sortedArrForArrays=[self getChineseStringArr:_nameArr];
            }
            [_tabView reloadData];
        }
        else
        {
            [self showHint:dic[@"message"]];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
}

- ( NSMutableArray *)getChineseStringArr:( NSMutableArray *)arrToSort
{
    
    // 创建一个临时的变动数组
    
    NSMutableArray *chineseStringsArray = [ NSMutableArray array ];
    
    
    
    for ( int i = 0 ; i < [arrToSort count ]; i++)
        
    {
        
        // 创建一个临时的数据模型对象
        
        ChineseString *chineseString=[[ ChineseString alloc ] init ];
        
        // 给模型赋值
        
        chineseString. string =[ NSString stringWithString :[arrToSort objectAtIndex :i]];
        
        
        
        if (chineseString. string == nil )
            
        {
            
            chineseString. string = @"" ;
            
        }
        
        
        
        if (![chineseString. string isEqualToString : @"" ])
            
        {
            
            //join( 链接 ) the pinYin (letter 字母 )  链接到首字母
            
            NSString *pinYinResult = [ NSString string ];
            
            NSString *letterregex =@"[a-z]*";
            
            NSString *letterregex2 =@"[A-Z]*";
            
            // 按照数据模型中 row 的个数循环
            for ( int j = 0 ;j < chineseString. string . length ; j++)
                
            {
                
                if ( [[NSPredicate predicateWithFormat:@"SELF MATCHES %@",letterregex2] evaluateWithObject:[chineseString.string substringToIndex:1]]) {
                    pinYinResult=[chineseString.string substringToIndex:1];
                }
                else if ([ [NSPredicate predicateWithFormat:@"SELF MATCHES %@",letterregex] evaluateWithObject:[chineseString.string substringToIndex:1]])
                {
                    pinYinResult=[[chineseString.string substringToIndex:1] uppercaseString];
                }
                else
                {
                    NSString *singlePinyinLetter = [[ NSString stringWithFormat : @"%c" ,
                                                     
                                                     pinyinFirstLetter ([chineseString. string characterAtIndex :j])] uppercaseString ];
                    
                    pinYinResult = [pinYinResult stringByAppendingString :singlePinyinLetter];
                }
                
            }
            
            chineseString. pinYin = pinYinResult;
            
        } else {
            
            chineseString. pinYin = @"" ;
            
        }
        
        [chineseStringsArray addObject :chineseString];
        
    }
    
    //sort( 排序 ) the ChineseStringArr by pinYin( 首字母 )
    
    NSArray *sortDescriptors = [ NSArray arrayWithObject :[ NSSortDescriptor sortDescriptorWithKey : @"pinYin" ascending : YES ]];
    
    [chineseStringsArray sortUsingDescriptors :sortDescriptors];
    
    NSMutableArray *arrayForArrays = [ NSMutableArray array ];
    
    BOOL checkValueAtIndex= NO ;  //flag to check
    
    NSMutableArray *TempArrForGrouping = nil ;
    
    for ( int index = 0 ; index < [chineseStringsArray count ]; index++)
        
    {
        
        ChineseString *chineseStr = ( ChineseString *)[chineseStringsArray objectAtIndex :index];
        
        NSMutableString *strchar= [ NSMutableString stringWithString :chineseStr. pinYin ];
        
        NSString *sr= [strchar substringToIndex : 1 ];
        
        
        
        //sr containing here the first character of each string  ( 这里包含的每个字符串的第一个字符 )
        
        NSLog ( @"%@" ,sr);
        
        
        
        //here I'm checking whether the character already in the selection header keys or not  ( 检查字符是否已经选择头键 )
        
        if (![ _sectionHeadsKeys containsObject :[sr uppercaseString ]])
            
        {
            
            [ _sectionHeadsKeys addObject :[sr uppercaseString ]];
            
            TempArrForGrouping = [[ NSMutableArray alloc ] initWithObjects:nil ];
            
            checkValueAtIndex = NO ;
            
        }
        
        if ([ _sectionHeadsKeys containsObject :[sr uppercaseString ]])
            
        {
            
            [TempArrForGrouping addObject :[chineseStringsArray objectAtIndex :index]];
            
            if (checkValueAtIndex == NO )
                
            {
                
                if (TempArrForGrouping!=nil) {
                    [arrayForArrays addObject :TempArrForGrouping];
                    
                    checkValueAtIndex = YES ;
                }
                
            }
            
        }
        
    }
    
    return arrayForArrays;
    
}

-(UISearchBar *)searchBar{
    if (!_searchBar) {
        _searchBar = [[UITextField alloc]initWithFrame:CGRectMake(15, 10, SCREEN_WIDTH-30, 40)];
        _searchBar.backgroundColor = [UIColor whiteColor];
        _searchBar.font = [MyTool FONT:15];
        _searchBar.layer.cornerRadius=3.0f;
        _searchBar.layer.masksToBounds=YES;
        _searchBar.textColor = DH_Color_UIColorFromRGB(0x333333);
        _searchBar.textAlignment = NSTextAlignmentLeft;
        _searchBar.placeholder = @"搜索";
        _searchBar.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索" attributes:@{NSForegroundColorAttributeName: DH_Color_UIColorFromRGB(0x999999)}];
        _searchBar.returnKeyType = UIReturnKeySearch;
        
        _searchBar.leftViewMode = UITextFieldViewModeAlways;
        UIImageView *loginImgV = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"sous"]];
        UIView *lv = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 40, 40)];
        loginImgV.center = lv.center;
        [lv addSubview:loginImgV];
        _searchBar.leftView = lv;
        _searchBar.delegate = self;
    }
    return _searchBar;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    NSLog(@"===textFieldShouldReturn");
//    if (textField.text.length == 0) {
//        [SVProgressHUD showInfoWithStatus:@"请输入手机号"];
//        return NO;
//    }
    [textField resignFirstResponder];
//    [self getFriendData];
    return YES;
}

-   (void)createView
{
    self.view.backgroundColor = DH_Color_UIColorFromRGB(0xf7f7f7);
    [self.view addSubview:self.searchBar];
    
    self.currentPage = 1;
    _tabView=[[UITableView alloc] initWithFrame:CGRectMake(0, 60, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight-SCREEN_TabBarHeight-60)];
    _tabView.backgroundColor=DH_Color_UIColorFromRGB(0xf7f7f7);
    _tabView.delegate=self;
    _tabView.dataSource=self;
    _tabView.showsVerticalScrollIndicator=NO;
    _tabView.tableFooterView=[[UIView alloc] init];
    [_tabView registerNib:[UINib nibWithNibName:@"CWTXLCell" bundle:nil] forCellReuseIdentifier:@"CWTXLCell"];
    _tabView.separatorColor = DH_UIColorFromRGB(0xededed);
    _tabView.separatorInset = UIEdgeInsetsMake(0, 60, 0, 0);
    if (@available(iOS 11.0, *)) {
        _tabView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tabView];
//    __weak typeof(self) weakSelf = self;
//    self.tabView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
//        [weakSelf getFriendData:1];
//    }];
//    self.tabView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
//        [weakSelf getFriendData:weakSelf.currentPage+1];
//    }];
//    [self.tabView.mj_header beginRefreshing];
}

-   (NSInteger)tableView:(UITableView *)tableView sectionForSectionIndexTitle:(NSString *)title atIndex:(NSInteger)index
{
    return index;
}

-   (NSArray *)sectionIndexTitlesForTableView:(UITableView *)tableView

{
    return _sectionHeadsKeys ;
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if (_sortedArrForArrays.count>0) {
        
        return [ _sortedArrForArrays count]+1;
    }
    return 1;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section==0) {
        return 4;
    }
    else
    {
        if (_sortedArrForArrays.count>0) {
            NSArray* array=[_sortedArrForArrays objectAtIndex :section-1];
            return array.count;
        }
    }
    return 0;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

-   (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if (section==0) {
        return 0.1;
    }
    return 30;
}

-   (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    if (section==0) {
        return nil;
    }
    else
    {
        UIView* headView=[[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 30)];
        headView.backgroundColor=RGBA(242, 242, 242, 1);
        
        UILabel* label=[[UILabel alloc] initWithFrame:CGRectMake(15, 0, SCREEN_WIDTH-30, 30)];
        if (_sectionHeadsKeys.count>0) {
            label.text=[_sectionHeadsKeys objectAtIndex :section-1];
        }
        label.textColor=[UIColor grayColor];
        [headView addSubview:label];
        
        return headView;
    }
    return 0;
}

-   (UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CWTXLCell * cell = [CWTXLCell cellShareInstnce:tableView with:indexPath];
    if (indexPath.section==0) {
        cell.titleLB.text = _titleArr[indexPath.row];
        cell.icon.image=[UIImage imageNamed:_imageArr[indexPath.row]];
    }
    else
    {
        if ([_sortedArrForArrays count ] > indexPath. section-1 )
            
        {
            
            NSArray *arr = [_sortedArrForArrays objectAtIndex :indexPath. section-1 ];
            
            if ([arr count ] > indexPath. row )
                
            {
                
                // 之后 , 将数组的元素取出 , 赋值给数据模型
                
                //            ChineseString *str = ( ChineseString *) [arr objectAtIndex :indexPath. row ];
                
                ChineseString* str=(ChineseString*)[arr objectAtIndex:indexPath.row];
                
                NSInteger index=[_nameArr indexOfObject:str.string];
                
                NSDictionary* dict=[_dataArr objectAtIndex:index];
                cell.titleLB.text = [NSString stringWithFormat:@"%@",dict[@"nickName"]];
                [cell.icon sd_setImageWithURL:[NSURL URLWithString:main_ImageURLWithDetail(dict[@"headImg"])] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
//                cell.icon.image=[UIImage imageNamed:@"defaoutUser"];
                
            }
            
            else {
                
                NSLog ( @"arr out of range" );
                
            }
            
        }
        
        else
            
        {
            
            NSLog ( @"sortedArrForArrays out of range" );
            
        }
    }
    return cell;
}

-   (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section==0) {
        if (indexPath.row==0) {
            ApplyViewController *vc = [ApplyViewController shareController];
            [self.navigationController pushViewController:vc animated:YES];
        }
        else if (indexPath.row==1) {
            CWKEFUViewController* kefu=[[CWKEFUViewController alloc] init];
            kefu.title=@"我的上级";
            [self.navigationController pushViewController:kefu animated:YES];
        }
        else if (indexPath.row==2)
        {
            CWKEFUViewController* kefu=[[CWKEFUViewController alloc] init];
            kefu.title=@"群主";
            [self.navigationController pushViewController:kefu animated:YES];
        }
        else if (indexPath.row==3)
        {
            CWKEFUViewController* kefu=[[CWKEFUViewController alloc] init];
            kefu.title=@"人工充值客服";
            [self.navigationController pushViewController:kefu animated:YES];
        }
        else
        {
            CWKEFUViewController* kefu=[[CWKEFUViewController alloc] init];
            kefu.title=@"游戏问题客服";
            [self.navigationController pushViewController:kefu animated:YES];
        }
    }
    else
    {
        [self.view endEditing:YES];
        
        if ([_sortedArrForArrays count ] > indexPath. section-1 )
        {
            NSArray *arr = [_sortedArrForArrays objectAtIndex :indexPath. section-1 ];
            if ([arr count ] > indexPath. row )
            {
                ChineseString* str=(ChineseString*)[arr objectAtIndex:indexPath.row];
                NSInteger index=[_nameArr indexOfObject:str.string];
                NSDictionary* dict=[_dataArr objectAtIndex:index];
                NSLog(@"dic=%@",dict);
                
                ChatViewController *chatController = [[ChatViewController alloc] initWithConversationChatter:[NSString stringWithFormat:@"%@-aixin",dict[@"id"]] conversationType:EMConversationTypeChat];
                chatController.nickName = dict[@"nickName"];
                chatController.titleName = [NSString stringWithFormat:@"%@",dict[@"id"]];
                [self.navigationController pushViewController:chatController animated:YES];
            }
        }
    }
}

#pragma mark - searchbar背景框颜色
- (UIImage*) GetImageWithColor:(UIColor*)color andHeight:(CGFloat)height{
    
        CGRect r= CGRectMake(0.0f, 0.0f, 1.0f, height);
    
        UIGraphicsBeginImageContext(r.size);
    
        CGContextRef context = UIGraphicsGetCurrentContext();
    
        CGContextSetFillColorWithColor(context, [color CGColor]);
    
        CGContextFillRect(context, r);
    
        UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    
        UIGraphicsEndImageContext();
    
        return img;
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
