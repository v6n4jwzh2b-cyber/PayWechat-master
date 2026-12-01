//
//  TLPayViewControllerViewController.m
//  TLChat
//
//  Created by Yang on 17/6/3.
//  Copyright © 2017年 李伯坤. All rights reserved.
//

#import "TLPayViewControllerViewController.h"
#import "YQPayKeyWordVC.h"
#import "TLSuccessViewController.h"

static NSString * const kTLPayeeNameKey = @"TLPayeeName";
static NSString * const kTLPayeeAvatarFileName = @"payee-avatar.png";

@interface TLPayViewControllerViewController () <UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITextFieldDelegate>
@property (nonatomic, strong) UIView *headerView;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UITextField *remarkField;
@end

@implementation TLPayViewControllerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"付款";

    // 完全用代码重建界面（原 xib 的静态布局不再使用）
    for (UIView *subview in [self.view.subviews copy]) {
        [subview removeFromSuperview];
    }
    self.view.backgroundColor = [UIColor colorWithRed:0.93725490196078431 green:0.93725490196078431 blue:0.95686274509803915 alpha:1];
    [self p_buildUI];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [_moneyTxt becomeFirstResponder];
}

#pragma mark - UI -
- (void)p_buildUI {
    // ===== 顶部：付款给（可编辑）+ 头像（可点击更换）=====
    UIView *headerView = [[UIView alloc] init];
    headerView.backgroundColor = [UIColor colorWithRed:0.93725490196078431 green:0.93725490196078431 blue:0.95686274509803915 alpha:1];
    [self.view addSubview:headerView];
    self.headerView = headerView;
    [headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.mas_equalTo(self.view);
        make.height.mas_equalTo(150);
    }];

    UILabel *payToLabel = [[UILabel alloc] init];
    payToLabel.text = @"付款给";
    payToLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    payToLabel.textColor = [UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1];
    [headerView addSubview:payToLabel];
    [payToLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(44);
    }];

    UITextField *payeeField = [[UITextField alloc] init];
    payeeField.text = [self p_savedPayeeName];
    payeeField.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    payeeField.textColor = [UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1];
    payeeField.borderStyle = UITextBorderStyleNone;
    payeeField.returnKeyType = UIReturnKeyDone;
    payeeField.delegate = self;
    [payeeField addTarget:self action:@selector(p_payeeNameChanged:) forControlEvents:UIControlEventEditingChanged];
    [headerView addSubview:payeeField];
    self.payeeField = payeeField;
    [payeeField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(payToLabel.mas_right).mas_offset(8);
        make.centerY.mas_equalTo(payToLabel);
        make.right.mas_lessThanOrEqualTo(headerView.mas_right).mas_offset(-84);
    }];

    UILabel *subtitleLabel = [[UILabel alloc] init];
    subtitleLabel.text = [self p_savedPayeeName];
    subtitleLabel.font = [UIFont systemFontOfSize:12];
    subtitleLabel.textColor = [UIColor colorWithRed:0.55 green:0.55 blue:0.55 alpha:1];
    [headerView addSubview:subtitleLabel];
    self.subtitleLabel = subtitleLabel;
    [subtitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(payToLabel.mas_bottom).mas_offset(8);
        make.right.mas_lessThanOrEqualTo(headerView.mas_right).mas_offset(-84);
    }];

    UIImage *savedAvatar = [self p_savedAvatar];
    UIImageView *avatarView = [[UIImageView alloc] initWithImage:savedAvatar ?: [UIImage imageNamed:@"payee-avatar"]];
    avatarView.contentMode = UIViewContentModeScaleAspectFill;
    avatarView.layer.cornerRadius = 27;
    avatarView.layer.masksToBounds = YES;
    avatarView.userInteractionEnabled = YES;
    UITapGestureRecognizer *avatarTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(p_avatarTapped)];
    [avatarView addGestureRecognizer:avatarTap];
    [headerView addSubview:avatarView];
    self.avatarView = avatarView;
    [avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-20);
        make.centerY.mas_equalTo(payToLabel.mas_bottom).mas_offset(10);
        make.width.and.height.mas_equalTo(54);
    }];

    // ===== 下方：金额 / 备注 / 付款按钮 =====
    UIView *contentView = [[UIView alloc] init];
    contentView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(headerView.mas_bottom);
        make.left.and.right.and.bottom.mas_equalTo(self.view);
    }];

    UILabel *amountTitle = [[UILabel alloc] init];
    amountTitle.text = @"付款金额";
    amountTitle.font = [UIFont systemFontOfSize:15];
    amountTitle.textColor = [UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1];
    [contentView addSubview:amountTitle];
    [amountTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(30);
    }];

    UILabel *yenLabel = [[UILabel alloc] init];
    yenLabel.text = @"¥";
    yenLabel.font = [UIFont systemFontOfSize:36 weight:UIFontWeightLight];
    yenLabel.textColor = [UIColor colorWithRed:0.1058823529 green:0.1058823529 blue:0.1058823529 alpha:1];
    [contentView addSubview:yenLabel];
    [yenLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(amountTitle.mas_bottom).mas_offset(24);
    }];

    UITextField *moneyField = [[UITextField alloc] init];
    moneyField.font = [UIFont systemFontOfSize:36 weight:UIFontWeightLight];
    moneyField.textColor = [UIColor colorWithRed:0.1058823529 green:0.1058823529 blue:0.1058823529 alpha:1];
    moneyField.borderStyle = UITextBorderStyleNone;
    moneyField.keyboardType = UIKeyboardTypeDecimalPad;
    moneyField.placeholder = @"";
    [contentView addSubview:moneyField];
    self.moneyTxt = moneyField;
    [moneyField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(yenLabel.mas_right).mas_offset(8);
        make.centerY.mas_equalTo(yenLabel);
        make.right.mas_equalTo(-20);
    }];

    UIView *line = [[UIView alloc] init];
    line.backgroundColor = [UIColor colorWithRed:0.88627450980392153 green:0.88627450980392153 blue:0.88627450980392153 alpha:1];
    [contentView addSubview:line];
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.mas_equalTo(yenLabel.mas_bottom).mas_offset(20);
        make.height.mas_equalTo(0.6);
    }];

    UITextField *remarkField = [[UITextField alloc] init];
    remarkField.placeholder = @"添加备注";
    remarkField.font = [UIFont systemFontOfSize:14];
    remarkField.textColor = [UIColor colorWithRed:0.34509803921568627 green:0.42352941176470588 blue:0.58823529411764708 alpha:1];
    remarkField.borderStyle = UITextBorderStyleNone;
    [contentView addSubview:remarkField];
    self.remarkField = remarkField;
    [remarkField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.mas_equalTo(line.mas_bottom).mas_offset(14);
    }];

    UIButton *payButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [payButton setTitle:@"付款" forState:UIControlStateNormal];
    [payButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    payButton.backgroundColor = [UIColor colorWithRed:0.10196078431372549 green:0.67843137254901964 blue:0.098039215686274508 alpha:1];
    payButton.layer.cornerRadius = 5;
    [payButton addTarget:self action:@selector(payAction:) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:payButton];
    self.payBtn = payButton;
    [payButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.bottom.mas_equalTo(-30);
        make.height.mas_equalTo(50);
    }];
}

