//
//  InfoSetViewController.m
//  RedPackage
//
//  Created by luoping on 2017/1/20.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "InfoSetViewController.h"
#import "NavView.h"
#import "ZCZFirDerailMRModel.h"
#import "UIView+Util.h"
#import "InfoSetCell.h"
#import "InfoSet2Cell.h"
#import "HeadPortrait.h"
#import <MobileCoreServices/MobileCoreServices.h>
#import "MBProgressHUD+Add.h"
#import "NcknameViewController.h"
#import "PhoneNumController.h"
#import "ZCZSettingPayPsdController.h"
#import "ZCZChangePayPSDController.h"
#import "CWEWMViewController.h"
#import "MyAPI.h"
#import "InfoSet3Cell.h"
#import "PeoPleInfo.h"
#import <SDWebImage/SDImageCache.h>
#import <SDWebImage/SDWebImageManager.h>
#import "BackCell.h"
#import "PushNotificationViewController.h"
#import "InfoSet5Cell.h"
#import "ZCZAlipayCertificationController.h"
#import "AppDelegate.h"
#import "ZCZLoginViewController.h"
#import "DHRealNameVC.h"


@interface InfoSetViewController ()<UITableViewDelegate,UITableViewDataSource,UIImagePickerControllerDelegate,UINavigationControllerDelegate,UIPickerViewDataSource,UIPickerViewDelegate>
@property(nonatomic,strong)UITableView *tableView;
@property(nonatomic,strong)UIView *bgView;
@property(nonatomic,strong)UIView *bgView1;
@property (nonatomic,strong)HeadPortrait *hdView;
@property(nonatomic,strong)NSString *iconUrl;
@property(nonatomic,strong)UIImagePickerController* imagePicker;

@property (nonatomic,strong) NSArray *arr1;
@property (nonatomic,strong) UITextField *areaInputField;
@property (nonatomic,strong) UIPickerView *areaPicker;
@property (nonatomic,strong) NSArray *areaData;
@property (nonatomic,strong) NSString *selectedProvince;
@property (nonatomic,strong) NSString *selectedCity;
@end

@implementation InfoSetViewController
-(UITableView *)tableView{
    if (nil == _tableView){
         _arr1 = @[@"头像",@"昵称",@"爱信号",@"性别",@"地区",@"个性签名"];
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, SCREEN_HEIGHT) style:UITableViewStylePlain];
        _tableView.backgroundColor = DH_UIColorFromRGB(0xF7F7F7);
        _tableView.tableHeaderView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, CGFLOAT_MIN)];
        _tableView.tableFooterView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, CGFLOAT_MIN)];
        _tableView.separatorColor = DH_UIColorFromRGB(0xEDEDED);
        _tableView.separatorInset = UIEdgeInsetsMake(0, 20, 0, 20);
    }
    return _tableView;
}
-(HeadPortrait *)hdView{
    if (nil == _hdView){
        _hdView = [[HeadPortrait alloc]initWithFrame:CGRectMake(0, self.view.height, self.view.width, self.view.height*0.33)];
        _hdView.backgroundColor = [UIColor whiteColor];
        [_hdView createHeadPortraitWithfirstSEL:@selector(phoneChaneg:) WithVC:self];
        [self.view addSubview:_hdView];
    }
    return _hdView;
}

-   (void)phoneChaneg:(UIButton*)sender
{
    NSLog(@"%ld",sender.tag);
    if (sender.tag==100) {
        //相册
        _imagePicker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        [self presentViewController:_imagePicker animated:YES completion:nil];
        
        [self cancelView];
    }
    else if (sender.tag==101)
    {
        //照相机(判断是否有摄像头)
        if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
            _imagePicker.sourceType = UIImagePickerControllerSourceTypeCamera;
            [self presentViewController:_imagePicker animated:YES completion:nil];
        }else{
            [MBProgressHUD showMessage:@"该设备没有摄像头"];
        }
        
        [self cancelView];
    }
    else
    {
        [self.bgView removeFromSuperview];
        [self.bgView1 removeFromSuperview];
        [UIView animateWithDuration:0.2 animations:^{
            self.hdView.y = self.view.height;
            
        }];
    }
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self config];
    
    _imagePicker = [[UIImagePickerController alloc] init];
    _imagePicker.editing = YES;
    _imagePicker.allowsEditing = YES;
    _imagePicker.delegate = self;
}

