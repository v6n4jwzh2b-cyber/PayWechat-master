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
@property (nonatomic, strong) UITextField *remarkField;
@property (nonatomic, strong) UILabel *amountLabel;
@property (nonatomic, strong) UILabel *paidHintLabel;
@property (nonatomic, strong) NSMutableString *amountText;
@property (nonatomic, strong) UIView *keypadView;
@end

@implementation TLPayViewControllerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"向商家付款";
    // 自绘白色顶栏，状态栏文字改黑色
    self.statusBarStyle = UIStatusBarStyleDefault;

    // 完全用代码重建界面（原 xib 的静态布局不再使用）
    for (UIView *subview in [self.view.subviews copy]) {
        [subview removeFromSuperview];
    }
    self.view.backgroundColor = [self p_pageGreen];
    self.amountText = [NSMutableString string];
    [self p_buildUI];
    [self p_updatePayButton];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:NO];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:NO];
}

#pragma mark - Colors -
- (UIColor *)p_pageGreen {
    return [UIColor colorWithRed:0.8784313725490196 green:0.9411764705882353 blue:0.9058823529411765 alpha:1];
}

- (UIColor *)pPayGreen {
    return [UIColor colorWithRed:0.10196078431372549 green:0.67843137254901964 blue:0.098039215686274508 alpha:1];
}

