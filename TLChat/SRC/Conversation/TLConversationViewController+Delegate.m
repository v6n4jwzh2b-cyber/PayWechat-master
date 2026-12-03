//
//  TLConversationViewController+Delegate.m
//  TLChat
//
//  Created by 李伯坤 on 16/3/17.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import "TLConversationViewController+Delegate.h"
#import "TLConversation+TLUser.h"
#import "TLConversationCell.h"

@implementation TLConversationViewController (Delegate)

#pragma mark - Public Methods -
- (void)registerCellClass
{
    [self.tableView registerClass:[TLConversationCell class] forCellReuseIdentifier:@"TLConversationCell"];
}

#pragma mark - Private Methods -
- (NSArray *)p_demoConversations
{
    NSArray *items = @[
        @{@"avatar" : @"msg_avatar_01",
          @"name" : @"碧桂园铂金时代家人1群",
          @"detail" : @"[5条] 1号楼2单元902-15083278502: 我...",
          @"time" : @"15:42",
          @"unread" : @YES,
          @"mini" : @NO},
        @{@"avatar" : @"msg_avatar_02",
          @"name" : @"公众号",
          @"detail" : @"[19条] 濮阳市绿城小学: 红领巾爱科学——濮阳市...",
          @"time" : @"15:18",
          @"unread" : @YES,
          @"mini" : @NO},
        @{@"avatar" : @"msg_avatar_03",
          @"name" : @"小熊礼品分享44群",
          @"detail" : @"[2条] A小熊家助理有有: [图片]",
          @"time" : @"15:15",
          @"unread" : @YES,
          @"mini" : @NO},
        @{@"avatar" : @"msg_avatar_04",
          @"name" : @"微信游戏",
          @"detail" : @"《饥困荒野》加入饥荒赢首发好礼",
          @"time" : @"15:09",
          @"unread" : @YES,
          @"mini" : @NO},
        @{@"avatar" : @"msg_avatar_05",
          @"name" : @"热爱分享🉐铁汁萌 C⑦ 群🈶料",
          @"detail" : @"[14条] 咔咔: 松达婴儿面霜 ‼️ 漏洞机制 68...",
          @"time" : @"14:55",
          @"unread" : @YES,
          @"mini" : @NO},
        @{@"avatar" : @"msg_avatar_06",
          @"name" : @"盒马👑粉丝群 - 濮阳万达店 22",
          @"detail" : @"[5条] 濮阳盒马真人小盒: 🌱 盒马丨世界土...",
          @"time" : @"14:43",
          @"unread" : @YES,
          @"mini" : @YES},
        @{@"avatar" : @"msg_avatar_07",
          @"name" : @"东风日产🍭李伟红（返工漏机油）",
          @"detail" : @"[未读信息]......... 厂家针对我店车主推出保养刚...",
          @"time" : @"14:33",
          @"unread" : @NO,
          @"mini" : @NO},
        @{@"avatar" : @"msg_avatar_08",
          @"name" : @"服务号",
          @"detail" : @"百世来取: 【动账提醒】188 快递红包已入账",
          @"time" : @"14:31",
          @"unread" : @YES,
          @"mini" : @NO},
        @{@"avatar" : @"msg_avatar_09",
          @"name" : @"29号-中国地质大学学生学习...",
          @"detail" : @"[14条] 朱素青: @2218001630002-雷威-软...",
          @"time" : @"13:29",
          @"unread" : @YES,
          @"mini" : @YES},
        @{@"avatar" : @"msg_avatar_10",
          @"name" : @"龙湖学习器材群",
          @"detail" : @"[2条] 龙湖一楼文具用品: 到店里了",
          @"time" : @"13:07",
          @"unread" : @YES,
          @"mini" : @NO},
    ];
    
    NSMutableArray *result = [NSMutableArray array];
    for (NSInteger i = 0; i < items.count; i++) {
        NSDictionary *item = [items objectAtIndex:i];
        TLConversation *conversation = [[TLConversation alloc] init];
        conversation.partnerID = [NSString stringWithFormat:@"demo_%02ld", (long)i];
        conversation.convType = TLConversationTypePublic;
        conversation.partnerName = [item objectForKey:@"name"];
        conversation.content = [item objectForKey:@"detail"];
        conversation.avatarPath = [item objectForKey:@"avatar"];
        conversation.date = [self p_dateWithTimeString:[item objectForKey:@"time"]];
        conversation.unreadCount = [[item objectForKey:@"unread"] boolValue] ? 1 : 0;
        conversation.remindType = TLMessageRemindTypeClosed;
        conversation.showMiniAppIcon = [[item objectForKey:@"mini"] boolValue];
        [result addObject:conversation];
    }
    return result;
}

- (NSDate *)p_dateWithTimeString:(NSString *)time
{
    NSArray *parts = [time componentsSeparatedByString:@":"];
    if (parts.count < 2) {
        return [NSDate date];
    }
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay) fromDate:[NSDate date]];
    [components setHour:[[parts objectAtIndex:0] integerValue]];
    [components setMinute:[[parts objectAtIndex:1] integerValue]];
    [components setSecond:0];
    return [calendar dateFromComponents:components];
}