-(void)config{
    self.view.backgroundColor  = [UIColor whiteColor];
    self.navigationItem.title = @"个人资料";
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerNib:[UINib nibWithNibName:@"InfoSet2Cell" bundle:nil] forCellReuseIdentifier:@"InfoSet2Cell"];
    [self.tableView registerNib:[UINib nibWithNibName:@"InfoSetCell" bundle:nil] forCellReuseIdentifier:@"InfoSetCell"];
    
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.tableView];
    
}

-   (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 2;
}

-   (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section==0) {
        return _arr1.count;
    }
    return 1;
}

-   (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section==0) {
        if (indexPath.row == 0) {
            InfoSetCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"InfoSetCell" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[InfoSetCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"InfoSetCell"];
            }
            cell.titlelabel.text = @"头像";
            [cell.headImage sd_setImageWithURL:[NSURL URLWithString:dAppManager.currentUser.avatarUrl] placeholderImage:[UIImage imageNamed:@"defaoutUser"]];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }else{
            InfoSet2Cell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"InfoSet2Cell" forIndexPath:indexPath];
            if(cell == nil){
                cell = [[InfoSet2Cell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"InfoSet2Cell"];
            }
            cell.titleLabel.text = _arr1[indexPath.row];
            if (indexPath.row == 1) {
                cell.detailLabel.text = [NSString stringWithFormat:@"%@",dAppManager.currentUser.nickName];
            }else if (indexPath.row == 2) {
                cell.detailLabel.text = [NSString stringWithFormat:@"%@",dAppManager.currentUser.phone];
            }else if (indexPath.row == 3) {
                cell.detailLabel.text = [self genderText];
            }else if (indexPath.row == 4) {
                cell.detailLabel.text = dAppManager.currentUser.area.length > 0 ? dAppManager.currentUser.area : @"未设置";
            }else if (indexPath.row == 5) {
                cell.detailLabel.text = dAppManager.currentUser.signature.length > 0 ? dAppManager.currentUser.signature : @"未设置";
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
    }
    else
    {
        InfoSet2Cell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"InfoSet2Cell" forIndexPath:indexPath];
        if(cell == nil){
            cell = [[InfoSet2Cell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"InfoSetCell"];
        }
        cell.titleLabel.text = @"我的二维码";
        cell.detailLabel.hidden=YES;
        
        UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH-55, cell.frame.size.height/2-10, 20, 20)];
        iView.image=[UIImage imageNamed:@"erweima"];
        [cell.contentView addSubview:iView];
        
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section==0) {
        if (indexPath.row == 0) {
            [self createGraView];
            [self createBtnView];
        }else if(indexPath.row == 1){
            [self.navigationController pushViewController:[NcknameViewController new] animated:YES];
        }else if(indexPath.row == 3){
            [self editGender];
        }else if(indexPath.row == 4){
            [self editArea];
        }else if(indexPath.row == 5){
            [self editSignature];
        }
    }
    else
    {
        [self.navigationController pushViewController:[CWEWMViewController new] animated:YES];
    }
}

- (NSString *)genderText
{
    NSNumber *sex = dAppManager.currentUser.sex;
    if (sex == nil) {
        return @"未设置";
    }
    NSInteger value = [sex integerValue];
    if (value == 0) {
        return @"男";
    }
    if (value == 1) {
        return @"女";
    }
    if (value == 2) {
        return @"保密";
    }
    return @"未设置";
}

