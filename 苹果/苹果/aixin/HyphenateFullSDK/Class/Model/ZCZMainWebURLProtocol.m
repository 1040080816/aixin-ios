//
//  ZCZMainWebURLProtocol.m
//  hongbao
//
//  Created by admin on 2017/12/26.
//  Copyright © 2017年 luoping. All rights reserved.
//

#import "ZCZMainWebURLProtocol.h"

@implementation ZCZMainWebURLProtocol


+ (void)load {
    
    [NSURLProtocol registerClass:self];
    
}



+ (BOOL)canInitWithRequest:(NSURLRequest *)request {
    
    if ([request isKindOfClass:[NSMutableURLRequest class]]) {
        
        
        [(id)request setValue:@"ios" forHTTPHeaderField:@"clienttype"];
        
        [(id)request setValue:[MyTool getToken] forHTTPHeaderField:@"token"];
        
    }
    
    
    
    return NO;
    
}

@end
