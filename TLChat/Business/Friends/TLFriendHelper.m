//
//  TLFriendHelper.m
//  TLChat
//
//  Created by 李伯坤 on 16/1/27.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import "TLFriendHelper.h"
#import "TLDBFriendStore.h"
#import "TLDBGroupStore.h"
#import "TLDBConversationSQL.h"
#import "TLMessageManager.h"
#import "TLTextMessage.h"

static TLFriendHelper *friendHelper = nil;

#pragma mark - TLVirtualManager -
@implementation TLVirtualManager

+ (NSString *)dataPath
{
    NSString *dir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    NSString *vdir = [dir stringByAppendingPathComponent:@"VirtualData"];
    if (![[NSFileManager defaultManager] fileExistsAtPath:vdir]) {
        [[NSFileManager defaultManager] createDirectoryAtPath:vdir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return [vdir stringByAppendingPathComponent:@"data.json"];
}

+ (NSString *)avatarDir
{
    NSString *dir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    NSString *adir = [[dir stringByAppendingPathComponent:@"VirtualData"] stringByAppendingPathComponent:@"Avatar"];
    if (![[NSFileManager defaultManager] fileExistsAtPath:adir]) {
        [[NSFileManager defaultManager] createDirectoryAtPath:adir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return adir;
}

+ (NSMutableDictionary *)readData
{
    NSString *path = [self dataPath];
    NSData *data = [NSData dataWithContentsOfFile:path];
    NSMutableDictionary *dict = nil;
    if (data) {
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil];
        if ([json isKindOfClass:[NSDictionary class]]) {
            dict = [json mutableCopy];
        }
    }
    if (!dict) {
        // 首次创建：name 留空表示"未自定义"，避免覆盖登录账号原本的名字，也避免递归读取 user
        dict = [@{@"me": [@{@"name": @"", @"avatar": @""} mutableCopy],
                  @"friends": [NSMutableArray array]} mutableCopy];
        [self writeData:dict];
    }
    if (![dict objectForKey:@"me"]) {
        [dict setObject:[@{@"name": @"我", @"avatar": @""} mutableCopy] forKey:@"me"];
    }
    if (![dict objectForKey:@"friends"]) {
        [dict setObject:[NSMutableArray array] forKey:@"friends"];
    }
    return dict;
}

+ (void)writeData:(NSDictionary *)data
{
    NSData *json = [NSJSONSerialization dataWithJSONObject:data options:NSJSONWritingPrettyPrinted error:nil];
    [json writeToFile:[self dataPath] atomically:YES];
}

+ (NSString *)meName
{
    NSString *raw = [self rawMeName];
    return raw.length > 0 ? raw : [TLUserHelper sharedHelper].user.nikeName;
}

+ (NSString *)rawMeName
{
    NSDictionary *me = [[self readData] objectForKey:@"me"];
    return [me objectForKey:@"name"];
}

+ (NSString *)meAvatarFileName
{
    NSDictionary *me = [[self readData] objectForKey:@"me"];
    NSString *name = [me objectForKey:@"avatar"];
    return name.length > 0 ? name : nil;
}

+ (NSString *)meAvatarPath
{
    NSString *fileName = [self meAvatarFileName];
    return fileName.length > 0 ? [[self avatarDir] stringByAppendingPathComponent:fileName] : nil;
}

+ (void)setMeName:(NSString *)name
{
    NSMutableDictionary *data = [self readData];
    NSMutableDictionary *me = [[data objectForKey:@"me"] mutableCopy];
    [me setObject:(name.length > 0 ? name : @"") forKey:@"name"];
    [data setObject:me forKey:@"me"];
    [self writeData:data];
}

+ (void)setMeAvatarFileName:(NSString *)fileName
{
    NSMutableDictionary *data = [self readData];
    NSMutableDictionary *me = [[data objectForKey:@"me"] mutableCopy];
    [me setObject:(fileName.length > 0 ? fileName : @"") forKey:@"avatar"];
    [data setObject:me forKey:@"me"];
    [self writeData:data];
}

+ (NSString *)saveAvatarImage:(UIImage *)image withKey:(NSString *)key
{
    if (!image) {
        return nil;
    }
    NSString *fileName = [NSString stringWithFormat:@"%@_%ld.png", key, (long)[[NSDate date] timeIntervalSince1970]];
    NSString *path = [[self avatarDir] stringByAppendingPathComponent:fileName];
    NSData *png = UIImagePNGRepresentation(image);
    if ([png writeToFile:path atomically:YES]) {
        return fileName;
    }
    return nil;
}

+ (NSArray *)virtualFriends
{
    NSArray *friends = [[self readData] objectForKey:@"friends"];
    return friends ?: @[];
}

+ (NSString *)nextFriendID
{
    return [NSString stringWithFormat:@"v_%ld", (long)[[NSDate date] timeIntervalSince1970]];
}

+ (NSArray *)parseChatText:(NSString *)text
{
    NSMutableArray *result = [NSMutableArray array];
    NSArray *lines = [text componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]];
    for (NSString *rawLine in lines) {
        NSString *line = [rawLine stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        if (line.length == 0) {
            continue;
        }
        NSString *from = @"friend";
        NSString *content = line;
        if ([line hasPrefix:@"我:"] || [line hasPrefix:@"我："]) {
            from = @"me";
            content = [line substringFromIndex:2];
        }
        else if ([line hasPrefix:@"对方:"] || [line hasPrefix:@"对方："]) {
            from = @"friend";
            content = [line substringFromIndex:3];
        }
        content = [content stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        if (content.length > 0) {
            [result addObject:@{@"from": from, @"text": content}];
        }
    }
    return result;
}

+ (NSString *)chatTextFromLines:(NSArray *)lines
{
    NSMutableArray *texts = [NSMutableArray array];
    for (NSDictionary *line in lines) {
        NSString *prefix = [[line objectForKey:@"from"] isEqualToString:@"me"] ? @"我: " : @"对方: ";
        id rawText = [line objectForKey:@"text"];
        NSString *text = [rawText isKindOfClass:[NSString class]] ? rawText : @"";
        [texts addObject:[prefix stringByAppendingString:text]];
    }
    return [texts componentsJoinedByString:@"\n"];
}

+ (void)saveVirtualFriends:(NSArray *)friends
{
    NSMutableDictionary *data = [self readData];
    [data setObject:(friends ?: @[]) forKey:@"friends"];
    [self writeData:data];
    [[TLFriendHelper sharedFriendHelper] reloadVirtualFriends];
    [self rebuildMessages];
}

+ (void)rebuildMessages
{
    NSString *uid = [TLUserHelper sharedHelper].userID;
    if (uid.length == 0) {
        return;
    }
    TLMessageManager *manager = [TLMessageManager sharedInstance];
    NSArray *friends = [self virtualFriends];
    for (NSDictionary *friend in friends) {
        NSString *fid = [friend objectForKey:@"id"];
        if (fid.length == 0) {
            continue;
        }
        // 重建：先清空该好友的全部旧消息和会话，再按预设写入
        [manager.messageStore deleteMessagesByUserID:uid partnerID:fid];
        [manager.conversationStore deleteConversationByUid:uid fid:fid];
        NSArray *lines = [friend objectForKey:@"chat"] ?: @[];
        NSDate *baseDate = [NSDate dateWithTimeIntervalSinceNow:-(lines.count + 1) * 60];
        for (NSInteger i = 0; i < lines.count; i++) {
            NSDictionary *line = [lines objectAtIndex:i];
            TLTextMessage *message = [[TLTextMessage alloc] init];
            message.messageID = [NSString stringWithFormat:@"virtual_%@_%ld", fid, (long)i];
            message.userID = uid;
            message.friendID = fid;
            message.partnerType = TLPartnerTypeUser;
            message.ownerTyper = [[line objectForKey:@"from"] isEqualToString:@"me"] ? TLMessageOwnerTypeSelf : TLMessageOwnerTypeFriend;
            message.date = [baseDate dateByAddingTimeInterval:i * 60];
            message.text = [line objectForKey:@"text"];
            [manager.messageStore addMessage:message];
        }
        // 写入会话（未读数为0）
        if (lines.count > 0) {
            NSString *sql = [NSString stringWithFormat:@"REPLACE INTO %@ (uid, fid, conv_type, date, unread_count, ext1, ext2, ext3, ext4, ext5) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", CONV_TABLE_NAME];
            TLTextMessage *last = [[TLTextMessage alloc] init];
            last.text = [[lines lastObject] objectForKey:@"text"];
            [manager.conversationStore excuteSQL:sql withArrParameter:@[uid, fid, @0, TLTimeStamp([baseDate dateByAddingTimeInterval:(lines.count - 1) * 60]), @0, @"", @"", @"", @"", @""]];
        }
    }
}

@end

@interface TLFriendHelper ()

@property (nonatomic, strong) TLDBFriendStore *friendStore;

@property (nonatomic, strong) TLDBGroupStore *groupStore;

@end

@implementation TLFriendHelper

+ (TLFriendHelper *)sharedFriendHelper
{
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        friendHelper = [[TLFriendHelper alloc] init];
    });
    return friendHelper;
}

- (id)init
{
    if (self = [super init]) {
        // 初始化好友数据
        self.friendsData = [self.friendStore friendsDataByUid:[TLUserHelper sharedHelper].userID];
        self.data = [[NSMutableArray alloc] initWithObjects:self.defaultGroup, nil];
        self.sectionHeaders = [[NSMutableArray alloc] initWithObjects:UITableViewIndexSearch, nil];
        // 初始化群数据
        self.groupsData = [self.groupStore groupsDataByUid:[TLUserHelper sharedHelper].userID];
        // 初始化标签数据
        self.tagsData = [[NSMutableArray alloc] init];
        [self p_initTestData];
    }
    return self;
}

- (void)reloadVirtualFriends
{
    NSArray *friends = [TLVirtualManager virtualFriends];
    NSMutableArray *users = [NSMutableArray array];
    for (NSDictionary *dict in friends) {
        TLUser *user = [[TLUser alloc] init];
        user.userID = [dict objectForKey:@"id"];
        user.nikeName = [dict objectForKey:@"name"];
        user.remarkName = [dict objectForKey:@"name"];
        NSString *avatar = [dict objectForKey:@"avatar"];
        if (avatar.length > 0) {
            user.avatarPath = [[TLVirtualManager avatarDir] stringByAppendingPathComponent:avatar];
        }
        [users addObject:user];
    }
    [self.friendsData removeAllObjects];
    [self.friendsData addObjectsFromArray:users];
    [self.friendStore updateFriendsData:self.friendsData forUid:[TLUserHelper sharedHelper].userID];
    [self p_resetFriendData];
}

#pragma mark - Public Methods -
- (TLUser *)getFriendInfoByUserID:(NSString *)userID
{
    if (userID == nil) {
        return nil;
    }
    for (TLUser *user in self.friendsData) {
        if ([user.userID isEqualToString:userID]) {
            return user;
        }
    }
    return nil;
}

- (TLGroup *)getGroupInfoByGroupID:(NSString *)groupID
{
    if (groupID == nil) {
        return nil;
    }
    for (TLGroup *group in self.groupsData) {
        if ([group.groupID isEqualToString:groupID]) {
            return group;
        }
    }
    return nil;
}

#pragma mark - Private Methods -
- (void)p_resetFriendData
{
    // 1、排序
    NSArray *serializeArray = [self.friendsData sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
        int i;
        NSString *strA = ((TLUser *)obj1).pinyin;
        NSString *strB = ((TLUser *)obj2).pinyin;
        for (i = 0; i < strA.length && i < strB.length; i ++) {
            char a = toupper([strA characterAtIndex:i]);
            char b = toupper([strB characterAtIndex:i]);
            if (a > b) {
                return (NSComparisonResult)NSOrderedDescending;
            }
            else if (a < b) {
                return (NSComparisonResult)NSOrderedAscending;
            }
        }
        if (strA.length > strB.length) {
            return (NSComparisonResult)NSOrderedDescending;
        }
        else if (strA.length < strB.length){
            return (NSComparisonResult)NSOrderedAscending;
        }
        return (NSComparisonResult)NSOrderedSame;
    }];
    
    // 2、分组
    NSMutableArray *ansData = [[NSMutableArray alloc] initWithObjects:self.defaultGroup, nil];
    NSMutableArray *ansSectionHeaders = [[NSMutableArray alloc] initWithObjects:UITableViewIndexSearch, nil];
    NSMutableDictionary *tagsDic = [[NSMutableDictionary alloc] init];
    char lastC = '1';
    TLUserGroup *curGroup;
    TLUserGroup *othGroup = [[TLUserGroup alloc] init];
    [othGroup setGroupName:@"#"];
    for (TLUser *user in serializeArray) {
        // 获取拼音失败
        if (user.pinyin == nil || user.pinyin.length == 0) {
            [othGroup addObject:user];
            continue;
        }
        
        char c = toupper([user.pinyin characterAtIndex:0]);
        if (!isalpha(c)) {      // #组
            [othGroup addObject:user];
        }
        else if (c != lastC){
            if (curGroup && curGroup.count > 0) {
                [ansData addObject:curGroup];
                [ansSectionHeaders addObject:curGroup.groupName];
            }
            lastC = c;
            curGroup = [[TLUserGroup alloc] init];
            [curGroup setGroupName:[NSString stringWithFormat:@"%c", c]];
            [curGroup addObject:user];
        }
        else {
            [curGroup addObject:user];
        }
        
        // TAGs
        if (user.detailInfo.tags.count > 0) {
            for (NSString *tag in user.detailInfo.tags) {
                TLUserGroup *group = [tagsDic objectForKey:tag];
                if (group == nil) {
                    group = [[TLUserGroup alloc] init];
                    group.groupName = tag;
                    [tagsDic setObject:group forKey:tag];
                    [self.tagsData addObject:group];
                }
                [group.users addObject:user];
            }
        }
    }
    if (curGroup && curGroup.count > 0) {
        [ansData addObject:curGroup];
        [ansSectionHeaders addObject:curGroup.groupName];
    }
    if (othGroup.count > 0) {
        [ansData addObject:othGroup];
        [ansSectionHeaders addObject:othGroup.groupName];
    }
    
    [self.data removeAllObjects];
    [self.data addObjectsFromArray:ansData];
    [self.sectionHeaders removeAllObjects];
    [self.sectionHeaders addObjectsFromArray:ansSectionHeaders];
    if (self.dataChangedBlock) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.dataChangedBlock(self.data, self.sectionHeaders, self.friendCount);
        });
    }
}