#pragma mark - UI -
- (void)p_buildUI {
    // ===== 自绘白色顶栏（返回 + 标题），系统导航栏已隐藏 =====
    UIView *navBar = [[UIView alloc] init];
    navBar.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:navBar];
    [navBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.mas_equalTo(self.view);
        make.height.mas_equalTo(88);
    }];

    UIButton *backButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [backButton setTitle:@"‹" forState:UIControlStateNormal];
    [backButton setTitleColor:[UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1] forState:UIControlStateNormal];
    backButton.titleLabel.font = [UIFont systemFontOfSize:34 weight:UIFontWeightLight];
    [backButton addTarget:self action:@selector(p_back) forControlEvents:UIControlEventTouchUpInside];
    [navBar addSubview:backButton];
    [backButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(8);
        make.bottom.mas_equalTo(-6);
        make.width.mas_equalTo(44);
        make.height.mas_equalTo(44);
    }];

    UILabel *navTitle = [[UILabel alloc] init];
    navTitle.text = @"向商家付款";
    navTitle.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    navTitle.textColor = [UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1];
    navTitle.textAlignment = NSTextAlignmentCenter;
    [navBar addSubview:navTitle];
    [navTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(navBar);
        make.bottom.mas_equalTo(-14);
    }];

    // 右上角模拟小程序胶囊按钮
    UIView *capsule = [[UIView alloc] init];
    capsule.layer.cornerRadius = 15;
    capsule.layer.borderWidth = 0.5;
    capsule.layer.borderColor = [UIColor colorWithWhite:0.85 alpha:1].CGColor;
    capsule.backgroundColor = [UIColor whiteColor];
    [navBar addSubview:capsule];
    [capsule mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-12);
        make.bottom.mas_equalTo(-10);
        make.width.mas_equalTo(78);
        make.height.mas_equalTo(30);
    }];
    UIView *dot1 = [[UIView alloc] init];
    dot1.backgroundColor = [UIColor colorWithWhite:0.3 alpha:1];
    dot1.layer.cornerRadius = 2;
    [capsule addSubview:dot1];
    [dot1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(14);
        make.centerY.mas_equalTo(capsule);
        make.width.and.height.mas_equalTo(4);
    }];
    UIView *dot2 = [[UIView alloc] init];
    dot2.backgroundColor = [UIColor colorWithWhite:0.3 alpha:1];
    dot2.layer.cornerRadius = 2;
    [capsule addSubview:dot2];
    [dot2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(dot1.mas_right).mas_offset(8);
        make.centerY.mas_equalTo(capsule);
        make.width.and.height.mas_equalTo(4);
    }];

    // ===== 顶部：商家头像 + 可编辑名字 =====
    UIView *headerView = [[UIView alloc] init];
    headerView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:headerView];
    self.headerView = headerView;
    [headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(navBar.mas_bottom);
        make.left.and.right.mas_equalTo(self.view);
        make.height.mas_equalTo(72);
    }];

    UIImage *savedAvatar = [self p_savedAvatar];
    UIImageView *avatarView = [[UIImageView alloc] initWithImage:savedAvatar ?: [UIImage imageNamed:@"payee-avatar"]];
    avatarView.contentMode = UIViewContentModeScaleAspectFill;
    avatarView.layer.cornerRadius = 23;
    avatarView.layer.masksToBounds = YES;
    avatarView.userInteractionEnabled = YES;
    UITapGestureRecognizer *avatarTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(p_avatarTapped)];
    [avatarView addGestureRecognizer:avatarTap];
    [headerView addSubview:avatarView];
    self.avatarView = avatarView;
    [avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(24);
        make.top.mas_equalTo(12);
        make.width.and.height.mas_equalTo(46);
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
        make.left.mas_equalTo(avatarView.mas_right).mas_offset(12);
        make.centerY.mas_equalTo(avatarView);
        make.right.mas_lessThanOrEqualTo(headerView.mas_right).mas_offset(-20);
    }];

    // ===== 底部：自定义数字键盘 =====
    UIView *keypadView = [[UIView alloc] init];
    keypadView.backgroundColor = [UIColor colorWithRed:0.96470588235294119 green:0.96470588235294119 blue:0.97254901960784312 alpha:1];
    [self.view addSubview:keypadView];
    self.keypadView = keypadView;
    [keypadView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(self.view);
        make.bottom.mas_equalTo(self.view.mas_bottom);
        make.height.mas_equalTo(216);
    }];
    [self p_buildKeypad:keypadView];

    // ===== 中间：消费金额卡片 / 备注卡片 / 实付金额 =====
    UIView *contentView = [[UIView alloc] init];
    contentView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(headerView.mas_bottom);
        make.left.and.right.mas_equalTo(self.view);
        make.bottom.mas_equalTo(keypadView.mas_top);
    }];

    UIView *amountCard = [[UIView alloc] init];
    amountCard.backgroundColor = [UIColor whiteColor];
    amountCard.layer.cornerRadius = 8;
    [contentView addSubview:amountCard];
    [amountCard mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.mas_equalTo(6);
        make.height.mas_equalTo(124);
    }];

    UILabel *amountTitle = [[UILabel alloc] init];
    amountTitle.text = @"消费金额";
    amountTitle.font = [UIFont systemFontOfSize:13];
    amountTitle.textColor = [UIColor colorWithRed:0.20 green:0.20 blue:0.20 alpha:1];
    [amountCard addSubview:amountTitle];
    [amountTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(14);
    }];

    UILabel *yenLabel = [[UILabel alloc] init];
    yenLabel.text = @"¥";
    yenLabel.font = [UIFont systemFontOfSize:26 weight:UIFontWeightLight];
    yenLabel.textColor = [UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1];
    [amountCard addSubview:yenLabel];
    [yenLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(amountTitle.mas_bottom).mas_offset(26);
    }];

    UILabel *amountLabel = [[UILabel alloc] init];
    amountLabel.font = [UIFont systemFontOfSize:28 weight:UIFontWeightLight];
    amountLabel.text = @"请输入";
    amountLabel.textColor = [UIColor colorWithRed:0.75 green:0.75 blue:0.75 alpha:1];
    [amountCard addSubview:amountLabel];
    self.amountLabel = amountLabel;
    [amountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(yenLabel.mas_right).mas_offset(10);
        make.centerY.mas_equalTo(yenLabel);
        make.right.mas_lessThanOrEqualTo(amountCard.mas_right).mas_offset(-16);
    }];

    UIView *remarkCard = [[UIView alloc] init];
    remarkCard.backgroundColor = [UIColor whiteColor];
    remarkCard.layer.cornerRadius = 8;
    [contentView addSubview:remarkCard];
    [remarkCard mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.mas_equalTo(amountCard.mas_bottom).mas_offset(12);
        make.height.mas_equalTo(50);
    }];

    UILabel *remarkTitle = [[UILabel alloc] init];
    remarkTitle.text = @"备注";
    remarkTitle.font = [UIFont systemFontOfSize:14];
    remarkTitle.textColor = [UIColor colorWithRed:0.20 green:0.20 blue:0.20 alpha:1];
    [remarkCard addSubview:remarkTitle];
    [remarkTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.centerY.mas_equalTo(remarkCard);
    }];

    UITextField *remarkField = [[UITextField alloc] init];
    remarkField.placeholder = @"添加备注信息";
    remarkField.font = [UIFont systemFontOfSize:13];
    remarkField.textColor = [UIColor colorWithRed:0.60 green:0.60 blue:0.60 alpha:1];
    remarkField.textAlignment = NSTextAlignmentRight;
    remarkField.borderStyle = UITextBorderStyleNone;
    remarkField.delegate = self;
    [remarkCard addSubview:remarkField];
    self.remarkField = remarkField;
    [remarkField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(remarkTitle.mas_right).mas_offset(12);
        make.right.mas_equalTo(-16);
        make.centerY.mas_equalTo(remarkCard);
    }];

    UILabel *paidHintLabel = [[UILabel alloc] init];
    paidHintLabel.text = @"实付金额：¥0";
    paidHintLabel.font = [UIFont systemFontOfSize:12];
    paidHintLabel.textColor = [UIColor colorWithRed:0.45 green:0.45 blue:0.45 alpha:1];
    paidHintLabel.textAlignment = NSTextAlignmentRight;
    paidHintLabel.hidden = YES;
    [contentView addSubview:paidHintLabel];
    self.paidHintLabel = paidHintLabel;
    [paidHintLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-20);
        make.bottom.mas_equalTo(contentView.mas_bottom).mas_offset(-8);
    }];
}