- (void)editGender
{
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"选择性别" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray *titles = @[@"男", @"女", @"保密"];
    NSArray *values = @[@0, @1, @2];
    for (NSInteger i = 0; i < titles.count; i++) {
        [sheet addAction:[UIAlertAction actionWithTitle:titles[i] style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self updateProfile:@{@"sex": values[i]} message:@"性别已更新"];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)editArea
{
    NSString *current = dAppManager.currentUser.area ?: @"";
    NSArray *parts = [current componentsSeparatedByString:@" "];
    NSString *province = parts.count > 0 ? parts[0] : @"";
    NSString *city = parts.count > 1 ? parts[1] : @"";
    NSInteger provinceIndex = 0;
    for (NSInteger i = 0; i < self.areaData.count; i++) {
        NSDictionary *item = self.areaData[i];
        if ([item[@"province"] isEqualToString:province]) {
            provinceIndex = i;
            break;
        }
    }
    NSDictionary *item = self.areaData[provinceIndex];
    NSArray *cities = item[@"cities"];
    NSInteger cityIndex = 0;
    for (NSInteger i = 0; i < cities.count; i++) {
        if ([cities[i] isEqualToString:city]) {
            cityIndex = i;
            break;
        }
    }
    self.selectedProvince = item[@"province"];
    self.selectedCity = cities[cityIndex];
    self.areaInputField.text = current;
    [self.areaInputField becomeFirstResponder];
    [self.areaPicker selectRow:provinceIndex inComponent:0 animated:NO];
    [self.areaPicker reloadComponent:1];
    [self.areaPicker selectRow:cityIndex inComponent:1 animated:NO];
}

- (UITextField *)areaInputField {
    if (!_areaInputField) {
        _areaInputField = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, 1, 1)];
        _areaInputField.alpha = 0.01;
        _areaInputField.inputView = self.areaPicker;
        UIToolbar *toolbar = [[UIToolbar alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 44)];
        UIBarButtonItem *cancel = [[UIBarButtonItem alloc] initWithTitle:@"取消" style:UIBarButtonItemStylePlain target:self action:@selector(cancelAreaPicker)];
        UIBarButtonItem *flex = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
        UIBarButtonItem *save = [[UIBarButtonItem alloc] initWithTitle:@"保存" style:UIBarButtonItemStyleDone target:self action:@selector(saveAreaPicker)];
        toolbar.items = @[cancel, flex, save];
        _areaInputField.inputAccessoryView = toolbar;
        [self.view addSubview:_areaInputField];
    }
    return _areaInputField;
}

- (UIPickerView *)areaPicker {
    if (!_areaPicker) {
        _areaPicker = [[UIPickerView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 216)];
        _areaPicker.dataSource = self;
        _areaPicker.delegate = self;
    }
    return _areaPicker;
}

