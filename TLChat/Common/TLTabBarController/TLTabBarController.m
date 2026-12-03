//
//  TLTabBarController.m
//  TLChat
//
//  Created by 李伯坤 on 16/1/23.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import "TLTabBarController.h"

@implementation TLTabBarController

- (void) viewDidLoad
{
    [super viewDidLoad];

    UIColor *tabBG = TLColor(244.0, 244.0, 244.0, 1.0);
    UIColor *tabGreen = TLColor(0.0, 198.0, 100.0, 1.0);
    UIColor *tabNormal = TLColor(25.0, 25.0, 25.0, 1.0);
    
    [self.tabBar setBackgroundColor:tabBG];
    [self.tabBar setBarTintColor:tabBG];
    [self.tabBar setTintColor:tabGreen];
    [self.tabBar setTranslucent:NO];
    
    [[UITabBarItem appearance] setTitleTextAttributes:@{NSFontAttributeName : [UIFont systemFontOfSize:10.0f],
                                                        NSForegroundColorAttributeName : tabNormal}
                                             forState:UIControlStateNormal];
    [[UITabBarItem appearance] setTitleTextAttributes:@{NSFontAttributeName : [UIFont systemFontOfSize:10.0f],
                                                        NSForegroundColorAttributeName : tabGreen}
                                             forState:UIControlStateSelected];
}

@end