- (void)p_initTestData
{
    // 好友数据：只使用用户自己创建的虚拟人物，不再加载 bundle 里的示例好友
    [self reloadVirtualFriends];
    // 清空示例群数据
    [self.groupsData removeAllObjects];
    [self.groupStore updateGroupsData:self.groupsData forUid:[TLUserHelper sharedHelper].userID];
}

#pragma mark - Getter
- (TLUserGroup *)defaultGroup
{
    if (_defaultGroup == nil) {
        TLUser *item_new = [[TLUser alloc] init];
        item_new.userID = @"-1";
        item_new.avatarPath = @"friends_new";
        item_new.remarkName = @"新的朋友";
        TLUser *item_group = [[TLUser alloc] init];
        item_group.userID = @"-2";
        item_group.avatarPath = @"friends_group";
        item_group.remarkName = @"群聊";
        TLUser *item_tag = [[TLUser alloc] init];
        item_tag.userID = @"-3";
        item_tag.avatarPath = @"friends_tag";
        item_tag.remarkName = @"标签";
        TLUser *item_public = [[TLUser alloc] init];
        item_public.userID = @"-4";
        item_public.avatarPath = @"friends_public";
        item_public.remarkName = @"公共号";
        _defaultGroup = [[TLUserGroup alloc] initWithGroupName:nil users:[NSMutableArray arrayWithObjects:item_new, item_group, item_tag, item_public, nil]];
    }
    return _defaultGroup;
}

- (NSInteger)friendCount
{
    return self.friendsData.count;
}

- (TLDBFriendStore *)friendStore
{
    if (_friendStore == nil) {
        _friendStore = [[TLDBFriendStore alloc] init];
    }
    return _friendStore;
}

- (TLDBGroupStore *)groupStore
{
    if (_groupStore == nil) {
        _groupStore = [[TLDBGroupStore alloc] init];
    }
    return _groupStore;
}

@end
