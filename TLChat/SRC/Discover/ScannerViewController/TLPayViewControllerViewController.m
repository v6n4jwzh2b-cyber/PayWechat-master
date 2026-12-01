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
@property (nonatomic, strong) UILabel *amountLabel;
@property (nonatomic, strong) NSMutableString *amountText;
@property (nonatomic, strong) UIView *keypadView;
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
    self.amountText = [NSMutableString string];
    [self p_buildUI];
    [self p_updatePayButton];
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
        make.height.mas_equalTo(130);
    }];

    UILabel *payToLabel = [[UILabel alloc] init];
    payToLabel.text = @"付款给";
    payToLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    payToLabel.textColor = [UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1];
    [headerView addSubview:payToLabel];
    [payToLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(56);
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
    avatarView.layer.cornerRadius = 23;
    avatarView.layer.masksToBounds = YES;
    avatarView.userInteractionEnabled = YES;
    UITapGestureRecognizer *avatarTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(p_avatarTapped)];
    [avatarView addGestureRecognizer:avatarTap];
    [headerView addSubview:avatarView];
    self.avatarView = avatarView;
    [avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-20);
        make.centerY.mas_equalTo(payToLabel);
        make.width.and.height.mas_equalTo(46);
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

    // ===== 中间：金额 / 备注 =====
    UIView *contentView = [[UIView alloc] init];
    contentView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(headerView.mas_bottom);
        make.left.and.right.mas_equalTo(self.view);
        make.bottom.mas_equalTo(keypadView.mas_top);
    }];

    UILabel *amountTitle = [[UILabel alloc] init];
    amountTitle.text = @"付款金额";
    amountTitle.font = [UIFont systemFontOfSize:13];
    amountTitle.textColor = [UIColor colorWithRed:0.13 green:0.13 blue:0.13 alpha:1];
    [contentView addSubview:amountTitle];
    [amountTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(22);
    }];

    UILabel *yenLabel = [[UILabel alloc] init];
    yenLabel.text = @"¥";
    yenLabel.font = [UIFont systemFontOfSize:30 weight:UIFontWeightLight];
    yenLabel.textColor = [UIColor colorWithRed:0.1058823529 green:0.1058823529 blue:0.1058823529 alpha:1];
    [contentView addSubview:yenLabel];
    [yenLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(amountTitle.mas_bottom).mas_offset(24);
    }];

    UILabel *amountLabel = [[UILabel alloc] init];
    amountLabel.font = [UIFont systemFontOfSize:30 weight:UIFontWeightLight];
    amountLabel.textColor = [UIColor colorWithRed:0.1058823529 green:0.1058823529 blue:0.1058823529 alpha:1];
    amountLabel.text = @"";
    [contentView addSubview:amountLabel];
    self.amountLabel = amountLabel;
    [amountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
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
    remarkField.font = [UIFont systemFontOfSize:12];
    remarkField.textColor = [UIColor colorWithRed:0.34509803921568627 green:0.42352941176470588 blue:0.58823529411764708 alpha:1];
    remarkField.borderStyle = UITextBorderStyleNone;
    remarkField.delegate = self;
    [contentView addSubview:remarkField];
    self.remarkField = remarkField;
    [remarkField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.mas_equalTo(line.mas_bottom).mas_offset(14);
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

    // 数字键：1-9，0（加宽跨两列），小数点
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
        [btn setTitleColor:[UIColor colorWithRed:0.11 green:0.11 blue:0.11 alpha:1] forState:UIControlStateNormal];
        btn.titleLabel.font = [UIFont systemFontOfSize:22 weight:UIFontWeightLight];
        btn.backgroundColor = [UIColor whiteColor];
        btn.layer.cornerRadius = 5;
        btn.tag = [item[@"tag"] integerValue];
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
    payButton.layer.cornerRadius = 5;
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
        ? [UIColor colorWithRed:0.10196078431372549 green:0.67843137254901964 blue:0.098039215686274508 alpha:1]
        : [UIColor colorWithRed:0.74509803921568629 green:0.90980392156862744 blue:0.7686274509803922 alpha:1];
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
    self.amountLabel.text = self.amountText;
    [self p_updatePayButton];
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
    [[YQPayKeyWordVC alloc] showInViewController:self money:money completed:^(CGFloat paid) {
        NSLog(@"input ok %.2f", paid);
        [vc setHidesBottomBarWhenPushed:YES];
        [SVProgressHUD showWithStatus:@"微信支付..."];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [SVProgressHUD dismiss];
            TLSuccessViewController *successVC = [TLSuccessViewController new];
            successVC.money = [NSString stringWithFormat:@"%.2f", paid];
            [[vc navigationController] pushViewController:successVC animated:YES];
            [vc setHidesBottomBarWhenPushed:NO];
        });
    }];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end
