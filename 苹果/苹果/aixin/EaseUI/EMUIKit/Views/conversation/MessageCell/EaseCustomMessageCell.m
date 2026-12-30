/************************************************************
 *  * Hyphenate CONFIDENTIAL
 * __________________
 * Copyright (C) 2016 Hyphenate Inc. All rights reserved.
 *
 * NOTICE: All information contained herein is, and remains
 * the property of Hyphenate Technologies.
 * Dissemination of this information or reproduction of this material
 * is strictly forbidden unless prior written permission is obtained
 * from Hyphenate Inc.
 */

#import "EaseCustomMessageCell.h"
#import "EaseBubbleView+Gif.h"
#import "UIImageView+EMWebCache.h"
#import "UIImage+EMGIF.h"
#import "IMessageModel.h"

@interface EaseCustomMessageCell ()

@end

@implementation EaseCustomMessageCell

+ (void)initialize
{
    // UIAppearance Proxy Defaults
}

#pragma mark - IModelCell

- (BOOL)isCustomBubbleView:(id<IMessageModel>)model
{
    return NO;
}
-(void)CustEmBubbleView1:(id<IMessageModel>)model{
    NSArray *array = @[
                       @"[:D]",
                       @"[,)]",
                       @"[:-o]",
                       @"[:p]",
                       @"[(H)]",
                       @"[:@]",
                       @"[:s]",
                       @"[:$]",
                       @"[:(]",
                       @"[:'(]",
                       @"[:|]",
                       @"[(a)]",
                       @"[8o|]",
                       @"[8-|]",
                       @"[+o(]",
                       @"[<o)]",
                       @"[|-)]",
                       @"[*-)]",
                       @"[:-#]",
                       @"[:-*]",
                       @"[^o)]",
                       @"[8-)]",
                       @"[(|)]",
                       @"[(u)]",
                       @"[(S)]",
                       @"[(*)]",
                       @"[(#)]",
                       @"[(R)]",
                       @"[({)]",
                       @"[(})]",
                       @"[(k)]",
                       @"[(F)]",
                       @"[(W)]",
                       @"[(D)]",
                       @"[:):]",
                       @"[::D]",
                       @"[:,)]",
                       @"[::-o]",
                       @"[::p]",
                       @"[)::]",
                       @"[:):D:]",
                       @"[:),):]",
                       @"[:):-o:]",
                       @"[:):p:]",
                       @"[:)(H):]",
                       @"[:):@:]",
                       @"[:):s:]",
                       @"[:):$:]",
                       @"[::)):$:]",
                       @"[)::]",
                       @"[:D:]",
                       @"[,):]",
                       @"[:-o:]",
                       @"[:p:]",
                       @"[(H):]",
                       @"[:@:]",
                       @"[:s:]",
                       @"[:$:]",
                       @"[:(::(:]",
                       @"[:(::'(:]",
                       @"[:(::|:]",
                       @"[:(:(a):]",
                       @"[:(:8o|:]",
                       @"[:(:8-|:]",
                       @"[:(:+o(:]",
                       @"[:(:<o):]",
                       @"[:(:|-):]",
                       @"[:(:*-):]",
                       @"[:(:]",
                       @"[:'(:]",
                       @"[:|:]",
                       @"[(a):]",
                       @"[8o|:]",
                       @"[8-|:]",
                       @"[+o(:]",
                       @"[<o):]",
                       @"[|-):]",
                       @"[*-):]",
                       @"[:-#:]",
                       @"[:-*::]",
                       @"[^o)::]",
                       @"[8-)::]",
                       @"[(|)::]",
                       @"[(u)::]",
                       @"[(S)::]",
                       @"[(*)::]",
                       @"[(#)::]",
                       @"[(R)::]",
                       @"[({)::]",
                       @"[(})::]",
                       @"[(k)::]",
                       @"[(F)::]",
                       @"[(W)::]",
                       @"[(D)::]",
                       @"[:):::]",
                       @"[::D::]",
                       @"[:,)::]",
                       @"[::-o::]",
                       @"[::p::]",
                       @"[):::]",
                       @"[:D::]",
                       @"[,)::]",
                       @"[:-o::]",
                       @"[:p::]",
                       @"[(H)::]",
                       @"[:@::]",
                       @"[:s::]",
                       @"[:$::]",
                       @"[:(::]",
                       @"[:'(::]",
                       @"[:|::]",
                       @"[(a)::]",
                       @"[8o|::]",
                       @"[8-|::]",
                       @"[+o(::]",
                       @"[<o)::]",
                       @"[|-)::]",
                       @"[*-)::]",
                       @"[:-#::]",
                       @"[)::):]",
                       @"[:D:):]",
                       @"[,):):]",
                       @"[:-o:):]",
                       @"[:p:):]",
                       @"[(H):):]",
                       @"[:@:):]",
                       @"[:s:):]",
                       @"[:$:):]",
                       @"[:(:):]",
                       @"[:'(:):]",
                       @"[:|:):]",
                       @"[(a):):]",
                       @"[8o|:):]",
                       @"[8-|:):]",
                       @"[+o(:):]",
                       @"[<o):):]",
                       @"[|-):):]",
                       @"[*-):):]",
                       @"[:-#:):]",
                       @"[:-#:)::]"];
    
    for (int i=0; i<array.count; i++) {
        if ([((EMTextMessageBody *)model.message.body).text isEqualToString:array[i]]) {
//            UIImageView *img = [[UIImageView alloc]initWithFrame:CGRectMake(0,5 , 28, 28)];
//            img.image = [UIImage imageNamed:@"f001@2x"];
//                       [self.bubbleView addSubview:img];
            NSTextAttachment *attch = [[NSTextAttachment alloc] init];
            attch.image = [UIImage imageNamed:@"023[困]@2x.png"];
            attch.bounds = CGRectMake(0, 0, 28, 32);
            
            NSAttributedString *string = [NSAttributedString attributedStringWithAttachment:attch];
            self.bubbleView.textLabel.attributedText = string;;
        }
        
    }
    

}
- (void)setCustomModel:(id<IMessageModel>)model
{
    UIImage *image = model.image;
    if (!image) {
        [self.bubbleView.imageView sd_setImageWithURL:[NSURL URLWithString:model.fileURLPath] placeholderImage:[UIImage imageNamed:model.failImageName]];
    } else {
        _bubbleView.imageView.image = image;
    }
    
    if (model.avatarURLPath) {
        [self.avatarView sd_setImageWithURL:[NSURL URLWithString:model.avatarURLPath] placeholderImage:model.avatarImage];
    } else {
        self.avatarView.image = model.avatarImage;
    }
}

- (void)setCustomBubbleView:(id<IMessageModel>)model
{
    [_bubbleView setupGifBubbleView];
    
    _bubbleView.imageView.image = [UIImage imageNamed:@"imageDownloadFail"];
}

- (void)updateCustomBubbleViewMargin:(UIEdgeInsets)bubbleMargin model:(id<IMessageModel>)model
{
    [_bubbleView updateGifMargin:bubbleMargin];
}

/*!
 @method
 @brief 获取cell的重用标识
 @discussion
 @param model   消息model
 @return 返回cell的重用标识
 */
+ (NSString *)cellIdentifierWithModel:(id<IMessageModel>)model
{
    return model.isSender?@"EaseMessageCellSendGif":@"EaseMessageCellRecvGif";
}

/*!
 @method
 @brief 获取cell的高度
 @discussion
 @param model   消息model
 @return  返回cell的高度
 */
+ (CGFloat)cellHeightWithModel:(id<IMessageModel>)model
{
    return 100;
}

@end
