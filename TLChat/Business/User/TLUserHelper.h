//
//  TLUserHelper.h
//  TLChat
//
//  Created by 李伯坤 on 16/2/6.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "TLUser.h"

@interface TLUserHelper : NSObject

@property (nonatomic, strong) TLUser *user;

@property (nonatomic, strong, readonly) NSString *userID;

@property (nonatomic, assign, readonly) BOOL isLogin;

+ (TLUserHelper *)sharedHelper;

- (void)loginTestAccount;

/// 保存自己的名字和头像（本地持久化）
- (void)updateName:(NSString *)name;
- (void)updateAvatar:(UIImage *)avatar;
/// 把虚拟数据里的名字/头像同步到当前用户
- (void)applyVirtualProfile;

@end
