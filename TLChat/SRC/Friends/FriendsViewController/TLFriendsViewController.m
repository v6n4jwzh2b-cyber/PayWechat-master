//
//  TLFriendsViewController.m
//  TLChat
//
//  Created by 李伯坤 on 16/1/23.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import "TLFriendsViewController.h"
#import "TLFriendsViewController+Delegate.h"
#import "TLSearchController.h"

#import "TLAddFriendViewController.h"

// 虚拟人物管理界面（实现在本文件底部，避免新增文件改动 Xcode 工程）
@interface TLVirtualPersonListViewController : UIViewController
@end
@interface TLVirtualPersonEditViewController : UIViewController
@property (nonatomic, strong) NSMutableDictionary *friendDict;
@property (nonatomic, assign) BOOL isNew;
@property (nonatomic, assign) BOOL isMe;
@end
@interface TLVirtualChatEditViewController : UIViewController
@property (nonatomic, copy) NSString *text;
@property (nonatomic, copy) void (^onSave)(NSString *text);
@end

@interface TLFriendsViewController ()

@property (nonatomic, strong) UILabel *footerLabel;

@property (nonatomic, strong) TLFriendHelper *friendHelper;

@property (nonatomic, strong) TLSearchController *searchController;

@end

@implementation TLFriendsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.navigationItem setTitle:@"通讯录"];
    
    [self p_initUI];        // 初始化界面UI
    [self registerCellClass];
    
    self.friendHelper = [TLFriendHelper sharedFriendHelper];      // 初始化好友数据业务类
    self.data = self.friendHelper.data;
    self.sectionHeaders = self.friendHelper.sectionHeaders;
    [self.footerLabel setText:[NSString stringWithFormat:@"%ld位联系人", (long)self.friendHelper.friendCount]];
    
    __weak typeof(self) weakSelf = self;
    [self.friendHelper setDataChangedBlock:^(NSMutableArray *data, NSMutableArray *headers, NSInteger friendCount) {
        weakSelf.data = data;
        weakSelf.sectionHeaders = headers;
        [weakSelf.footerLabel setText:[NSString stringWithFormat:@"%ld位联系人", (long)friendCount]];
        [weakSelf.tableView reloadData];
    }];
}

#pragma mark - Event Response -
- (void)rightBarButtonDown:(UIBarButtonItem *)sender
{
    TLVirtualPersonListViewController *listVC = [[TLVirtualPersonListViewController alloc] init];
    [self setHidesBottomBarWhenPushed:YES];
    [self.navigationController pushViewController:listVC animated:YES];
    [self setHidesBottomBarWhenPushed:NO];
}

#pragma mark - Private Methods -
- (void)p_initUI
{
    [self.tableView setLayoutMargins:UIEdgeInsetsMake(0, 10, 0, 0)];
    [self.tableView setSeparatorInset:UIEdgeInsetsMake(0, 10, 0, 0)];
    [self.tableView setSeparatorColor:[UIColor colorGrayLine]];
    [self.tableView setBackgroundColor:[UIColor whiteColor]];
    [self.tableView setSectionIndexBackgroundColor:[UIColor clearColor]];
    [self.tableView setSectionIndexColor:[UIColor colorBlackForNavBar]];
    [self.tableView setTableHeaderView:self.searchController.searchBar];
    
    [self.tableView setTableFooterView:self.footerLabel];
    
    UIBarButtonItem *rightBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"nav_add_friend"] style:UIBarButtonItemStyleDone target:self action:@selector(rightBarButtonDown:)];
    [self.navigationItem setRightBarButtonItem:rightBarButtonItem];
}

#pragma mark - Getter -
- (TLSearchController *)searchController
{
    if (_searchController == nil) {
        _searchController = [[TLSearchController alloc] initWithSearchResultsController:self.searchVC];
        [_searchController setSearchResultsUpdater:self.searchVC];
        [_searchController.searchBar setPlaceholder:@"搜索"];
        [_searchController.searchBar setDelegate:self];
        [_searchController setShowVoiceButton:YES];
    }
    return _searchController;
}

- (TLFriendSearchViewController *)searchVC
{
    if (_searchVC == nil) {
        _searchVC = [[TLFriendSearchViewController alloc] init];
    }
    return _searchVC;
}

- (UILabel *)footerLabel
{
    if (_footerLabel == nil) {
        _footerLabel= [[UILabel alloc] initWithFrame:CGRectMake(0, 0, WIDTH_SCREEN, 50.0f)];
        [_footerLabel setTextAlignment:NSTextAlignmentCenter];
        [_footerLabel setFont:[UIFont systemFontOfSize:17.0f]];
        [_footerLabel setTextColor:[UIColor grayColor]];
    }
    return _footerLabel;
}

@end


#pragma mark - TLVirtualPersonListViewController -
@interface TLVirtualPersonListViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSArray *friends;
@end

@implementation TLVirtualPersonListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.navigationItem setTitle:@"虚拟人物管理"];
    self.view.backgroundColor = [UIColor colorGrayBG];
    [self.view addSubview:self.tableView];
    UIBarButtonItem *addItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(p_addPerson)];
    [self.navigationItem setRightBarButtonItem:addItem];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.view);
    }];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.friends = [TLVirtualManager virtualFriends];
    [self.tableView reloadData];
}