- (NSArray *)areaData {
    if (!_areaData) {
        _areaData = @[
            @{@"province":@"北京市",@"cities":@[@"北京市"]},
            @{@"province":@"天津市",@"cities":@[@"天津市"]},
            @{@"province":@"河北省",@"cities":@[@"石家庄市",@"唐山市",@"秦皇岛市",@"邯郸市",@"邢台市",@"保定市",@"张家口市",@"承德市",@"沧州市",@"廊坊市",@"衡水市"]},
            @{@"province":@"山西省",@"cities":@[@"太原市",@"大同市",@"阳泉市",@"长治市",@"晋城市",@"朔州市",@"晋中市",@"运城市",@"忻州市",@"临汾市",@"吕梁市"]},
            @{@"province":@"内蒙古自治区",@"cities":@[@"呼和浩特市",@"包头市",@"乌海市",@"赤峰市",@"通辽市",@"鄂尔多斯市",@"呼伦贝尔市",@"巴彦淖尔市",@"乌兰察布市",@"兴安盟",@"锡林郭勒盟",@"阿拉善盟"]},
            @{@"province":@"辽宁省",@"cities":@[@"沈阳市",@"大连市",@"鞍山市",@"抚顺市",@"本溪市",@"丹东市",@"锦州市",@"营口市",@"阜新市",@"辽阳市",@"盘锦市",@"铁岭市",@"朝阳市",@"葫芦岛市"]},
            @{@"province":@"吉林省",@"cities":@[@"长春市",@"吉林市",@"四平市",@"辽源市",@"通化市",@"白山市",@"松原市",@"白城市",@"延边朝鲜族自治州"]},
            @{@"province":@"黑龙江省",@"cities":@[@"哈尔滨市",@"齐齐哈尔市",@"鸡西市",@"鹤岗市",@"双鸭山市",@"大庆市",@"伊春市",@"佳木斯市",@"七台河市",@"牡丹江市",@"黑河市",@"绥化市",@"大兴安岭地区"]},
            @{@"province":@"上海市",@"cities":@[@"上海市"]},
            @{@"province":@"江苏省",@"cities":@[@"南京市",@"无锡市",@"徐州市",@"常州市",@"苏州市",@"南通市",@"连云港市",@"淮安市",@"盐城市",@"扬州市",@"镇江市",@"泰州市",@"宿迁市"]},
            @{@"province":@"浙江省",@"cities":@[@"杭州市",@"宁波市",@"温州市",@"嘉兴市",@"湖州市",@"绍兴市",@"金华市",@"衢州市",@"舟山市",@"台州市",@"丽水市"]},
            @{@"province":@"安徽省",@"cities":@[@"合肥市",@"芜湖市",@"蚌埠市",@"淮南市",@"马鞍山市",@"淮北市",@"铜陵市",@"安庆市",@"黄山市",@"滁州市",@"阜阳市",@"宿州市",@"六安市",@"亳州市",@"池州市",@"宣城市"]},
            @{@"province":@"福建省",@"cities":@[@"福州市",@"厦门市",@"莆田市",@"三明市",@"泉州市",@"漳州市",@"南平市",@"龙岩市",@"宁德市"]},
            @{@"province":@"江西省",@"cities":@[@"南昌市",@"景德镇市",@"萍乡市",@"九江市",@"新余市",@"鹰潭市",@"赣州市",@"吉安市",@"宜春市",@"抚州市",@"上饶市"]},
            @{@"province":@"山东省",@"cities":@[@"济南市",@"青岛市",@"淄博市",@"枣庄市",@"东营市",@"烟台市",@"潍坊市",@"济宁市",@"泰安市",@"威海市",@"日照市",@"临沂市",@"德州市",@"聊城市",@"滨州市",@"菏泽市"]},
            @{@"province":@"河南省",@"cities":@[@"郑州市",@"开封市",@"洛阳市",@"平顶山市",@"安阳市",@"鹤壁市",@"新乡市",@"焦作市",@"濮阳市",@"许昌市",@"漯河市",@"三门峡市",@"南阳市",@"商丘市",@"信阳市",@"周口市",@"驻马店市",@"济源市"]},
            @{@"province":@"湖北省",@"cities":@[@"武汉市",@"黄石市",@"十堰市",@"宜昌市",@"襄阳市",@"鄂州市",@"荆门市",@"孝感市",@"荆州市",@"黄冈市",@"咸宁市",@"随州市",@"恩施土家族苗族自治州",@"仙桃市",@"潜江市",@"天门市",@"神农架林区"]},
            @{@"province":@"湖南省",@"cities":@[@"长沙市",@"株洲市",@"湘潭市",@"衡阳市",@"邵阳市",@"岳阳市",@"常德市",@"张家界市",@"益阳市",@"郴州市",@"永州市",@"怀化市",@"娄底市",@"湘西土家族苗族自治州"]},
            @{@"province":@"广东省",@"cities":@[@"广州市",@"韶关市",@"深圳市",@"珠海市",@"汕头市",@"佛山市",@"江门市",@"湛江市",@"茂名市",@"肇庆市",@"惠州市",@"梅州市",@"汕尾市",@"河源市",@"阳江市",@"清远市",@"东莞市",@"中山市",@"潮州市",@"揭阳市",@"云浮市"]},
            @{@"province":@"广西壮族自治区",@"cities":@[@"南宁市",@"柳州市",@"桂林市",@"梧州市",@"北海市",@"防城港市",@"钦州市",@"贵港市",@"玉林市",@"百色市",@"贺州市",@"河池市",@"来宾市",@"崇左市"]},
            @{@"province":@"海南省",@"cities":@[@"海口市",@"三亚市",@"三沙市",@"儋州市",@"五指山市",@"琼海市",@"文昌市",@"万宁市",@"东方市",@"定安县",@"屯昌县",@"澄迈县",@"临高县",@"白沙黎族自治县",@"昌江黎族自治县",@"乐东黎族自治县",@"陵水黎族自治县",@"保亭黎族苗族自治县",@"琼中黎族苗族自治县"]},
            @{@"province":@"重庆市",@"cities":@[@"重庆市"]},
            @{@"province":@"四川省",@"cities":@[@"成都市",@"自贡市",@"攀枝花市",@"泸州市",@"德阳市",@"绵阳市",@"广元市",@"遂宁市",@"内江市",@"乐山市",@"南充市",@"眉山市",@"宜宾市",@"广安市",@"达州市",@"雅安市",@"巴中市",@"资阳市",@"阿坝藏族羌族自治州",@"甘孜藏族自治州",@"凉山彝族自治州"]},
            @{@"province":@"贵州省",@"cities":@[@"贵阳市",@"六盘水市",@"遵义市",@"安顺市",@"毕节市",@"铜仁市",@"黔西南布依族苗族自治州",@"黔东南苗族侗族自治州",@"黔南布依族苗族自治州"]},
            @{@"province":@"云南省",@"cities":@[@"昆明市",@"曲靖市",@"玉溪市",@"保山市",@"昭通市",@"丽江市",@"普洱市",@"临沧市",@"楚雄彝族自治州",@"红河哈尼族彝族自治州",@"文山壮族苗族自治州",@"西双版纳傣族自治州",@"大理白族自治州",@"德宏傣族景颇族自治州",@"怒江傈僳族自治州",@"迪庆藏族自治州"]},
            @{@"province":@"西藏自治区",@"cities":@[@"拉萨市",@"日喀则市",@"昌都市",@"林芝市",@"山南市",@"那曲市",@"阿里地区"]},
            @{@"province":@"陕西省",@"cities":@[@"西安市",@"铜川市",@"宝鸡市",@"咸阳市",@"渭南市",@"延安市",@"汉中市",@"榆林市",@"安康市",@"商洛市"]},
            @{@"province":@"甘肃省",@"cities":@[@"兰州市",@"嘉峪关市",@"金昌市",@"白银市",@"天水市",@"武威市",@"张掖市",@"平凉市",@"酒泉市",@"庆阳市",@"定西市",@"陇南市",@"临夏回族自治州",@"甘南藏族自治州"]},
            @{@"province":@"青海省",@"cities":@[@"西宁市",@"海东市",@"海北藏族自治州",@"黄南藏族自治州",@"海南藏族自治州",@"果洛藏族自治州",@"玉树藏族自治州",@"海西蒙古族藏族自治州"]},
            @{@"province":@"宁夏回族自治区",@"cities":@[@"银川市",@"石嘴山市",@"吴忠市",@"固原市",@"中卫市"]},
            @{@"province":@"新疆维吾尔自治区",@"cities":@[@"乌鲁木齐市",@"克拉玛依市",@"吐鲁番市",@"哈密市",@"昌吉回族自治州",@"博尔塔拉蒙古自治州",@"巴音郭楞蒙古自治州",@"阿克苏地区",@"克孜勒苏柯尔克孜自治州",@"喀什地区",@"和田地区",@"伊犁哈萨克自治州",@"塔城地区",@"阿勒泰地区",@"石河子市",@"阿拉尔市",@"图木舒克市",@"五家渠市",@"北屯市",@"铁门关市",@"双河市",@"可克达拉市",@"昆玉市",@"胡杨河市"]},
            @{@"province":@"台湾省",@"cities":@[@"台北市",@"新北市",@"桃园市",@"台中市",@"台南市",@"高雄市",@"基隆市",@"新竹市",@"嘉义市",@"新竹县",@"苗栗县",@"彰化县",@"南投县",@"云林县",@"嘉义县",@"屏东县",@"宜兰县",@"花莲县",@"台东县",@"澎湖县",@"金门县",@"连江县"]},
            @{@"province":@"香港特别行政区",@"cities":@[@"香港岛",@"九龙",@"新界"]},
            @{@"province":@"澳门特别行政区",@"cities":@[@"澳门半岛",@"氹仔",@"路环"]},
        ];
    }
    return _areaData;
}

