//
//  CreateRoomAll.m
//  hongbao
//
//  Created by luoping on 2017/4/10.
//  Copyright © 2017年 luoping. All rights reserved.
//
#import "CreateRoomAll.h"
#import "SolitaireViewController.h"
#import "ThunderViewController.h"
@interface CreateRoomAll ()

@end

@implementation CreateRoomAll

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configUI];
}
-(void)configUI{
    self.navigationItem.title = self.customTitle.length > 0 ? self.customTitle : @"选择房间类型";
    self.bgView.layer.cornerRadius = 10;
    self.bgView.layer.masksToBounds = YES;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}
- (IBAction)btn:(UIButton *)sender {
    if (sender.tag == 0) {
        SolitaireViewController *vc = [SolitaireViewController new];
        vc.type = @"1";
        //        if (![MyTool JudgeIsEmpty:self.roomCardNumString]) {
//            vc.roomCardNumString = self.roomCardNumString;
//        }
        [self.navigationController pushViewController:vc animated:YES];
    }else  if (sender.tag == 1){
        SolitaireViewController *vc = [SolitaireViewController new];
        vc.type = @"2";
        //        if (![MyTool JudgeIsEmpty:self.roomCardNumString]) {
        //            vc.roomCardNumString = self.roomCardNumString;
        //        }
        [self.navigationController pushViewController:vc animated:YES];
//        ThunderViewController *vc = [ThunderViewController new];
//        if (![MyTool JudgeIsEmpty:self.roomCardNumString]) {
//            vc.roomCardNumString = self.roomCardNumString;
//        }
//        [self.navigationController pushViewController:vc animated:YES];
       
    }
    
}
@end
