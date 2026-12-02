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

    // 正版：绿色小图标 + “支付成功”同一行，整体居中
    UIView *successRow = [[UIView alloc] init];
    [self.view addSubview:successRow];
    [successRow mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.view);
        make.top.mas_equalTo(65);
        make.height.mas_equalTo(20);
    }];

    UIImageView *checkView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"paySuccessCheck"]];
    checkView.contentMode = UIViewContentModeScaleAspectFit;
    [successRow addSubview:checkView];
    [checkView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.centerY.mas_equalTo(successRow);
        make.width.and.height.mas_equalTo(20);
    }];

    UIColor *green = [UIColor colorWithRed:0.10196078431372549 green:0.67843137254901964 blue:0.098039215686274508 alpha:1];
    UILabel *successLabel = [[UILabel alloc] init];
    successLabel.text = @"支付成功";
    successLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    successLabel.textColor = green;
    [successRow addSubview:successLabel];
    [successLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(checkView.mas_right).mas_offset(5);
        make.centerY.mas_equalTo(successRow);
        make.right.mas_equalTo(0);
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
        make.top.mas_equalTo(155);
    }];

    // 金额
    UILabel *moneyLabel = [[UILabel alloc] init];
    // 正版：¥ 细体偏小、数字粗体更大，二者之间留空隙
    {
        NSString *amount = self.money ?: @"0.00";
        UIColor *mc = [UIColor colorWithWhite:0.10 alpha:1];
        NSMutableAttributedString *as = [[NSMutableAttributedString alloc] init];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:@"¥"
                                                                attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:24 weight:UIFontWeightLight],
                                                                             NSForegroundColorAttributeName:mc,
                                                                             NSKernAttributeName:@(4)}]];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:amount
                                                                attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:44 weight:UIFontWeightBold],
                                                                             NSForegroundColorAttributeName:mc}]];
        moneyLabel.attributedText = as;
    }
    moneyLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:moneyLabel];
    self.moneyLbl = moneyLabel;
    [moneyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(self.view);
        make.top.mas_equalTo(nameLabel.mas_bottom).mas_offset(21);
    }];

    // 返回商家按钮
    UIButton *okBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [okBtn setTitle:@"返回商家" forState:UIControlStateNormal];
    [okBtn setTitleColor:[UIColor colorWithWhite:0.2 alpha:1] forState:UIControlStateNormal];
    okBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    okBtn.backgroundColor = [UIColor colorWithRed:242/255.0 green:242/255.0 blue:242/255.0 alpha:1];
    okBtn.layer.cornerRadius = 8;
    [okBtn addTarget:self action:@selector(okAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.view);
        make.bottom.mas_equalTo(-131);
        make.width.mas_equalTo(183);
        make.height.mas_equalTo(47);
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
