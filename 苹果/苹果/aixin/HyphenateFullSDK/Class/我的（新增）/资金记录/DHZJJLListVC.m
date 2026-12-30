//
//  DHZJJLListVC.m
//  hongbao
//
//  Created by Apple on 2019/1/26.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "DHZJJLListVC.h"

@interface DHZJJLListVC ()
<
UITableViewDelegate,
UITableViewDataSource
>
@property (nonatomic,strong) NSMutableArray*dataSource;

@property (nonatomic,assign) NSInteger pageIndex;
@end

@implementation DHZJJLListVC

-(NSMutableArray *)dataSource{
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    self.title=@"红包记录";
}

-(void)getListData:(NSInteger)status{
    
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
