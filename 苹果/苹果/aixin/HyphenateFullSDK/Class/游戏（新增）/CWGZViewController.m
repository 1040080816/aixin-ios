//
//  CWGZViewController.m
//  hongbao
//
//  Created by 陈伟 on 2018/12/21.
//  Copyright © 2018年 luoping. All rights reserved.
//

#import "CWGZViewController.h"
#import <WebKit/WebKit.h>

@interface CWGZViewController ()
{
    UIScrollView* _scView;
}
@end

@implementation CWGZViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor=DH_Color_UIColorFromRGB(0xF7F7F7);
    
    self.title=@"游戏规则";
    
    [self createView];
    
    // Do any additional setup after loading the view from its nib.
}

-   (void)createView
{
    
    WKWebView * vb = [[WKWebView alloc]init];
    vb.translatesAutoresizingMaskIntoConstraints = NO;
    vb.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:vb];
    [vb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    [MyBaseAPI POST_RAW:[NSString stringWithFormat:@"%@/groupPlay/list",mainUrl_Base] Param:nil Result:^(id  _Nullable responseObject, NSError * _Nonnull error) {
        NSDictionary* dict=error;
        if ([dict[@"code"] integerValue]==200) {
            NSArray *list = [dict[@"data"] isKindOfClass:[NSArray class]] ? dict[@"data"] : @[];
            NSMutableString *body = [NSMutableString string];
            for (NSDictionary *item in list) {
                if (![item isKindOfClass:[NSDictionary class]]) {
                    continue;
                }
                NSString *name = [NSString stringWithFormat:@"%@", item[@"name"] ?: @""];
                NSString *img = [NSString stringWithFormat:@"%@", item[@"imgUrl"] ?: @""];
                NSString *link = [NSString stringWithFormat:@"%@", item[@"linkUrl"] ?: @""];
                if (img.length == 0 || [img isEqualToString:@"(null)"]) {
                    continue;
                }
                if (name.length > 0 && ![name isEqualToString:@"(null)"]) {
                    [body appendFormat:@"<h3>%@</h3>", name];
                }
                if (link.length > 0 && ![link isEqualToString:@"(null)"]) {
                    [body appendFormat:@"<a href='%@'><img src='%@' /></a>", link, img];
                } else {
                    [body appendFormat:@"<img src='%@' />", img];
                }
            }
            if (body.length == 0) {
                [SVProgressHUD showInfoWithStatus:@"暂无玩法规则"];
                return;
            }
            NSString *htmls = [NSString stringWithFormat:@"<html> \n"
                               "<head> \n"
                               "<meta name=\"viewport\" content=\"initial-scale=1.0, maximum-scale=1.0, user-scalable=no\" /> \n"
                               "<style type=\"text/css\"> \n"
                               "body {font-size:14px; margin:0; padding:0 10px;}\n"
                               "h3 {font-size:16px; margin:14px 0 8px;}\n"
                               "img {margin-bottom:12px;}\n"
                               "</style> \n"
                               "</head> \n"
                               "<body>"
                               "<script type='text/javascript'>"
                               "window.onload = function(){\n"
                               "var $img = document.getElementsByTagName('img');\n"
                               "for(var p in  $img){\n"
                               " $img[p].style.width = '100%%';\n"
                               "$img[p].style.height ='auto'\n"
                               "}\n"
                               "}</script>%@</body>"
                               "</html>", body];
            vb.scrollView.showsVerticalScrollIndicator = NO;
            vb.scrollView.showsHorizontalScrollIndicator = NO;
            [vb loadHTMLString:htmls baseURL:nil];
        }
    } FailureBlock:^(NSError * _Nonnull error) {
        
    }];
    
//    _scView=[[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT-SCREEN_NavigationBarHeight)];
//    _scView.backgroundColor=[UIColor clearColor];
//    _scView.showsVerticalScrollIndicator=NO;
//    _scView.showsHorizontalScrollIndicator=NO;
//    _scView.bounces=NO;
//    if (@available(iOS 11.0, *)){
//        _scView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
//    }else {
//        self.automaticallyAdjustsScrollViewInsets = NO;
//    }
//    [self.view addSubview:_scView];
//
//    UIImageView* iView=[[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 0)];
//
//    if (self.type==10) {
//        iView.frame=CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH/375*793);
//        iView.image=[UIImage imageNamed:@"画板 3"];
//        _scView.contentSize=CGSizeMake(SCREEN_WIDTH, SCREEN_WIDTH/375*793);
//    }
//    else
//    {
//        iView.frame=CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH/375*667);
//        iView.image=[UIImage imageNamed:@"364"];
//        _scView.contentSize=CGSizeMake(SCREEN_WIDTH, SCREEN_WIDTH/375*667);
//    }
//    [_scView addSubview:iView];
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
