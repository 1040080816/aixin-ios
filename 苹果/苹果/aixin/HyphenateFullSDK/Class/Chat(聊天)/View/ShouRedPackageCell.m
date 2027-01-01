//
//  ShouRedPackageCell.m
//  hongbao
//
//  Created by luoping on 2017/3/1.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ShouRedPackageCell.h"
#import <QuartzCore/QuartzCore.h>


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
@property (nonatomic, strong) CAGradientLayer *cwGradient;
@property (nonatomic, strong) UIView *cwBottomBar;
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
    self.redPackage.image = nil;
    self.redPackage.backgroundColor = [UIColor colorWithRed:0.94f green:0.31f blue:0.26f alpha:1.0f];
    self.redPackage.layer.cornerRadius = 8.0f;
    self.redPackage.layer.masksToBounds = YES;

    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.startPoint = CGPointMake(0.0f, 0.0f);
    gradient.endPoint = CGPointMake(0.0f, 1.0f);
    gradient.colors = @[(id)[UIColor colorWithRed:0.96f green:0.35f blue:0.29f alpha:1.0f].CGColor,
                        (id)[UIColor colorWithRed:0.89f green:0.22f blue:0.18f alpha:1.0f].CGColor];
    [self.redPackage.layer insertSublayer:gradient atIndex:0];
    self.cwGradient = gradient;

    UIView *bottomBar = [[UIView alloc] init];
    bottomBar.backgroundColor = [UIColor colorWithWhite:0.0f alpha:0.12f];
    [self.redPackage addSubview:bottomBar];
    self.cwBottomBar = bottomBar;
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
    CGFloat bubbleH = bubbleW * 100.0f / 255.0f;
    return ceilf(30.0f + bubbleH + 10.0f);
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
    CGFloat bubbleH = bubbleW * 100.0f / 255.0f;
    CGFloat s = bubbleW / 255.0f;
    CGFloat bubbleY = 30.0f;

    self.iconImage.frame = CGRectMake(padding, bubbleY, avatarSize, avatarSize);
    self.iconImage.contentMode = UIViewContentModeScaleAspectFill;
    self.iconImage.layer.cornerRadius = avatarSize / 2.0f;
    self.iconImage.layer.masksToBounds = YES;
    self.iconImage.backgroundColor = [UIColor clearColor];

    self.nameLabel.frame = CGRectMake(bubbleX, 2.0f, bubbleW, 24.0f);
    self.nameLabel.font = [MyTool FONT:18];
    self.nameLabel.textColor = [UIColor colorWithWhite:0.35f alpha:1.0f];
    self.nameLabel.backgroundColor = [UIColor clearColor];
    self.nameLabel.textAlignment = NSTextAlignmentLeft;
    self.nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    self.nameLabel.numberOfLines = 1;

    self.redPackage.frame = CGRectMake(bubbleX, bubbleY, bubbleW, bubbleH);
    self.redPackage.image = nil;
    self.redPackage.contentMode = UIViewContentModeScaleToFill;
    self.redPackage.backgroundColor = [UIColor colorWithRed:0.94f green:0.31f blue:0.26f alpha:1.0f];
    self.redPackage.layer.cornerRadius = 8.0f;
    self.redPackage.layer.masksToBounds = YES;
    self.cwGradient.frame = self.redPackage.bounds;
    self.cwBottomBar.frame = CGRectMake(0.0f, bubbleH - 24.0f * s, bubbleW, 24.0f * s);

    self.cellPromptLb.frame = CGRectMake(bubbleX + 12.0f * s, bubbleY + 8.0f * s, bubbleW - 24.0f * s, 16.0f * s);
    self.cellPromptLb.font = [UIFont systemFontOfSize:MIN(MAX(12.0f * s, 10.0f), 14.0f)];
    self.cellPromptLb.textColor = [UIColor whiteColor];
    self.cellPromptLb.textAlignment = NSTextAlignmentLeft;
    self.cellPromptLb.numberOfLines = 1;

    self.cellContentLb.frame = CGRectMake(bubbleX + 12.0f * s, bubbleY + 26.0f * s, bubbleW - 24.0f * s, 34.0f * s);
    self.cellContentLb.font = [UIFont boldSystemFontOfSize:MIN(MAX(19.0f * s, 15.0f), 24.0f)];
    self.cellContentLb.minimumScaleFactor = 0.5f;
    self.cellContentLb.adjustsFontSizeToFitWidth = YES;
    self.cellContentLb.textColor = [UIColor whiteColor];
    self.cellContentLb.numberOfLines = 1;
    self.cellContentLb.lineBreakMode = NSLineBreakByTruncatingTail;
    self.cellContentLb.textAlignment = NSTextAlignmentCenter;
    self.cellContentLb.backgroundColor = [UIColor clearColor];

    self.cellSubContentLb.frame = CGRectMake(bubbleX, bubbleY + bubbleH - 24.0f * s, bubbleW, 24.0f * s);
    self.cellSubContentLb.font = [UIFont systemFontOfSize:MIN(MAX(12.0f * s, 10.0f), 15.0f)];
    self.cellSubContentLb.textColor = [UIColor whiteColor];
    self.cellSubContentLb.textAlignment = NSTextAlignmentCenter;
    self.cellSubContentLb.numberOfLines = 1;
    self.cellSubContentLb.backgroundColor = [UIColor clearColor];
}

- (void)cw_setRedPacketOpened:(BOOL)opened
{
    self.cwOpened = opened;
    self.redPackage.image = nil;
    self.cellSubContentLb.text = opened ? @"已领取" : @"领取红包";
    self.cellSubContentLb.hidden = NO;
    if (self.cwGradient) {
        if (opened) {
            self.cwGradient.colors = @[(id)[UIColor colorWithRed:0.80f green:0.25f blue:0.22f alpha:1.0f].CGColor,
                                        (id)[UIColor colorWithRed:0.72f green:0.18f blue:0.16f alpha:1.0f].CGColor];
        } else {
            self.cwGradient.colors = @[(id)[UIColor colorWithRed:0.96f green:0.35f blue:0.29f alpha:1.0f].CGColor,
                                        (id)[UIColor colorWithRed:0.89f green:0.22f blue:0.18f alpha:1.0f].CGColor];
        }
    }
    if (self.cwDimView) {
        self.cwDimView.hidden = YES;
    }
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
    self.cellSubContentLb.text = @"领取红包";
    self.cellSubContentLb.hidden = NO;
    self.cellPromptLb.text = @"爱信红包";
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
