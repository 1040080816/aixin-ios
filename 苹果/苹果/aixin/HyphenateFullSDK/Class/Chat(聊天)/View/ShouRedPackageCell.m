//
//  ShouRedPackageCell.m
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ShouRedPackageCell.h"


static CGFloat cw_contentSizeScale(void)
{
    if (@available(iOS 11.0, *)) {
        CGFloat scaled = [[UIFontMetrics defaultMetrics] scaledValueForValue:17.0f];
        return MIN(MAX(scaled / 17.0f, 0.85f), 1.5f);
    }
    return 1.0f;
}

@interface ShouRedPackageCell ()
@property (nonatomic, strong) UIView *cwDimView;
@property (nonatomic, assign) BOOL cwOpened;
@end

@implementation ShouRedPackageCell
@synthesize bubbleView = _bubbleView;
- (void)awakeFromNib {
    [super awakeFromNib];
    // xib 开启了 AutoLayout 但子视图没有约束，统一改为手动布局，避免 frame 被重置回 320 宽度下的旧尺寸
    self.contentView.translatesAutoresizingMaskIntoConstraints = YES;
    [self.contentView removeConstraints:self.contentView.constraints];
    for (UIView *cwSubview in self.contentView.subviews) {
        [cwSubview removeConstraints:cwSubview.constraints];
        cwSubview.translatesAutoresizingMaskIntoConstraints = YES;
        cwSubview.autoresizingMask = UIViewAutoresizingNone;
    }
    self.nameLabel.textColor = [UIColor grayColor];
    self.iconImage.image = [UIImage imageNamed:@"defaoutUser"];
//    self.iconImage.layer.cornerRadius = 20;
//    self.iconImage.layer.masksToBounds = YES;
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
    [self.delegate RadIconRedPackageClick:self.model];
}

-(void)click1{
   [self.delegate RadRedPackageClick:self.model];
    
    NSMutableDictionary * dict = [NSMutableDictionary dictionaryWithDictionary:self.model.message.ext];
    
    [dict setObject:@"1" forKey:@"isclick"];
    self.model.message.ext = dict;
    [[EMClient sharedClient].chatManager updateMessage:self.model.message completion:^(EMMessage *aMessage, EMError *aError) {
        
    }];
    
    if ([dict[@"type"] isKindOfClass:[NSNull class]]) {
        [self cw_setRedPacketOpened:YES];
    }
    else
    {
        [self cw_setRedPacketOpened:YES];
    }
}

-(void)click3{
    [self.delegate RadLongAction:self.model WithIndexPath:self.indexPath];
}

-(void)fuzhi:(id<IMessageModel>)model WithIndexPath:(NSIndexPath *)indexPath{
    self.indexPath= indexPath;
    self.model = model;
    
    NSMutableDictionary * dict = [NSMutableDictionary dictionaryWithDictionary:self.model.message.ext];
    
    if ([dict[@"type"] isKindOfClass:[NSNull class]]) {
        if (![MyTool isObjectNULL:dict[@"isclick"]]) {
            [self cw_setRedPacketOpened:YES];
        }
        else
        {
            [self cw_setRedPacketOpened:NO];
        }
    }
    else
    {
        if (![MyTool isObjectNULL:dict[@"isclick"]]) {
            
            [self cw_setRedPacketOpened:YES];
            
        }else{
            [self cw_setRedPacketOpened:NO];
        }
    }
}


#pragma mark - 自适应布局

+ (CGFloat)cw_heightForWidth:(CGFloat)width
{
    CGFloat padding = 12.0f;
    CGFloat avatarSize = 40.0f;
    CGFloat gap = 8.0f;
    CGFloat maxBubbleW = width - padding * 2.0f - avatarSize - gap;
    CGFloat bubbleW = MIN(MAX(230.0f * width / 390.0f * cw_contentSizeScale(), 170.0f), maxBubbleW);
    CGFloat bubbleH = bubbleW * 85.0f / 255.0f;
    return ceilf(24.0f + bubbleH + 10.0f);
}

