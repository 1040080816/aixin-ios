/************************************************************
  *  * Hyphenate CONFIDENTIAL 
  * __________________ 
  * Copyright (C) 2016 Hyphenate Inc. All rights reserved. 
  *  
  * NOTICE: All information contained herein is, and remains 
  * the property of Hyphenate Inc.
  * Dissemination of this information or reproduction of this material 
  * is strictly forbidden unless prior written permission is obtained
  * from Hyphenate Inc.
  */

#import "EMRemarkImageView.h"

#import "UIImageView+HeadImage.h"

@implementation EMRemarkImageView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
        _editing = NO;
        
        CGFloat vMargin = frame.size.height / 5;
        CGFloat hMargin = vMargin / 2;
//        _imageView = [[UIImageView alloc] initWithFrame:CGRectMake(hMargin, vMargin, frame.size.width - vMargin, frame.size.height - vMargin)];
        _imageView = [[UIImageView alloc] init];
        _imageView.clipsToBounds = YES;
        _imageView.layer.cornerRadius = 5;
        self.imageView = _imageView;
        [self addSubview:_imageView];
        [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.equalTo(self).offset(vMargin);
            make.right.equalTo(self).offset(-vMargin);
            make.width.equalTo(_imageView.mas_height);
            
        }];
        CGFloat rHeight = _imageView.frame.size.height / 3;
        
//        _remarkLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetHeight(_imageView.frame) - rHeight, _imageView.frame.size.width, rHeight)];
        _remarkLabel = [[UILabel alloc] init];
        _remarkLabel.autoresizesSubviews = UIViewAutoresizingFlexibleTopMargin;
        _remarkLabel.clipsToBounds = YES;
       
        _remarkLabel.numberOfLines = 0;
        _remarkLabel.textAlignment = NSTextAlignmentCenter;
        _remarkLabel.font = [UIFont systemFontOfSize:10.0];
        
        _remarkLabel.backgroundColor = [UIColor colorWithRed:17/255.0 green:139/255.0 blue:226/255.0 alpha:1.0];
        _remarkLabel.layer.cornerRadius = 5;
        _remarkLabel.layer.masksToBounds = YES;
        _remarkLabel.textColor = [UIColor whiteColor];
        [_imageView addSubview:_remarkLabel];
        
       
       
        _label1 = [[UILabel alloc]init];
        _label1.textAlignment = NSTextAlignmentCenter;
      
        _label1.font = [UIFont systemFontOfSize:11];
        _label1.textColor = [UIColor lightGrayColor];
        [self addSubview:_label1];
        [_label1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_imageView.mas_bottom);
            make.left.equalTo(self).offset(vMargin-5);
            make.right.equalTo(self).offset(-vMargin+5);
            make.bottom.equalTo(self);
           
        }];
    }
    return self;
}

- (void)setRemark:(NSString *)remark
{
    _remark = remark;
    _remarkLabel.text = _remark;
    [_remarkLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(_imageView);
        make.bottom.equalTo(_imageView);
        make.left.equalTo(_imageView).offset(10);
        make.right.equalTo(_imageView).offset(-10);
       
    }];
//    [_remarkLabel setTextWithUsername:_remark];
//    [_imageView imageWithUsername:remark placeholderImage:nil];
}

- (void)setImage:(UIImage *)image
{
    _image = image;
    _imageView.image = image;
}

@end