- (void)cancelAreaPicker {
    [self.areaInputField resignFirstResponder];
}

- (void)saveAreaPicker {
    NSInteger provinceIndex = [self.areaPicker selectedRowInComponent:0];
    NSInteger cityIndex = [self.areaPicker selectedRowInComponent:1];
    if (provinceIndex < 0 || provinceIndex >= self.areaData.count) {
        return;
    }
    NSDictionary *item = self.areaData[provinceIndex];
    NSArray *cities = item[@"cities"];
    NSString *province = item[@"province"];
    NSString *city = cityIndex < cities.count ? cities[cityIndex] : @"";
    NSString *area = [province isEqualToString:city] ? province : [NSString stringWithFormat:@"%@ %@", province, city];
    [self.areaInputField resignFirstResponder];
    [self updateProfile:@{@"area": area} message:@"地区已更新"];
}

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 2;
}

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    if (component == 0) {
        return self.areaData.count;
    }
    NSInteger provinceIndex = [pickerView selectedRowInComponent:0];
    if (provinceIndex < 0 || provinceIndex >= self.areaData.count) {
        return 0;
    }
    NSDictionary *item = self.areaData[provinceIndex];
    NSArray *cities = item[@"cities"];
    return cities.count;
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component {
    if (component == 0) {
        return row < self.areaData.count ? self.areaData[row][@"province"] : @"";
    }
    NSInteger provinceIndex = [pickerView selectedRowInComponent:0];
    if (provinceIndex < 0 || provinceIndex >= self.areaData.count) {
        return @"";
    }
    NSDictionary *item = self.areaData[provinceIndex];
    NSArray *cities = item[@"cities"];
    return row < cities.count ? cities[row] : @"";
}

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
    if (component == 0) {
        if (row < self.areaData.count) {
            NSDictionary *item = self.areaData[row];
            self.selectedProvince = item[@"province"];
            NSArray *cities = item[@"cities"];
            self.selectedCity = cities.firstObject ?: @"";
        }
        [pickerView reloadComponent:1];
        [pickerView selectRow:0 inComponent:1 animated:NO];
    } else {
        NSInteger provinceIndex = [pickerView selectedRowInComponent:0];
        if (provinceIndex < self.areaData.count) {
            NSDictionary *item = self.areaData[provinceIndex];
            NSArray *cities = item[@"cities"];
            self.selectedCity = row < cities.count ? cities[row] : @"";
        }
    }
}

