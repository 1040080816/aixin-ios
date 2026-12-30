//
//  SolitaireViewController.h
//  hongbao
//
//  Created by luoping on 2017/4/10.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ZCZHomeListModel.h"

@interface SolitaireViewController : UIViewController
@property (weak, nonatomic) IBOutlet UITextField *roomName;
@property (weak, nonatomic) IBOutlet UITextField *redPackageNum;
@property (weak, nonatomic) IBOutlet UITextField *money;
//倍率title
@property (weak, nonatomic) IBOutlet UILabel *beiLvLb;
//倍率TF
@property (weak, nonatomic) IBOutlet UITextField *feilv;

//惩罚名次View
@property (weak, nonatomic) IBOutlet UIView *punishmentRankView;

@property (weak, nonatomic) IBOutlet UIImageView *PRMaxIV;

@property (weak, nonatomic) IBOutlet UIImageView *PRMinIV;



@property (weak, nonatomic) IBOutlet UIButton *createRoomBtn;

@property (weak, nonatomic) IBOutlet UITableView *tableView;


/**
 *1:接龙房间，2:踩雷房间
 */
@property (nonatomic,strong) NSString *type;

/**
 *房间Id
 */
@property (nonatomic,strong) ZCZHomeListModel *homeListModel;

- (IBAction)creatRoomClick:(UIButton *)sender;
@property (nonatomic,copy)NSString *roomCardNumString;
@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;



@end