- (void)p_addPerson {
    TLVirtualPersonEditViewController *editVC = [[TLVirtualPersonEditViewController alloc] init];
    editVC.isNew = YES;
    [self.navigationController pushViewController:editVC animated:YES];
}

#pragma mark UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return 1;
    }
    return self.friends.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellID = @"VirtualPersonCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellID];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellID];
    }
    NSString *name = nil;
    NSString *avatarPath = nil;
    if (indexPath.section == 0) {
        name = [NSString stringWithFormat:@"%@（我）", [TLUserHelper sharedHelper].user.nikeName];
        avatarPath = [TLVirtualManager meAvatarPath];
    }
    else {
        NSDictionary *friend = [self.friends objectAtIndex:indexPath.row];
        name = [friend objectForKey:@"name"];
        NSString *avatar = [friend objectForKey:@"avatar"];
        if (avatar.length > 0) {
            avatarPath = [[TLVirtualManager avatarDir] stringByAppendingPathComponent:avatar];
        }
    }
    cell.textLabel.text = name.length > 0 ? name : @"未命名";
    UIImage *avatarImage = avatarPath.length > 0 ? [UIImage imageWithContentsOfFile:avatarPath] : nil;
    if (!avatarImage) {
        avatarImage = [UIImage imageNamed:DEFAULT_AVATAR_PATH];
    }
    cell.imageView.image = avatarImage;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"我自己" : @"虚拟好友";
}

#pragma mark UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    TLVirtualPersonEditViewController *editVC = [[TLVirtualPersonEditViewController alloc] init];
    if (indexPath.section == 0) {
        editVC.isMe = YES;
    }
    else {
        editVC.friendDict = [[self.friends objectAtIndex:indexPath.row] mutableCopy];
    }
    [self.navigationController pushViewController:editVC animated:YES];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.dataSource = self;
        _tableView.delegate = self;
        _tableView.backgroundColor = [UIColor clearColor];
    }
    return _tableView;
}

@end


#pragma mark - TLVirtualPersonEditViewController -
@interface TLVirtualPersonEditViewController () <UITableViewDataSource, UITableViewDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic, strong) UITableView *tableView;
@end

@implementation TLVirtualPersonEditViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.view);
    }];
    if (self.isNew) {
        [self.navigationItem setTitle:@"添加虚拟人物"];
        self.friendDict = [@{@"id": [TLVirtualManager nextFriendID], @"name": @"", @"avatar": @"", @"chat": @[]} mutableCopy];
    }
    else if (self.isMe) {
        [self.navigationItem setTitle:@"编辑我自己"];
    }
    else {
        [self.navigationItem setTitle:@"编辑虚拟人物"];
    }
    if (!self.isMe) {
        UIBarButtonItem *saveItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave target:self action:@selector(p_save)];
        [self.navigationItem setRightBarButtonItem:saveItem];
    }
}

- (void)p_save {
    if (self.isMe) {
        [self.navigationController popViewControllerAnimated:YES];
        return;
    }
    if (self.friendDict) {
        NSMutableArray *friends = [[TLVirtualManager virtualFriends] mutableCopy];
        NSString *fid = [self.friendDict objectForKey:@"id"];
        NSInteger index = -1;
        for (NSInteger i = 0; i < friends.count; i++) {
            NSDictionary *f = [friends objectAtIndex:i];
            if ([[f objectForKey:@"id"] isEqualToString:fid]) {
                index = i;
                break;
            }
        }
        if (index >= 0) {
            [friends replaceObjectAtIndex:index withObject:self.friendDict];
        }
        else {
            [friends addObject:self.friendDict];
        }
        [TLVirtualManager saveVirtualFriends:friends];
    }
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)p_deletePerson {
    __weak typeof(self) weakSelf = self;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"删除这个虚拟人物？" message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"删除" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        NSMutableArray *friends = [[TLVirtualManager virtualFriends] mutableCopy];
        NSMutableArray *toRemove = [NSMutableArray array];
        for (NSDictionary *f in friends) {
            if ([[f objectForKey:@"id"] isEqualToString:[weakSelf.friendDict objectForKey:@"id"]]) {
                [toRemove addObject:f];
            }
        }
        [friends removeObjectsInArray:toRemove];
        [TLVirtualManager saveVirtualFriends:friends];
        [weakSelf.navigationController popViewControllerAnimated:YES];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)p_editName {
    NSString *currentName = self.isMe ? [TLUserHelper sharedHelper].user.nikeName : [self.friendDict objectForKey:@"name"];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"名字" message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.text = currentName;
        textField.placeholder = @"请输入名字";
    }];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"保存" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *name = alert.textFields.firstObject.text;
        if (weakSelf.isMe) {
            [[TLUserHelper sharedHelper] updateName:name];
        }
        else {
            [weakSelf.friendDict setObject:(name ?: @"") forKey:@"name"];
        }
        [weakSelf.tableView reloadData];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)p_editChat {
    NSArray *lines = [self.friendDict objectForKey:@"chat"] ?: @[];
    TLVirtualChatEditViewController *chatEditVC = [[TLVirtualChatEditViewController alloc] init];
    chatEditVC.text = [TLVirtualManager chatTextFromLines:lines];
    __weak typeof(self) weakSelf = self;
    chatEditVC.onSave = ^(NSString *text) {
        [weakSelf.friendDict setObject:[TLVirtualManager parseChatText:text] forKey:@"chat"];
        [weakSelf.tableView reloadData];
    };
    [self.navigationController pushViewController:chatEditVC animated:YES];
}