- (void)editSignature
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"修改个性签名" message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"请输入个性签名";
        textField.text = dAppManager.currentUser.signature;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"保存" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *signature = alert.textFields.firstObject.text ?: @"";
        [self updateProfile:@{@"signature": signature} message:@"个性签名已更新"];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)updateProfile:(NSDictionary *)params message:(NSString *)message
{
    [self showHudInView:self.view hint:@"正在保存..."];
    __weak typeof(self) weakSelf = self;
    [MyAPI AppUpdateProfileWithParams:params WithSuccessBlock:^(NSURLSessionDataTask *data, id json) {
        [weakSelf hideHud];
        DHResultModel *ret = [DHResultModel dh_setModelByData:json];
        if (ret.retSuccess) {
            if (params[@"sex"] != nil) {
                dAppManager.currentUser.sex = params[@"sex"];
            }
            if (params[@"area"] != nil) {
                dAppManager.currentUser.area = params[@"area"];
            }
            if (params[@"signature"] != nil) {
                dAppManager.currentUser.signature = params[@"signature"];
            }
            [dAppManager saveToUSERDEFAULT];
            [weakSelf.tableView reloadData];
            [SVProgressHUD showSuccessWithStatus:message];
        } else {
            [SVProgressHUD showInfoWithStatus:ret.retMsg];
        }
    } WithFailure:^(NSError *error) {
        [weakSelf hideHud];
        [SVProgressHUD showErrorWithStatus:@"保存失败，请稍后重试"];
    }];
}

