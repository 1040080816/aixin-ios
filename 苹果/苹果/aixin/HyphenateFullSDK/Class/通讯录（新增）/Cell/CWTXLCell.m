//
//  CWTXLCell.m
//  hongbao
//
//  Created by Apple on 2019/1/19.
//  Copyright © 2019年 luoping. All rights reserved.
//

#import "CWTXLCell.h"

@implementation CWTXLCell


+(CWTXLCell *)cellShareInstnce:(UITableView *)tableView with:(NSIndexPath *)indexPath{
    CWTXLCell *cell = [tableView dequeueReusableCellWithIdentifier:@"CWTXLCell" forIndexPath:indexPath];
    if(cell == nil){
        cell = [[CWTXLCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"CWTXLCell"];
    }
    cell.addBtn.hidden = YES;
    return cell;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (IBAction)addMEthod:(id)sender {
    if (self.block) {
        self.block(self.idx);
    }
}

-(void)setIdx:(NSIndexPath *)idx{
    _idx = idx;
    self.addBtn.hidden = NO;
}


@end