//MARK: TLMessageManagerConvVCDelegate
- (void)updateConversationData
{
    // 消息列表按截图内容复刻，不再从数据库中读取示例会话
    self.data = [NSMutableArray arrayWithArray:[self p_demoConversations]];
    [self.tableView reloadData];
}

//MARK: UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.data.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    TLConversation *conversation = [self.data objectAtIndex:indexPath.row];
    TLConversationCell *cell = [tableView dequeueReusableCellWithIdentifier:@"TLConversationCell"];
    [cell setConversation:conversation];
    [cell setBottomLineStyle:indexPath.row == self.data.count - 1 ? TLCellLineStyleFill : TLCellLineStyleDefault];
    
    return cell;
}

//MARK: UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return HEIGHT_CONVERSATION_CELL;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    
    TLChatViewController *chatVC = [TLChatViewController sharedChatVC];
    
    TLConversation *conversation = [self.data objectAtIndex:indexPath.row];
    if (conversation.convType == TLConversationTypePersonal) {
        TLUser *user = [[TLFriendHelper sharedFriendHelper] getFriendInfoByUserID:conversation.partnerID];
        if (user == nil) {
            [UIAlertView bk_alertViewWithTitle:@"错误" message:@"您不存在此好友"];
            return;
        }
        [chatVC setPartner:user];
    }
    else if (conversation.convType == TLConversationTypeGroup){
        TLGroup *group = [[TLFriendHelper sharedFriendHelper] getGroupInfoByGroupID:conversation.partnerID];
        if (group == nil) {
            [UIAlertView bk_alertViewWithTitle:@"错误" message:@"您不存在该讨论组"];
            return;
        }
        [chatVC setPartner:group];
    }
    else {
        // 截图中的会话仅作为展示，不进入聊天页
        return;
    }
    [self setHidesBottomBarWhenPushed:YES];
    [self.navigationController pushViewController:chatVC animated:YES];
    [self setHidesBottomBarWhenPushed:NO];
    
    // 标为已读
    [(TLConversationCell *)[self.tableView cellForRowAtIndexPath:indexPath] markAsRead];
}

- (NSArray *)tableView:(UITableView *)tableView editActionsForRowAtIndexPath:(NSIndexPath *)indexPath
{
    TLConversation *conversation = [self.data objectAtIndex:indexPath.row];
    __weak typeof(self) weakSelf = self;
    UITableViewRowAction *delAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleDefault
                                                                         title:@"删除"
                                                                       handler:^(UITableViewRowAction *action, NSIndexPath *indexPath)
                                       {
                                           [weakSelf.data removeObjectAtIndex:indexPath.row];
                                           if (![conversation.partnerID hasPrefix:@"demo_"]) {
                                               BOOL ok = [[TLMessageManager sharedInstance] deleteConversationByPartnerID:conversation.partnerID];
                                               if (!ok) {
                                                   [UIAlertView bk_alertViewWithTitle:@"错误" message:@"从数据库中删除会话信息失败"];
                                               }
                                           }
                                           [weakSelf.tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
                                           if (self.data.count > 0 && indexPath.row == self.data.count) {
                                               NSIndexPath *lastIndexPath = [NSIndexPath indexPathForRow:indexPath.row - 1 inSection:indexPath.section];
                                               TLConversationCell *cell = [self.tableView cellForRowAtIndexPath:lastIndexPath];
                                               [cell setBottomLineStyle:TLCellLineStyleFill];
                                           }
                                       }];
    UITableViewRowAction *moreAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleDefault
                                                                          title:conversation.isRead ? @"标为未读" : @"标为已读"
                                                                        handler:^(UITableViewRowAction *action, NSIndexPath *indexPath)
                                        {
                                            TLConversationCell *cell = [tableView cellForRowAtIndexPath:indexPath];
                                            conversation.isRead ? [cell markAsUnread] : [cell markAsRead];
                                            [tableView setEditing:NO animated:YES];
                                        }];
    moreAction.backgroundColor = [UIColor colorWithRed:0.85 green:0.85 blue:0.85 alpha:1.0];
    return @[delAction, moreAction];
}

//MARK: UISearchBarDelegate
- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar
{
    [self.searchVC setFriendsData:[TLFriendHelper sharedFriendHelper].friendsData];
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault animated:YES];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText
{
    [self.tabBarController.tabBar setHidden:YES];
}

- (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar
{
    [self.tabBarController.tabBar setHidden:NO];
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleLightContent animated:YES];
}

- (void)searchBarBookmarkButtonClicked:(UISearchBar *)searchBar
{
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"语音搜索按钮" message:nil delegate:nil cancelButtonTitle:@"确定" otherButtonTitles: nil];
    [alert show];
}

//MARK: TLAddMenuViewDelegate
// 选中了addMenu的某个菜单项
- (void)addMenuView:(TLAddMenuView *)addMenuView didSelectedItem:(TLAddMenuItem *)item
{
    if (item.className.length > 0) {
        id vc = [[NSClassFromString(item.className) alloc] init];
        [self setHidesBottomBarWhenPushed:YES];
        [self.navigationController pushViewController:vc animated:YES];
        [self setHidesBottomBarWhenPushed:NO];
    }
    else {
        [UIAlertView bk_alertViewWithTitle:item.title message:@"功能暂未实现"];
    }
}

@end