-(void)cancelView{
    [self.bgView removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height;
        
    }];
}
-(void)createGraView{
    UIView *bgView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.width, self.view.height*0.67)];
    bgView.backgroundColor  =[UIColor blackColor];
    bgView.alpha = 0.5;
    self.bgView = bgView;
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(fingerTapped:)];
    [bgView addGestureRecognizer:singleTap];
    [self.view addSubview:bgView];
    UIView *bgView1 = [[UIView alloc]initWithFrame:CGRectMake(0, self.view.height*0.67, self.view.width, self.view.height*0.33)];
    bgView1.backgroundColor  =[UIColor whiteColor];
    self.bgView1 = bgView1;
    [self.view addSubview:bgView1];
}

//单机取消灰色页面
-(void)fingerTapped:(UITapGestureRecognizer *)gestureRecognizer{
    [gestureRecognizer.view removeFromSuperview];
    [self.bgView1 removeFromSuperview];
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height;
        
    }];
}

-(void)createBtnView{
    [self.view bringSubviewToFront:self.hdView];
    [UIView animateWithDuration:0.2 animations:^{
        self.hdView.y = self.view.height*0.67;
    }];
}
-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
    [self.tabBarController.tabBar setHidden:NO];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
//调用相册,相机
-(void)imagePickWithSourceType:(UIImagePickerControllerSourceType )type{
    if (![UIImagePickerController isSourceTypeAvailable:type]) {
        return;
    }
    UIImagePickerController *picker = [[UIImagePickerController alloc]init];
    picker.sourceType = type;
    picker.delegate = self;
    picker.allowsEditing = YES;
    [self presentViewController:picker animated:YES completion:nil];
}

-(void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info{
    if ([(NSString *)info[UIImagePickerControllerMediaType] isEqualToString:(NSString *)kUTTypeImage]){
        UIImage *image = (UIImage *)info[UIImagePickerControllerEditedImage];
        NSData *data = UIImageJPEGRepresentation(image, 0.5);

        __weak typeof(self) weakself = self;
        [MyBaseAPI POST_RAW_FILE:@"user/uploadAvatar" Param:nil ConstructingBodyWithBlock:^(id<AFMultipartFormData> formData) {
            if (data.length >0) {
                [formData appendPartWithFileData:data name:@"file" fileName:@"user_headimgurl.png" mimeType:@"image/png"];
            }
        } Success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
            DHResultModel * retmodel = [DHResultModel dh_setModelByData:responseObject];
            if (retmodel.retSuccess) {
                NSLog(@"===%@",responseObject);
                NSString *headUrl = [NSString stringWithFormat:@"%@",retmodel.retData];
                dAppManager.currentUser.avatarUrl = headUrl;
                [dAppManager saveToUSERDEFAULT];
                [weakself.tableView reloadData];
            }else{
                [SVProgressHUD showInfoWithStatus:retmodel.retMsg];
            }
        } Failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
            [SVProgressHUD showErrorWithStatus:@"修改失败"];
        }];
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
}

@end
