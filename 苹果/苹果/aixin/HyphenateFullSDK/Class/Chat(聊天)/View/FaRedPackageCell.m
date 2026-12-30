//
//  FaRedPackageCell.m
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "FaRedPackageCell.h"

@implementation FaRedPackageCell
@synthesize bubbleView = _bubbleView;
- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.nameLabel.textColor = [UIColor grayColor];
    self.iconImage.image = [UIImage imageNamed:@"defaoutUser"];
    self.iconImage.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(click)];
    [self.iconImage addGestureRecognizer:tap];
    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(click1)];
    self.redPackage.userInteractionEnabled = YES;
    [self.redPackage addGestureRecognizer:tap1];
    UILongPressGestureRecognizer *longTap = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(click3)];
     [self.redPackage addGestureRecognizer:longTap];
     self.nameLabel.textColor = [UIColor grayColor];
    self.nameLabel.backgroundColor = [UIColor clearColor];
    self.nameLabel.numberOfLines = 1;
    self.nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    self.redPackage.backgroundColor = [UIColor clearColor];
}

-(void)click{
    [self.delegate FaIconAction:self.model];
}

-(void)click1{
    [self.delegate transferValue:self.model];
    
    NSMutableDictionary * dict = [NSMutableDictionary dictionaryWithDictionary:self.model.message.ext];
    
    [dict setObject:@"1" forKey:@"isclick"];
    self.model.message.ext = dict;
    [[EMClient sharedClient].chatManager updateMessage:self.model.message completion:^(EMMessage *aMessage, EMError *aError) {
        
    }];
    
    if ([dict[@"type"] isKindOfClass:[NSNull class]]) {
        self.redPackage.image=[UIImage imageNamed:@"whongbao_ylqy"];
    }
    else
    {
        self.redPackage.image=[UIImage imageNamed:@"whongbao_ylqy"];
    }
}

-(void)click3{
    [self.delegate LongAction:self.model WithIndexPath:self.indexPath];
}

-(void)fuzhi:(id<IMessageModel>)model WithIndexPath:(NSIndexPath *)indexPath{
    self.indexPath= indexPath;
    self.model = model;
    
    NSMutableDictionary * dict = [NSMutableDictionary dictionaryWithDictionary:self.model.message.ext];
    
    if ([dict[@"type"] isKindOfClass:[NSNull class]]) {
        if (![MyTool isObjectNULL:dict[@"isclick"]]) {
            self.redPackage.image=[UIImage imageNamed:@"whongbao_ylqy"];
        }
        else
        {
            self.redPackage.image=[UIImage imageNamed:@"hongbao_wlqzy"];
        }
    }
    else
    {
        if (![MyTool isObjectNULL:dict[@"isclick"]]) {
            
            self.redPackage.image=[UIImage imageNamed:@"whongbao_ylqy"];
            
        }else{
            self.redPackage.image=[UIImage imageNamed:@"hongbao_wlqzy"];
        }
    }
}


#pragma mark - 自适应布局

- (void)cw_layoutBubbleForWidth:(CGFloat)width
{
    if (width <= 0) {
        return;
    }
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];

    CGFloat padding = 12.0f;
    CGFloat avatarSize = 40.0f;
    CGFloat bubbleW = width - padding - avatarSize - 8.0f - 12.0f;
    if (bubbleW < 140.0f) {
        bubbleW = MAX(width - padding - avatarSize - 14.0f, 100.0f);
    }
    CGFloat bubbleX = 12.0f;
    CGFloat nameH = 18.0f;
    CGFloat bubbleY = 4.0f + nameH + 2.0f;
    CGFloat bubbleH = 88.0f;

    self.iconImage.frame = CGRectMake(width - padding - avatarSize, 14.0f, avatarSize, avatarSize);
    self.iconImage.contentMode = UIViewContentModeScaleAspectFill;
    self.iconImage.layer.cornerRadius = avatarSize / 2.0f;
    self.iconImage.layer.masksToBounds = YES;
    self.iconImage.backgroundColor = [UIColor clearColor];

    self.nameLabel.frame = CGRectMake(bubbleX, 4.0f, bubbleW, nameH);
    self.nameLabel.font = [UIFont systemFontOfSize:12.0f];
    self.nameLabel.textColor = [UIColor colorWithWhite:0.45f alpha:1.0f];
    self.nameLabel.backgroundColor = [UIColor clearColor];
    self.nameLabel.textAlignment = NSTextAlignmentRight;
    self.nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    self.nameLabel.numberOfLines = 1;

    self.redPackage.frame = CGRectMake(bubbleX, bubbleY, bubbleW, bubbleH);
    self.redPackage.contentMode = UIViewContentModeScaleToFill;
    self.redPackage.backgroundColor = [UIColor clearColor];

    self.cellContentLb.frame = CGRectMake(bubbleX + 16.0f, bubbleY + 14.0f, bubbleW - 32.0f, 42.0f);
    self.cellContentLb.font = [UIFontMetrics.defaultMetrics scaledFontForFont:[UIFont boldSystemFontOfSize:16.0f]];
    self.cellContentLb.adjustsFontForContentSizeCategory = YES;
    self.cellContentLb.minimumScaleFactor = 0.78f;
    self.cellContentLb.adjustsFontSizeToFitWidth = YES;
    self.cellContentLb.textColor = [UIColor whiteColor];
    self.cellContentLb.numberOfLines = 2;
    self.cellContentLb.lineBreakMode = NSLineBreakByTruncatingTail;
    self.cellContentLb.textAlignment = NSTextAlignmentRight;
    self.cellContentLb.backgroundColor = [UIColor clearColor];

    self.cellSubContentLb.frame = CGRectMake(bubbleX + 16.0f, bubbleY + 56.0f, bubbleW - 32.0f, 16.0f);
    self.cellSubContentLb.font = [UIFontMetrics.defaultMetrics scaledFontForFont:[UIFont systemFontOfSize:12.0f]];
    self.cellSubContentLb.adjustsFontForContentSizeCategory = YES;
    self.cellSubContentLb.minimumScaleFactor = 0.75f;
    self.cellSubContentLb.adjustsFontSizeToFitWidth = YES;
    self.cellSubContentLb.textColor = [UIColor whiteColor];
    self.cellSubContentLb.textAlignment = NSTextAlignmentRight;

    self.cellPromptLb.frame = CGRectMake(bubbleX + 16.0f, bubbleY + bubbleH - 26.0f, bubbleW - 32.0f, 20.0f);
    self.cellPromptLb.font = [UIFontMetrics.defaultMetrics scaledFontForFont:[UIFont systemFontOfSize:11.0f]];
    self.cellPromptLb.adjustsFontForContentSizeCategory = YES;
    self.cellPromptLb.minimumScaleFactor = 0.75f;
    self.cellPromptLb.adjustsFontSizeToFitWidth = YES;
    self.cellPromptLb.textColor = [UIColor colorWithWhite:1.0f alpha:0.85f];
    self.cellPromptLb.textAlignment = NSTextAlignmentRight;
    self.cellPromptLb.lineBreakMode = NSLineBreakByTruncatingTail;
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    [self cw_layoutBubbleForWidth:CGRectGetWidth(self.contentView.bounds)];
}

- (void)prepareForReuse
{
    [super prepareForReuse];
    self.nameLabel.text = @"";
    self.cellContentLb.text = @"";
    self.cellSubContentLb.text = @"";
    self.cellPromptLb.text = @"";
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
   
}

@end
