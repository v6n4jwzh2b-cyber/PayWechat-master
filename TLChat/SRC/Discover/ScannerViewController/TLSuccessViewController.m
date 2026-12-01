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

    // 绿色勾（纯图标，不带文字，避免出现两次“支付成功”）
    UIImageView *checkView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"paySuccessCheck"]];
    checkView.contentMode = UIViewContentModeScaleAspectFit;
    [self.view addSubview:checkView];
    [checkView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.view);
        make.top.mas_equalTo(100);
        make.width.and.height.mas_equalTo(60);
    }];

    UILabel *successLabel = [[UILabel alloc] init];
    successLabel.text = @"支付成功";
    successLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    successLabel.textColor = [UIColor colorWithRed:0.10196078431372549 green:0.67843137254901964 blue:0.098039215686274508 alpha:1];
    [self.view addSubview:successLabel];
    [successLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.view);
        make.top.mas_equalTo(checkView.mas_bottom).mas_offset(2);
    }];

    // 商家名
    UILabel *nameLabel = [[UILabel alloc] init];
    nameLabel.text = self.payeeName.length > 0 ? self.payeeName : @"泰州盈捷餐饮";
    nameLabel.font = [UIFont systemFontOfSize:14];
    nameLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1];
    nameLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:nameLabel];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(self.view);
        make.top.mas_equalTo(successLabel.mas_bottom).mas_offset(44);
    }];

    // 金额
    UILabel *moneyLabel = [[UILabel alloc] init];
    moneyLabel.text = [NSString stringWithFormat:@"¥%@", self.money ?: @"0.00"];
    moneyLabel.font = [UIFont systemFontOfSize:40 weight:UIFontWeightMedium];
    moneyLabel.textColor = [UIColor colorWithWhite:0.11 alpha:1];
    moneyLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:moneyLabel];
    self.moneyLbl = moneyLabel;
    [moneyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(self.view);
        make.top.mas_equalTo(nameLabel.mas_bottom).mas_offset(8);
    }];

    // 返回商家按钮
    UIButton *okBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [okBtn setTitle:@"返回商家" forState:UIControlStateNormal];
    [okBtn setTitleColor:[UIColor colorWithWhite:0.2 alpha:1] forState:UIControlStateNormal];
    okBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    okBtn.backgroundColor = [UIColor colorWithRed:0.94509803921568625 green:0.94509803921568625 blue:0.95686274509803915 alpha:1];
    okBtn.layer.cornerRadius = 6;
    [okBtn addTarget:self action:@selector(okAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(24);
        make.right.mas_equalTo(-24);
        make.bottom.mas_equalTo(-90);
        make.height.mas_equalTo(46);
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
