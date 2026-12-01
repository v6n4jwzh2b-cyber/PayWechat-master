//
//  TLFriendHelper.h
//  TLChat
//
//  Created by 李伯坤 on 16/1/27.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "TLUserGroup.h"
#import "TLGroup.h"

/**
 *  虚拟人物数据管理：所有数据保存在 Documents/VirtualData 下
 *  data.json 结构：{ me: {name, avatar}, friends: [ {id, name, avatar, chat: [{from, text}]} ] }
 *  avatar 存文件名，图片放在 Avatar 子目录
 */
@interface TLVirtualManager : NSObject

+ (NSString *)dataPath;
+ (NSString *)avatarDir;
+ (NSMutableDictionary *)readData;
+ (void)writeData:(NSDictionary *)data;

+ (NSString *)meName;
/// 读取原始存储的名字（可能为空），不会 fallback 到当前用户，避免递归
+ (NSString *)rawMeName;
+ (NSString *)meAvatarFileName;
+ (NSString *)meAvatarPath;
+ (void)setMeName:(NSString *)name;
+ (void)setMeAvatarFileName:(NSString *)fileName;
+ (NSString *)saveAvatarImage:(UIImage *)image withKey:(NSString *)key;

+ (NSArray *)virtualFriends;
+ (void)saveVirtualFriends:(NSArray *)friends;
+ (void)rebuildMessages;
+ (NSString *)nextFriendID;
+ (NSArray *)parseChatText:(NSString *)text;
+ (NSString *)chatTextFromLines:(NSArray *)lines;

@end

@interface TLFriendHelper : NSObject

/// 好友列表默认项
@property (nonatomic, strong) TLUserGroup *defaultGroup;


#pragma mark - # 好友

/// 好友数据(原始)
@property (nonatomic, strong) NSMutableArray *friendsData;

/// 格式化的好友数据（二维数组，列表用）
@property (nonatomic, strong) NSMutableArray *data;

/// 格式化好友数据的分组标题
@property (nonatomic, strong) NSMutableArray *sectionHeaders;

///  好友数量
@property (nonatomic, assign, readonly) NSInteger friendCount;

@property (nonatomic, strong) void(^dataChangedBlock)(NSMutableArray *friends, NSMutableArray *headers, NSInteger friendCount);


#pragma mark - # 群
/// 群数据
@property (nonatomic, strong) NSMutableArray *groupsData;


#pragma mark - # 标签
/// 标签数据
@property (nonatomic, strong) NSMutableArray *tagsData;


+ (TLFriendHelper *)sharedFriendHelper;

- (TLUser *)getFriendInfoByUserID:(NSString *)userID;

- (TLGroup *)getGroupInfoByGroupID:(NSString *)groupID;

/// 从虚拟数据重新加载好友（增删改后调用）
- (void)reloadVirtualFriends;

@end
