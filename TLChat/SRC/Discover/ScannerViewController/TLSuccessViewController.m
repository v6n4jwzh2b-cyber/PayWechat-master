//
//  TLSuccessViewController.m
//  TLChat
//
//  Created by Yang on 17/6/4.
//  Copyright © 2017年 李伯坤. All rights reserved.
//

#import "TLSuccessViewController.h"

@interface TLSuccessViewController ()

@end

@implementation TLSuccessViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    for (UIView *subview in [self.view.subviews copy]) {
        [subview removeFromSuperview];
    }
    self.view.backgroundColor = [UIColor whiteColor];

    // 正版截图做背景：顶部提示、商家名、按钮、Home 条都像素级还原；状态栏与金额区域已擦除
    UIImageView *bgView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"pay_success_bg"]];
    bgView.contentMode = UIViewContentModeScaleToFill;
    [self.view addSubview:bgView];
    [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.view);
    }];

    // 金额：背景图上该区域已擦白，这里按实际金额动态绘制
    // 原版位置（3x 像素）：bbox (385,598)-(777,697) → pt (128.3,199.3)-(259,232.3)
    UILabel *moneyLabel = [[UILabel alloc] init];
    {
        NSString *amount = self.money ?: @"0.00";
        UIColor *mc = [UIColor colorWithWhite:0.10 alpha:1];
        NSMutableAttributedString *as = [[NSMutableAttributedString alloc] init];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:@"¥"
                                                                attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:28 weight:UIFontWeightBold],
                                                                             NSForegroundColorAttributeName:mc,
                                                                             NSBaselineOffsetAttributeName:@(9),
                                                                             NSKernAttributeName:@(3)}]];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:amount
                                                                attributes:@{NSFontAttributeName:[UIFont fontWithName:@"Arial" size:46],
                                                                             NSForegroundColorAttributeName:mc,
                                                                             NSStrokeColorAttributeName:mc,
                                                                             NSStrokeWidthAttributeName:@(-0.5),
                                                                             NSKernAttributeName:@(-2)}]];
        moneyLabel.attributedText = as;
    }
    moneyLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:moneyLabel];
    self.moneyLbl = moneyLabel;
    [moneyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(self.view);
        make.top.mas_equalTo(190);
        make.height.mas_equalTo(60);
    }];

    // 返回商家按钮：原版 bbox (309,1998)-(860,2141) → pt (103,666)-(286.7,713.7)
    UIButton *okBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [okBtn addTarget:self action:@selector(okAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(103);
        make.top.mas_equalTo(666);
        make.width.mas_equalTo(184);
        make.height.mas_equalTo(48);
    }];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:YES];
}
-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
}
- (IBAction)okAction:(id)sender {
    [self.navigationController setNavigationBarHidden:NO animated:NO];
    [self.navigationController popToRootViewControllerAnimated:YES];
}
-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleDefault;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end