#pragma mark - Keypad -
- (void)p_buildKeypad:(UIView *)keypadView {
    CGFloat side = 10;
    CGFloat gap = 8;
    CGFloat colW = ([UIScreen mainScreen].bounds.size.width - 2 * side - 3 * gap) / 4;
    CGFloat rowH = 44;
    CGFloat top = 8;
    CGFloat rowSpace = rowH + gap;

    NSArray *layout = @[
        @{@"t":@"1",@"tag":@1,@"x":@0,@"y":@0,@"w":@1},
        @{@"t":@"2",@"tag":@2,@"x":@1,@"y":@0,@"w":@1},
        @{@"t":@"3",@"tag":@3,@"x":@2,@"y":@0,@"w":@1},
        @{@"t":@"4",@"tag":@4,@"x":@0,@"y":@1,@"w":@1},
        @{@"t":@"5",@"tag":@5,@"x":@1,@"y":@1,@"w":@1},
        @{@"t":@"6",@"tag":@6,@"x":@2,@"y":@1,@"w":@1},
        @{@"t":@"7",@"tag":@7,@"x":@0,@"y":@2,@"w":@1},
        @{@"t":@"8",@"tag":@8,@"x":@1,@"y":@2,@"w":@1},
        @{@"t":@"9",@"tag":@9,@"x":@2,@"y":@2,@"w":@1},
        @{@"t":@"0",@"tag":@0,@"x":@0,@"y":@3,@"w":@2},
        @{@"t":@".",@"tag":@101,@"x":@2,@"y":@3,@"w":@1},
        @{@"t":@"⌫",@"tag":@100,@"x":@3,@"y":@0,@"w":@1},
    ];
    for (NSDictionary *item in layout) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        [btn setTitle:item[@"t"] forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1] forState:UIControlStateNormal];
        btn.titleLabel.font = [UIFont systemFontOfSize:22 weight:UIFontWeightLight];
        NSInteger tag = [item[@"tag"] integerValue];
        btn.backgroundColor = (tag == 100 || tag == 101)
            ? [UIColor colorWithRed:0.8470588235294118 green:0.8470588235294118 blue:0.8627450980392157 alpha:1]
            : [UIColor whiteColor];
        btn.layer.cornerRadius = 4;
        btn.tag = tag;
        [btn addTarget:self action:@selector(p_keyPressed:) forControlEvents:UIControlEventTouchUpInside];
        [keypadView addSubview:btn];
        NSInteger x = [item[@"x"] integerValue];
        NSInteger y = [item[@"y"] integerValue];
        NSInteger w = [item[@"w"] integerValue];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(side + x * (colW + gap));
            make.top.mas_equalTo(top + y * rowSpace);
            make.width.mas_equalTo(w * colW + (w - 1) * gap);
            make.height.mas_equalTo(rowH);
        }];
    }

    UIButton *payButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [payButton setTitle:@"付款" forState:UIControlStateNormal];
    [payButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [payButton setTitleColor:[UIColor whiteColor] forState:UIControlStateDisabled];
    payButton.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    payButton.layer.cornerRadius = 4;
    [payButton addTarget:self action:@selector(payAction:) forControlEvents:UIControlEventTouchUpInside];
    [keypadView addSubview:payButton];
    self.payBtn = payButton;
    [payButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(side + 3 * (colW + gap));
        make.top.mas_equalTo(top + rowSpace);
        make.width.mas_equalTo(colW);
        make.height.mas_equalTo(3 * rowH + 2 * gap);
    }];
}