#pragma mark - Events -
- (void)p_payeeNameChanged:(UITextField *)textField {
    NSString *name = textField.text ?: @"";
    self.subtitleLabel.text = name.length > 0 ? name : @"收款人";
    [[NSUserDefaults standardUserDefaults] setObject:name forKey:kTLPayeeNameKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void)p_avatarTapped {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.delegate = self;
    picker.allowsEditing = YES;
    [self presentViewController:picker animated:YES completion:nil];
}

#pragma mark - UIImagePickerControllerDelegate -
- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info {
    UIImage *image = info[UIImagePickerControllerEditedImage] ?: info[UIImagePickerControllerOriginalImage];
    if (image) {
        self.avatarView.image = image;
        [self p_saveAvatar:image];
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - Persistence -
- (NSString *)p_savedPayeeName {
    NSString *name = [[NSUserDefaults standardUserDefaults] stringForKey:kTLPayeeNameKey];
    return name.length > 0 ? name : @"泰州盈捷餐饮";
}

- (NSString *)p_avatarPath {
    NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [documents stringByAppendingPathComponent:kTLPayeeAvatarFileName];
}

- (UIImage *)p_savedAvatar {
    return [UIImage imageWithContentsOfFile:[self p_avatarPath]];
}

- (void)p_saveAvatar:(UIImage *)image {
    NSData *data = UIImagePNGRepresentation(image);
    if (!data) {
        return;
    }
    [data writeToFile:[self p_avatarPath] atomically:YES];
}

#pragma mark - Pay -
- (IBAction)payAction:(id)sender {
    if (_moneyTxt.text.floatValue <= 0) {
        [SVProgressHUD showErrorWithStatus:@"请输入付款金额"];
        return;
    }
    __block id vc = self.navigationController.rootViewController;
    [[YQPayKeyWordVC alloc] showInViewController:self money:_moneyTxt.text.floatValue completed:^(CGFloat money) {
        NSLog(@"input ok %.2f", money);
        [vc setHidesBottomBarWhenPushed:YES];
        [SVProgressHUD showWithStatus:@"微信支付..."];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [SVProgressHUD dismiss];
            TLSuccessViewController *successVC = [TLSuccessViewController new];
            successVC.money = [NSString stringWithFormat:@"%.2f", money];
            [[vc navigationController] pushViewController:successVC animated:YES];
            [vc setHidesBottomBarWhenPushed:NO];
        });
    }];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end