- (void)cw_layoutBubbleForWidth:(CGFloat)width
{
    if (width <= 0) {
        return;
    }
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];

    CGFloat padding = 12.0f;
    CGFloat avatarSize = 40.0f;
    CGFloat gap = 8.0f;
    CGFloat bubbleX = padding + avatarSize + gap;
    CGFloat maxBubbleW = width - padding * 2.0f - avatarSize - gap;
    CGFloat bubbleW = MIN(MAX(230.0f * width / 390.0f * cw_contentSizeScale(), 170.0f), maxBubbleW);
    CGFloat bubbleH = bubbleW * 85.0f / 255.0f;
    CGFloat s = bubbleW / 255.0f;
    CGFloat bubbleY = 24.0f;

    self.iconImage.frame = CGRectMake(padding, bubbleY, avatarSize, avatarSize);
    self.iconImage.contentMode = UIViewContentModeScaleAspectFill;
    self.iconImage.layer.cornerRadius = avatarSize / 2.0f;
    self.iconImage.layer.masksToBounds = YES;
    self.iconImage.backgroundColor = [UIColor clearColor];

    self.nameLabel.frame = CGRectMake(bubbleX, 4.0f, bubbleW, 18.0f);
    self.nameLabel.font = [UIFont systemFontOfSize:MIN(MAX(13.0f * s, 11.0f), 18.0f)];
    self.nameLabel.textColor = [UIColor colorWithWhite:0.45f alpha:1.0f];
    self.nameLabel.backgroundColor = [UIColor clearColor];
    self.nameLabel.textAlignment = NSTextAlignmentLeft;
    self.nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    self.nameLabel.numberOfLines = 1;

    self.redPackage.frame = CGRectMake(bubbleX, bubbleY, bubbleW, bubbleH);
    self.cwDimView.frame = self.redPackage.bounds;
    self.redPackage.contentMode = UIViewContentModeScaleToFill;
    self.redPackage.backgroundColor = [UIColor clearColor];

    self.cellContentLb.frame = CGRectMake(bubbleX + 10.0f * s, bubbleY + 7.0f * s, bubbleW - 70.0f * s, 52.0f * s);
    self.cellContentLb.font = [UIFont boldSystemFontOfSize:MIN(MAX(20.0f * s, 15.0f), 30.0f)];
    self.cellContentLb.minimumScaleFactor = 0.7f;
    self.cellContentLb.adjustsFontSizeToFitWidth = YES;
    self.cellContentLb.textColor = [UIColor whiteColor];
    self.cellContentLb.numberOfLines = 2;
    self.cellContentLb.lineBreakMode = NSLineBreakByTruncatingTail;
    self.cellContentLb.textAlignment = NSTextAlignmentCenter;
    self.cellContentLb.backgroundColor = [UIColor clearColor];

    self.cellSubContentLb.frame = CGRectMake(bubbleX + 11.0f * s, bubbleY + 38.0f * s, bubbleW - 22.0f * s, 16.0f * s);
    self.cellSubContentLb.font = [UIFont systemFontOfSize:MIN(MAX(14.0f * s, 11.0f), 20.0f)];
    self.cellSubContentLb.minimumScaleFactor = 0.7f;
    self.cellSubContentLb.adjustsFontSizeToFitWidth = YES;
    self.cellSubContentLb.textColor = [UIColor whiteColor];
    self.cellSubContentLb.textAlignment = NSTextAlignmentLeft;

    self.cellPromptLb.frame = CGRectMake(bubbleX + 11.0f * s, bubbleY + bubbleH - 21.0f * s, bubbleW - 22.0f * s, 17.0f * s);
    self.cellPromptLb.font = [UIFont systemFontOfSize:MIN(MAX(14.0f * s, 11.0f), 20.0f)];
    self.cellPromptLb.minimumScaleFactor = 0.75f;
    self.cellPromptLb.adjustsFontSizeToFitWidth = YES;
    self.cellPromptLb.textColor = [UIColor colorWithWhite:0.33f alpha:1.0f];
    self.cellPromptLb.textAlignment = NSTextAlignmentLeft;
    self.cellPromptLb.lineBreakMode = NSLineBreakByTruncatingTail;
}

- (void)cw_setRedPacketOpened:(BOOL)opened
{
    self.cwOpened = opened;
    self.redPackage.image = [UIImage imageNamed:@"hongbao_wlq"];
    if (self.cwDimView == nil) {
        self.cwDimView = [[UIView alloc] initWithFrame:self.redPackage.bounds];
        self.cwDimView.backgroundColor = [UIColor colorWithWhite:0.0f alpha:0.38f];
        self.cwDimView.userInteractionEnabled = NO;
        [self.redPackage addSubview:self.cwDimView];
    }
    self.cwDimView.frame = self.redPackage.bounds;
    self.cwDimView.hidden = !opened;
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

    // Configure the view for the selected state
}

@end
