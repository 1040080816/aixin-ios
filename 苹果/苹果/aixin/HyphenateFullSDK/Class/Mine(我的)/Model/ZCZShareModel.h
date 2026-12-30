//
//  HNShareModel.h
//  HaoniuWebProject
//
//  Created by admin on 2017/5/18.
//  Copyright © 2017年 杜欢. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZCZShareModel : NSObject

/**分享标题*/
@property (nonatomic,copy) NSString *title;
/**分享头像*/
@property (nonatomic,copy) NSString *thumbs;
/**分享描述*/
@property (nonatomic,copy) NSString *desc;
/**分享出去的链接*/
@property (nonatomic,copy) NSString *shareUrl;


@end