- (void)p_pickAvatar {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.allowsEditing = YES;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

#pragma mark UIImagePickerControllerDelegate
- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info {
    UIImage *image = [info objectForKey:UIImagePickerControllerEditedImage] ?: [info objectForKey:UIImagePickerControllerOriginalImage];
    __weak typeof(self) weakSelf = self;
    [picker dismissViewControllerAnimated:YES completion:^{
        if (weakSelf.isMe) {
            [[TLUserHelper sharedHelper] updateAvatar:image];
        }
        else {
            NSString *fileName = [TLVirtualManager saveAvatarImage:image withKey:[weakSelf.friendDict objectForKey:@"id"]];
            if (fileName.length > 0) {
                [weakSelf.friendDict setObject:fileName forKey:@"avatar"];
            }
        }
        [weakSelf.tableView reloadData];
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.isMe ? 2 : 4;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellID = @"EditCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellID];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:cellID];
    }
    cell.textLabel.text = @"";
    cell.detailTextLabel.text = @"";
    cell.imageView.image = nil;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    if (indexPath.section == 0) {
        cell.textLabel.text = @"头像";
        NSString *avatarPath = nil;
        if (self.isMe) {
            avatarPath = [TLVirtualManager meAvatarPath];
        }
        else {
            NSString *avatar = [self.friendDict objectForKey:@"avatar"];
            if (avatar.length > 0) {
                avatarPath = [[TLVirtualManager avatarDir] stringByAppendingPathComponent:avatar];
            }
        }
        UIImage *img = avatarPath.length > 0 ? [UIImage imageWithContentsOfFile:avatarPath] : nil;
        cell.imageView.image = img ?: [UIImage imageNamed:DEFAULT_AVATAR_PATH];
    }
    else if (indexPath.section == 1) {
        cell.textLabel.text = @"名字";
        cell.detailTextLabel.text = self.isMe ? [TLUserHelper sharedHelper].user.nikeName : [self.friendDict objectForKey:@"name"];
    }
    else if (indexPath.section == 2) {
        cell.textLabel.text = @"对话内容";
        NSArray *lines = [self.friendDict objectForKey:@"chat"] ?: @[];
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu 条", (unsigned long)lines.count];
    }
    else if (indexPath.section == 3) {
        cell.textLabel.text = @"删除这个人物";
        cell.textLabel.textColor = [UIColor redColor];
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    return cell;
}

#pragma mark UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return indexPath.section == 0 ? 70 : 50;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    if (indexPath.section == 0) {
        [self p_pickAvatar];
    }
    else if (indexPath.section == 1) {
        [self p_editName];
    }
    else if (indexPath.section == 2) {
        [self p_editChat];
    }
    else if (indexPath.section == 3) {
        [self p_deletePerson];
    }
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.dataSource = self;
        _tableView.delegate = self;
        _tableView.backgroundColor = [UIColor clearColor];
    }
    return _tableView;
}

@end


#pragma mark - TLVirtualChatEditViewController -
@interface TLVirtualChatEditViewController () <UITextViewDelegate>
@property (nonatomic, strong) UITextView *textView;
@end

@implementation TLVirtualChatEditViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.navigationItem setTitle:@"对话内容"];
    self.view.backgroundColor = [UIColor colorGrayBG];
    [self.navigationItem setRightBarButtonItem:[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave target:self action:@selector(p_save)]];

    UILabel *tip = [[UILabel alloc] init];
    tip.text = @"每行一条消息。以「我:」开头表示自己发的，其余为对方发的。";
    tip.font = [UIFont systemFontOfSize:13];
    tip.textColor = [UIColor grayColor];
    tip.numberOfLines = 0;
    [self.view addSubview:tip];
    [tip mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(84);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
    }];

    [self.view addSubview:self.textView];
    [self.textView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(tip.mas_bottom).mas_offset(12);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.bottom.mas_equalTo(self.view.mas_bottom).mas_offset(-20);
    }];
    self.textView.text = self.text;
}

- (void)p_save {
    if (self.onSave) {
        self.onSave(self.textView.text);
    }
    [self.navigationController popViewControllerAnimated:YES];
}

- (UITextView *)textView {
    if (!_textView) {
        _textView = [[UITextView alloc] init];
        _textView.font = [UIFont systemFontOfSize:16];
        _textView.backgroundColor = [UIColor whiteColor];
        _textView.layer.cornerRadius = 6;
        _textView.layer.masksToBounds = YES;
        _textView.textContainerInset = UIEdgeInsetsMake(12, 10, 12, 10);
    }
    return _textView;
}

@end
