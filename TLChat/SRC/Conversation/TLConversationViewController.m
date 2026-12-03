//
//  TLConversationViewController.m
//  TLChat
//
//  Created by 李伯坤 on 16/1/23.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import "TLConversationViewController.h"
#import "TLConversationViewController+Delegate.h"
#import "TLSearchController.h"
#import "TLFriendHelper.h"
#import <AFNetworking.h>

#import "TLMessageManager+ConversationRecord.h"

@interface TLConversationViewController ()

@property (nonatomic, strong) UIImageView *scrollTopView;

@property (nonatomic, strong) TLSearchController *searchController;

@property (nonatomic, strong) TLAddMenuView *addMenuView;

@property (nonatomic, strong) UILabel *navTitleLabel;

@end

@implementation TLConversationViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.navigationItem setTitle:@"微信"];
    
    [self p_initUI];        // 初始化界面UI
    [self registerCellClass];
    
    [[TLMessageManager sharedInstance] setConversationDelegate:self];
   
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(networkStatusChange:) name:AFNetworkingReachabilityDidChangeNotification object:nil];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    [self p_applyNavigationStyle];
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault animated:NO];
    
    //TODO: 临时写法
    [self updateConversationData];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    if (self.addMenuView.isShow) {
        [self.addMenuView dismiss];
    }
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleLightContent animated:NO];
}

#pragma mark - Event Response
- (void)rightBarButtonDown:(UIBarButtonItem *)sender
{
    if (self.addMenuView.isShow) {
        [self.addMenuView dismiss];
    }
    else {
        [self.addMenuView showInView:self.navigationController.view];
    }
}

- (void)searchButtonDown:(UIBarButtonItem *)sender
{
    [self.searchVC setFriendsData:[TLFriendHelper sharedFriendHelper].friendsData];
    [self setHidesBottomBarWhenPushed:YES];
    [self.navigationController pushViewController:self.searchVC animated:YES];
    [self setHidesBottomBarWhenPushed:NO];
}

// 网络情况改变
- (void)networkStatusChange:(NSNotification *)noti
{
    AFNetworkReachabilityStatus status = [noti.userInfo[@"AFNetworkingReachabilityNotificationStatusItem"] longValue];
    NSString *title = @"微信";
    switch (status) {
        case AFNetworkReachabilityStatusReachableViaWiFi:
        case AFNetworkReachabilityStatusReachableViaWWAN:
        case AFNetworkReachabilityStatusUnknown:
            break;
        case AFNetworkReachabilityStatusNotReachable:
            title = @"微信(未连接)";
            break;
        default:
            break;
    }
    [self.navigationItem setTitle:title];
    [self.navTitleLabel setText:title];
}

#pragma mark - Private Methods -
- (void)p_initUI
{
    [self.tableView setBackgroundColor:[UIColor whiteColor]];
    [self.tableView setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    [self.tableView setTableHeaderView:nil];
    [self.tableView addSubview:self.scrollTopView];
    [self.scrollTopView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.tableView);
        make.bottom.mas_equalTo(self.tableView.mas_top).mas_offset(-35);
    }];
    
    self.navigationItem.titleView = self.navTitleLabel;
    
    UIImage *addImage = [[UIImage imageNamed:@"nav_add_msg"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    UIImage *searchImage = [[UIImage imageNamed:@"nav_search_msg"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    UIBarButtonItem *addItem = [[UIBarButtonItem alloc] initWithImage:addImage style:UIBarButtonItemStylePlain target:self action:@selector(rightBarButtonDown:)];
    UIBarButtonItem *searchItem = [[UIBarButtonItem alloc] initWithImage:searchImage style:UIBarButtonItemStylePlain target:self action:@selector(searchButtonDown:)];
    UIBarButtonItem *spaceItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil];
    [spaceItem setWidth:6.0f];
    // rightBarButtonItems 从右向左排列：加号在最右，搜索在其左侧
    [self.navigationItem setRightBarButtonItems:@[addItem, spaceItem, searchItem]];
}

- (void)p_applyNavigationStyle
{
    UINavigationBar *bar = self.navigationController.navigationBar;
    UIColor *navColor = TLColor(237.0, 237.0, 237.0, 1.0);
    [bar setBarTintColor:navColor];
    [bar setTintColor:[UIColor blackColor]];
    [bar setTranslucent:NO];
    [bar setBackgroundImage:[self p_imageWithColor:navColor] forBarMetrics:UIBarMetricsDefault];
    [bar setShadowImage:[UIImage new]];
    [bar setTitleTextAttributes:@{NSForegroundColorAttributeName : TLColor(20.0, 20.0, 20.0, 1.0),
                                  NSFontAttributeName : [UIFont systemFontOfSize:17.0f weight:UIFontWeightMedium]}];
}

- (UIImage *)p_imageWithColor:(UIColor *)color
{
    CGRect rect = CGRectMake(0.0f, 0.0f, 1.0f, 1.0f);
    UIGraphicsBeginImageContextWithOptions(rect.size, NO, 0.0f);
    [color setFill];
    UIRectFill(rect);
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

#pragma mark - Getter -
- (UILabel *)navTitleLabel
{
    if (_navTitleLabel == nil) {
        _navTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 200, 44)];
        [_navTitleLabel setTextAlignment:NSTextAlignmentCenter];
        [_navTitleLabel setFont:[UIFont systemFontOfSize:17.0f weight:UIFontWeightMedium]];
        [_navTitleLabel setTextColor:TLColor(20.0, 20.0, 20.0, 1.0)];
        [_navTitleLabel setText:@"微信"];
    }
    return _navTitleLabel;
}

- (TLSearchController *) searchController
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

- (TLFriendSearchViewController *) searchVC
{
    if (_searchVC == nil) {
        _searchVC = [[TLFriendSearchViewController alloc] init];
    }
    return _searchVC;
}

- (UIImageView *)scrollTopView
{
    if (_scrollTopView == nil) {
        _scrollTopView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"conv_wechat_icon"]];
    }
    return _scrollTopView;
}

- (TLAddMenuView *)addMenuView
{
    if (_addMenuView == nil) {
        _addMenuView = [[TLAddMenuView alloc] init];
        [_addMenuView setDelegate:self];
    }
    return _addMenuView;
}

@end