- (void)p_updatePayButton {
    BOOL active = self.amountText.floatValue > 0;
    self.payBtn.enabled = active;
    self.payBtn.backgroundColor = active
        ? [self pPayGreen]
        : [UIColor colorWithRed:0.8392156863 green:0.9137254902 blue:0.8705882353 alpha:1];
    [self.payBtn setTitleColor:active
        ? [UIColor whiteColor]
        : [UIColor colorWithWhite:0.60 alpha:1] forState:UIControlStateNormal];

    self.paidHintLabel.hidden = !active;
    if (active) {
        self.paidHintLabel.text = [NSString stringWithFormat:@"实付金额：¥%@", self.amountText];
    }
}

- (void)p_keyPressed:(UIButton *)btn {
    NSInteger tag = btn.tag;
    if (tag >= 0 && tag <= 9) {
        if ([self.amountText rangeOfString:@"."].location != NSNotFound) {
            NSRange dot = [self.amountText rangeOfString:@"."];
            if (self.amountText.length - dot.location - 1 >= 2) return;
        }
        if (self.amountText.length >= 10) return;
        if ([self.amountText isEqualToString:@"0"]) {
            [self.amountText setString:[NSString stringWithFormat:@"%ld", (long)tag]];
        } else {
            [self.amountText appendFormat:@"%ld", (long)tag];
        }
    } else if (tag == 100) {
        if (self.amountText.length > 0) {
            [self.amountText deleteCharactersInRange:NSMakeRange(self.amountText.length - 1, 1)];
        }
    } else if (tag == 101) {
        if ([self.amountText rangeOfString:@"."].location != NSNotFound) return;
        if (self.amountText.length == 0) {
            [self.amountText appendString:@"0"];
        }
        [self.amountText appendString:@"."];
    }
    self.amountLabel.text = self.amountText.length > 0 ? self.amountText : @"请输入";
    self.amountLabel.textColor = self.amountText.length > 0
        ? [UIColor colorWithRed:0.1058823529 green:0.1058823529 blue:0.1058823529 alpha:1]
        : [UIColor colorWithRed:0.75 green:0.75 blue:0.75 alpha:1];
    [self p_updatePayButton];
}

#pragma mark - Events -
- (void)p_back {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)p_payeeNameChanged:(UITextField *)textField {
    NSString *name = textField.text ?: @"";
    [[NSUserDefaults standardUserDefaults] setObject:name forKey:kTLPayeeNameKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void)p_avatarTapped {
    [self.remarkField resignFirstResponder];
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
    [self.remarkField resignFirstResponder];
    CGFloat money = self.amountText.floatValue;
    if (money <= 0) {
        [SVProgressHUD showErrorWithStatus:@"请输入付款金额"];
        return;
    }
    __block id vc = self.navigationController.rootViewController;
    YQPayKeyWordVC *keywordVC = [[YQPayKeyWordVC alloc] init];
    keywordVC.payeeName = [self p_savedPayeeName];
    [keywordVC showInViewController:self money:money completed:^(CGFloat paid) {
        NSLog(@"input ok %.2f", paid);
        [vc setHidesBottomBarWhenPushed:YES];
        [SVProgressHUD showWithStatus:@"微信支付..."];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [SVProgressHUD dismiss];
            TLSuccessViewController *successVC = [TLSuccessViewController new];
            successVC.money = [NSString stringWithFormat:@"%.2f", paid];
            successVC.payeeName = [self p_savedPayeeName];
            [[vc navigationController] pushViewController:successVC animated:YES];
            [vc setHidesBottomBarWhenPushed:NO];
        });
    }];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end
