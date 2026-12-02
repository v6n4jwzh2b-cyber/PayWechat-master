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

// 正版「商家收款」头像：按用户提供的图标原图逐像素描出（绿圆 + 三片波浪遮阳棚 + 小白门）
static UIImage *TLPayDefaultPayeeAvatarImage(CGFloat side) {
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat defaultFormat];
    fmt.scale = [UIScreen mainScreen].scale;
    fmt.opaque = NO;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(side, side) format:fmt];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef c = ctx.CGContext;
        CGContextScaleCTM(c, side / 42.0, side / 42.0);
        CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();

        // 绿色圆底 #18AE65
        CGContextSetFillColorWithColor(c, [UIColor colorWithRed:24/255.0 green:174/255.0 blue:101/255.0 alpha:1].CGColor);
        CGContextFillEllipseInRect(c, CGRectMake(0, 0, 42, 42));
        CGContextSaveGState(c);
        CGContextAddEllipseInRect(c, CGRectMake(0, 0, 42, 42));
        CGContextClip(c);

        // 店铺主体：上圆角矩形，薄荷绿竖向渐变
        UIBezierPath *bodyPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(6, 13, 30, 30)
                                                         byRoundingCorners:(UIRectCornerTopLeft | UIRectCornerTopRight)
                                                               cornerRadii:CGSizeMake(5, 5)];
        CGContextSaveGState(c);
        [bodyPath addClip];
        CGFloat bodyComps[8] = {46/255.0, 205/255.0, 167/255.0, 1, 90/255.0, 238/255.0, 201/255.0, 1};
        CGGradientRef bodyGradient = CGGradientCreateWithColorComponents(cs, bodyComps, NULL, 2);
        CGContextDrawLinearGradient(c, bodyGradient, CGPointMake(0, 20), CGPointMake(0, 42), 0);
        CGGradientRelease(bodyGradient);
        // 店铺上半部的柔和白光，从 y=20 到 y=30 渐隐（原图此处偏亮）
        CGFloat glowComps[8] = {1, 1, 1, 0.65, 1, 1, 1, 0};
        CGGradientRef glow = CGGradientCreateWithColorComponents(cs, glowComps, NULL, 2);
        CGContextDrawLinearGradient(c, glow, CGPointMake(0, 20), CGPointMake(0, 30), 0);
        CGGradientRelease(glow);
        CGContextRestoreGState(c);

        // 遮阳棚外层：顶部横条 + 左右两片短波浪，白→薄荷绿渐变
        UIBezierPath *awning = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(10, 14.5, 22, 5.5)
                                                          byRoundingCorners:(UIRectCornerTopLeft | UIRectCornerTopRight)
                                                                cornerRadii:CGSizeMake(4, 4)];
        [awning appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(10, 14, 6, 6)]];
        [awning appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(26, 14, 6, 6)]];
        CGContextSaveGState(c);
        [awning addClip];
        CGFloat awnComps[8] = {1, 1, 1, 1, 195/255.0, 234/255.0, 218/255.0, 1};
        CGGradientRef awnGradient = CGGradientCreateWithColorComponents(cs, awnComps, NULL, 2);
        CGContextDrawLinearGradient(c, awnGradient, CGPointMake(0, 14.5), CGPointMake(0, 20), 0);
        CGGradientRelease(awnGradient);
        CGContextRestoreGState(c);

        // 中间那片更长、略低的波浪（直边 + 半圆下缘，白色渐变），下缘到 y=29
        UIBezierPath *center = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(15, 15, 12, 14)
                                                        byRoundingCorners:(UIRectCornerBottomLeft | UIRectCornerBottomRight)
                                                              cornerRadii:CGSizeMake(6, 6)];
        CGContextSaveGState(c);
        [center addClip];
        CGFloat centerComps[8] = {1, 1, 1, 1, 210/255.0, 235/255.0, 240/255.0, 1};
        CGGradientRef centerGradient = CGGradientCreateWithColorComponents(cs, centerComps, NULL, 2);
        CGContextDrawLinearGradient(c, centerGradient, CGPointMake(0, 15), CGPointMake(0, 29), 0);
        CGGradientRelease(centerGradient);
        CGContextRestoreGState(c);

        // 小白门 + 淡光晕
        UIBezierPath *halo = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(19.5, 35, 4, 6.5) cornerRadius:2];
        CGContextSetFillColorWithColor(c, [UIColor colorWithWhite:1 alpha:0.5].CGColor);
        [halo fill];
        UIBezierPath *door = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(20.5, 36.5, 3, 5.5) cornerRadius:1.2];
        CGContextSetFillColorWithColor(c, [UIColor whiteColor].CGColor);
        [door fill];

        CGContextRestoreGState(c);
        CGColorSpaceRelease(cs);
    }];
}

// 正版退格键图标：黑色线框五边形 + ×
static UIImage *TLPayBackspaceImage(void) {
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat defaultFormat];
    fmt.scale = [UIScreen mainScreen].scale;
    fmt.opaque = NO;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(30, 22) format:fmt];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef c = ctx.CGContext;
        UIColor *ink = [UIColor colorWithRed:0.07 green:0.07 blue:0.07 alpha:1];
        UIBezierPath *shape = [UIBezierPath bezierPath];
        [shape moveToPoint:CGPointMake(10.5, 1.5)];
        [shape addLineToPoint:CGPointMake(27.5, 1.5)];
        [shape addLineToPoint:CGPointMake(27.5, 20.5)];
        [shape addLineToPoint:CGPointMake(10.5, 20.5)];
        [shape addLineToPoint:CGPointMake(0.5, 11)];
        [shape closePath];
        [ink setStroke];
        shape.lineWidth = 1.8;
        CGContextSetLineJoin(c, kCGLineJoinRound);
        [shape stroke];
        UIBezierPath *cross = [UIBezierPath bezierPath];
        [cross moveToPoint:CGPointMake(14.5, 7.5)];
        [cross addLineToPoint:CGPointMake(20.5, 14.5)];
        [cross moveToPoint:CGPointMake(20.5, 7.5)];
        [cross addLineToPoint:CGPointMake(14.5, 14.5)];
        cross.lineCapStyle = kCGLineCapRound;
        cross.lineWidth = 1.8;
        [cross stroke];
    }];
}

@interface TLPayViewControllerViewController () <UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITextFieldDelegate>
@property (nonatomic, strong) UIView *headerView;
@property (nonatomic, strong) UITextField *remarkField;
@property (nonatomic, strong) UILabel *amountLabel;
@property (nonatomic, strong) UILabel *paidHintLabel;
@property (nonatomic, strong) NSMutableString *amountText;
@property (nonatomic, strong) UIView *keypadView;
@property (nonatomic, strong) CAGradientLayer *bgLayer;
@property (nonatomic, strong) UIView *cursorView;
@property (nonatomic, strong) MASConstraint *cursorLeftConstraint;
@property (nonatomic, strong) NSTimer *cursorTimer;
@end

@implementation TLPayViewControllerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"向商家付款";
    // 自绘顶栏，状态栏文字改黑色
    self.statusBarStyle = UIStatusBarStyleDefault;

    // 完全用代码重建界面（原 xib 的静态布局不再使用）
    for (UIView *subview in [self.view.subviews copy]) {
        [subview removeFromSuperview];
    }
    self.view.backgroundColor = [UIColor colorWithRed:0.874510 green:0.925490 blue:0.901961 alpha:1];
    self.amountText = [NSMutableString string];
    [self p_buildUI];
    [self p_updatePayButton];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:NO];
    [self p_startCursorBlink];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:NO];
    [self.cursorTimer invalidate];
    self.cursorTimer = nil;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.bgLayer.frame = self.view.bounds;
}

#pragma mark - Colors -
- (UIColor *)p_pageGreen {
    return [UIColor colorWithRed:0.8784313725490196 green:0.9411764705882353 blue:0.9058823529411765 alpha:1];
}

// 正版付款键激活色
- (UIColor *)pPayGreen {
    return [UIColor colorWithRed:109/255.0 green:196/255.0 blue:151/255.0 alpha:1];
}

- (UIColor *)p_textColor {
    return [UIColor colorWithRed:0.07 green:0.07 blue:0.07 alpha:1];
}

#pragma mark - UI -
- (void)p_buildUI {
    CGFloat statusBarHeight = 44;
    if (@available(iOS 13.0, *)) {
        UIWindowScene *scene = UIApplication.sharedApplication.windows.firstObject.windowScene;
        if (scene.statusBarManager.statusBarFrame.size.height > 0) {
            statusBarHeight = scene.statusBarManager.statusBarFrame.size.height;
        }
    }
    CGFloat navHeight = statusBarHeight + 44;

    // ===== 背景：绿→浅绿竖向渐变（顶栏和键盘盖在上面） =====
    CAGradientLayer *bgLayer = [CAGradientLayer layer];
    bgLayer.colors = @[
        (id)[UIColor colorWithRed:197/255.0 green:228/255.0 blue:213/255.0 alpha:1].CGColor,
        (id)[UIColor colorWithRed:223/255.0 green:236/255.0 blue:229/255.0 alpha:1].CGColor,
    ];
    bgLayer.locations = @[@0, @1];
    bgLayer.startPoint = CGPointMake(0.5, 0);
    bgLayer.endPoint = CGPointMake(0.5, 1);
    [self.view.layer insertSublayer:bgLayer atIndex:0];
    self.bgLayer = bgLayer;

    // ===== 自绘浅灰顶栏（标题 + 胶囊），系统导航栏已隐藏 =====
    UIView *navBar = [[UIView alloc] init];
    navBar.backgroundColor = [UIColor colorWithRed:241/255.0 green:241/255.0 blue:241/255.0 alpha:1];
    [self.view addSubview:navBar];
    [navBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.mas_equalTo(self.view);
        make.height.mas_equalTo(navHeight);
    }];

    UILabel *navTitle = [[UILabel alloc] init];
    navTitle.text = @"向商家付款";
    navTitle.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    navTitle.textColor = [UIColor blackColor];
    navTitle.textAlignment = NSTextAlignmentCenter;
    [navBar addSubview:navTitle];
    [navTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(navBar);
        make.bottom.mas_equalTo(-12);
    }];

    // 右上角小程序胶囊：「•••」| 「◉」，点 ◉ 关闭页面
    UIButton *capsule = [UIButton buttonWithType:UIButtonTypeCustom];
    capsule.backgroundColor = [UIColor whiteColor];
    capsule.layer.cornerRadius = 16;
    capsule.layer.borderWidth = 0.5;
    capsule.layer.borderColor = [UIColor colorWithWhite:0 alpha:0.1].CGColor;
    [capsule addTarget:self action:@selector(p_back) forControlEvents:UIControlEventTouchUpInside];
    [navBar addSubview:capsule];
    [capsule mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-7);
        make.bottom.mas_equalTo(-5);
        make.width.mas_equalTo(87);
        make.height.mas_equalTo(32);
    }];
    NSArray<NSArray<NSNumber *> *> *dotSpecs = @[@[@14, @14, @4], @[@21, @13, @6], @[@30, @14, @4]];
    for (NSArray<NSNumber *> *spec in dotSpecs) {
        UIView *dot = [[UIView alloc] init];
        dot.backgroundColor = [UIColor blackColor];
        dot.layer.cornerRadius = spec[2].floatValue / 2;
        [capsule addSubview:dot];
        [dot mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(spec[0].floatValue);
            make.top.mas_equalTo(spec[1].floatValue);
            make.width.and.height.mas_equalTo(spec[2].floatValue);
        }];
    }
    UIView *divider = [[UIView alloc] init];
    divider.backgroundColor = [UIColor colorWithWhite:0 alpha:0.1];
    [capsule addSubview:divider];
    [divider mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(43);
        make.top.mas_equalTo(6);
        make.width.mas_equalTo(0.5);
        make.height.mas_equalTo(20);
    }];
    UIView *ring = [[UIView alloc] init];
    ring.layer.cornerRadius = 8;
    ring.layer.borderWidth = 1.5;
    ring.layer.borderColor = [UIColor blackColor].CGColor;
    [capsule addSubview:ring];
    [ring mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(58);
        make.top.mas_equalTo(8);
        make.width.and.height.mas_equalTo(16);
    }];
    UIView *ringDot = [[UIView alloc] init];
    ringDot.backgroundColor = [UIColor blackColor];
    ringDot.layer.cornerRadius = 2.75;
    [ring addSubview:ringDot];
    [ringDot mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.mas_equalTo(ring);
        make.width.and.height.mas_equalTo(5.5);
    }];

    // ===== 右上角淡色阶梯水印（按原图逐格描出的矩形） =====
    UIView *watermark = [[UIView alloc] init];
    [self.view addSubview:watermark];
    [watermark mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(self.view).mas_offset(-4);
        make.top.mas_equalTo(navBar.mas_bottom).mas_offset(9);
        make.width.mas_equalTo(118);
        make.height.mas_equalTo(86);
    }];
    NSArray<NSValue *> *wmRects = @[
        [NSValue valueWithCGRect:CGRectMake(67.9, 0.0, 51.8, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(66.1, 3.6, 51.8, 8.9)],
        [NSValue valueWithCGRect:CGRectMake(64.3, 12.5, 51.8, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(64.3, 14.3, 8.9, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(64.3, 16.1, 7.1, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(35.7, 17.9, 35.7, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(76.9, 17.9, 39.3, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(35.7, 21.4, 35.7, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(75.1, 21.4, 39.3, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(34.0, 23.2, 37.5, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(75.1, 23.2, 39.3, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(34.0, 25.0, 35.7, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(75.1, 25.0, 39.3, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(34.0, 28.6, 35.7, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(73.3, 28.6, 41.1, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(34.0, 30.4, 35.7, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(73.3, 30.4, 39.3, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(32.2, 32.2, 8.9, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(73.3, 32.2, 8.9, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(32.2, 34.0, 48.3, 7.1)],
        [NSValue valueWithCGRect:CGRectMake(30.4, 41.1, 50.0, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(30.4, 42.9, 48.3, 5.4)],
        [NSValue valueWithCGRect:CGRectMake(30.4, 48.3, 7.1, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(28.6, 50.0, 8.9, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(3.6, 51.8, 60.8, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(69.7, 51.8, 39.3, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(3.6, 55.4, 60.8, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(69.7, 55.4, 37.5, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(1.8, 57.2, 62.6, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(67.9, 57.2, 39.3, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(1.8, 59.0, 60.8, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(67.9, 59.0, 39.3, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(1.8, 62.6, 60.8, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(67.9, 62.6, 37.5, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(0.0, 64.3, 7.1, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(25.0, 64.3, 8.9, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(51.8, 64.3, 10.7, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(66.1, 64.3, 8.9, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(0.0, 67.9, 60.8, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(66.1, 67.9, 7.1, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(78.6, 67.9, 26.8, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(0.0, 71.5, 60.8, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(66.1, 71.5, 7.1, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(78.6, 71.5, 25.0, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(0.0, 73.3, 60.8, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(64.3, 73.3, 8.9, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(78.6, 73.3, 25.0, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(0.0, 75.1, 64.3, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(64.3, 75.1, 7.1, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(76.9, 75.1, 26.8, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(0.0, 76.9, 62.6, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(64.3, 76.9, 7.1, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(76.9, 76.9, 26.8, 3.6)],
        [NSValue valueWithCGRect:CGRectMake(0.0, 80.4, 62.6, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(64.3, 80.4, 7.1, 1.8)],
        [NSValue valueWithCGRect:CGRectMake(76.9, 80.4, 25.0, 1.8)]
    ];
    UIBezierPath *wmPath = [UIBezierPath bezierPath];
    for (NSValue *v in wmRects) {
        [wmPath appendPath:[UIBezierPath bezierPathWithRect:v.CGRectValue]];
    }
    CAShapeLayer *wmLayer = [CAShapeLayer layer];
    wmLayer.path = wmPath.CGPath;
    wmLayer.fillColor = [UIColor colorWithWhite:0 alpha:0.07].CGColor;
    wmLayer.strokeColor = nil;
    [watermark.layer addSublayer:wmLayer];

    // ===== 顶部：商家头像 + 可编辑名字 =====
    UIView *headerView = [[UIView alloc] init];
    headerView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:headerView];
    self.headerView = headerView;
    [headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(navBar.mas_bottom);
        make.left.and.right.mas_equalTo(self.view);
        make.height.mas_equalTo(76);
    }];

    UIImage *savedAvatar = [self p_savedAvatar];
    UIImageView *avatarView = [[UIImageView alloc] initWithImage:savedAvatar ?: TLPayDefaultPayeeAvatarImage(42)];
    avatarView.contentMode = UIViewContentModeScaleAspectFill;
    avatarView.layer.cornerRadius = 21;
    avatarView.layer.masksToBounds = YES;
    avatarView.userInteractionEnabled = YES;
    UITapGestureRecognizer *avatarTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(p_avatarTapped)];
    [avatarView addGestureRecognizer:avatarTap];
    [headerView addSubview:avatarView];
    self.avatarView = avatarView;
    [avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(34);
        make.width.and.height.mas_equalTo(42);
    }];

    UITextField *payeeField = [[UITextField alloc] init];
    payeeField.text = [self p_savedPayeeName];
    payeeField.font = [UIFont systemFontOfSize:19 weight:UIFontWeightSemibold];
    payeeField.textColor = [UIColor blackColor];
    payeeField.borderStyle = UITextBorderStyleNone;
    payeeField.returnKeyType = UIReturnKeyDone;
    payeeField.delegate = self;
    [payeeField addTarget:self action:@selector(p_payeeNameChanged:) forControlEvents:UIControlEventEditingChanged];
    [headerView addSubview:payeeField];
    self.payeeField = payeeField;
    [payeeField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(avatarView.mas_right).mas_offset(12);
        make.centerY.mas_equalTo(avatarView);
        make.right.mas_lessThanOrEqualTo(headerView.mas_right).mas_offset(-16);
    }];

    // ===== 底部：自定义数字键盘（4 行 51 高按键 + Home 指示条区域） =====
    CGFloat bottomInset = 0;
    UIWindow *window = UIApplication.sharedApplication.windows.firstObject;
    if (@available(iOS 11.0, *)) {
        bottomInset = window.safeAreaInsets.bottom;
    }
    CGFloat keypadHeight = 237 + (bottomInset > 0 ? bottomInset - 7 : 10);
    UIView *keypadView = [[UIView alloc] init];
    keypadView.backgroundColor = [UIColor colorWithRed:232/255.0 green:232/255.0 blue:232/255.0 alpha:1];
    [self.view addSubview:keypadView];
    self.keypadView = keypadView;
    [keypadView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(self.view);
        make.bottom.mas_equalTo(self.view.mas_bottom);
        make.height.mas_equalTo(keypadHeight);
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
    amountCard.layer.cornerRadius = 10;
    [contentView addSubview:amountCard];
    [amountCard mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(15);
        make.height.mas_equalTo(107);
    }];

    UILabel *amountTitle = [[UILabel alloc] init];
    amountTitle.text = @"消费金额";
    amountTitle.font = [UIFont systemFontOfSize:15];
    amountTitle.textColor = [UIColor colorWithRed:0.07 green:0.07 blue:0.07 alpha:1];
    [amountCard addSubview:amountTitle];
    [amountTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(16);
    }];

    UILabel *yenLabel = [[UILabel alloc] init];
    yenLabel.text = @"¥";
    yenLabel.font = [UIFont systemFontOfSize:21 weight:UIFontWeightBold];
    yenLabel.textColor = [UIColor blackColor];
    [amountCard addSubview:yenLabel];
    [yenLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(60);
    }];

    UIView *cursorView = [[UIView alloc] init];
    cursorView.backgroundColor = [UIColor colorWithRed:7/255.0 green:193/255.0 blue:96/255.0 alpha:1];
    [amountCard addSubview:cursorView];
    self.cursorView = cursorView;

    UILabel *amountLabel = [[UILabel alloc] init];
    amountLabel.font = [UIFont systemFontOfSize:36];
    amountLabel.text = @"请输入";
    amountLabel.textColor = [UIColor colorWithRed:193/255.0 green:193/255.0 blue:191/255.0 alpha:1];
    [amountCard addSubview:amountLabel];
    self.amountLabel = amountLabel;
    [amountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(42);
        make.top.mas_equalTo(58);
        make.height.mas_equalTo(41);
        make.right.mas_lessThanOrEqualTo(amountCard.mas_right).mas_offset(-16);
    }];
    [self p_layoutCursor];

    UIView *remarkCard = [[UIView alloc] init];
    remarkCard.backgroundColor = [UIColor whiteColor];
    remarkCard.layer.cornerRadius = 10;
    [contentView addSubview:remarkCard];
    [remarkCard mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(amountCard.mas_bottom).mas_offset(17);
        make.height.mas_equalTo(44);
    }];

    UILabel *remarkTitle = [[UILabel alloc] init];
    remarkTitle.text = @"备注";
    remarkTitle.font = [UIFont systemFontOfSize:14];
    remarkTitle.textColor = [UIColor colorWithRed:0.07 green:0.07 blue:0.07 alpha:1];
    [remarkCard addSubview:remarkTitle];
    [remarkTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(12);
        make.centerY.mas_equalTo(remarkCard);
    }];

    UITextField *remarkField = [[UITextField alloc] init];
    remarkField.placeholder = @"添加备注信息";
    remarkField.font = [UIFont systemFontOfSize:14];
    remarkField.textColor = [UIColor colorWithRed:0.2 green:0.2 blue:0.2 alpha:1];
    remarkField.textAlignment = NSTextAlignmentRight;
    remarkField.borderStyle = UITextBorderStyleNone;
    remarkField.delegate = self;
    [remarkCard addSubview:remarkField];
    self.remarkField = remarkField;
    [remarkField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(remarkTitle.mas_right).mas_offset(8);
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
        make.right.mas_equalTo(-16);
        make.bottom.mas_equalTo(contentView.mas_bottom).mas_offset(-8);
    }];
}

// 光标：无金额时紧贴 ¥，有金额时跟在数字后面
- (void)p_layoutCursor {
    CGFloat left = 36;
    if (self.amountText.length > 0) {
        CGFloat textWidth = [self.amountLabel.text sizeWithAttributes:@{NSFontAttributeName: self.amountLabel.font}].width;
        left = 42 + ceil(textWidth) + 2;
    }
    [self.cursorView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(62);
        make.width.mas_equalTo(2);
        make.height.mas_equalTo(37);
        self.cursorLeftConstraint = make.left.mas_equalTo(left);
    }];
}

- (void)p_startCursorBlink {
    [self.cursorTimer invalidate];
    self.cursorView.hidden = NO;
    self.cursorTimer = [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(p_cursorTick) userInfo:nil repeats:YES];
}

- (void)p_cursorTick {
    self.cursorView.hidden = !self.cursorView.hidden;
}

#pragma mark - Keypad -
- (void)p_buildKeypad:(UIView *)keypadView {
    CGFloat side = 8;
    CGFloat gap = 9;
    CGFloat colW = ([UIScreen mainScreen].bounds.size.width - 2 * side - 3 * gap) / 4;
    CGFloat rowH = 51;
    CGFloat rowGap = 9;
    CGFloat top = 6;
    CGFloat rowSpace = rowH + rowGap;
    UIColor *grayKey = [UIColor colorWithRed:209/255.0 green:214/255.0 blue:217/255.0 alpha:1];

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
        @{@"t":@"",@"tag":@100,@"x":@3,@"y":@0,@"w":@1},
    ];
    for (NSDictionary *item in layout) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        NSInteger tag = [item[@"tag"] integerValue];
        if (tag == 100) {
            [btn setImage:TLPayBackspaceImage() forState:UIControlStateNormal];
        } else {
            [btn setTitle:item[@"t"] forState:UIControlStateNormal];
            [btn setTitleColor:[UIColor colorWithRed:0.2 green:0.2 blue:0.2 alpha:1] forState:UIControlStateNormal];
            btn.titleLabel.font = [UIFont systemFontOfSize:26];
        }
        btn.backgroundColor = (tag == 100 || tag == 101) ? grayKey : [UIColor whiteColor];
        btn.layer.cornerRadius = 7;
        btn.layer.shadowColor = [UIColor blackColor].CGColor;
        btn.layer.shadowOpacity = 0.06;
        btn.layer.shadowRadius = 2;
        btn.layer.shadowOffset = CGSizeMake(0, 1);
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
    payButton.titleLabel.font = [UIFont systemFontOfSize:22 weight:UIFontWeightMedium];
    payButton.layer.cornerRadius = 8;
    [payButton addTarget:self action:@selector(payAction:) forControlEvents:UIControlEventTouchUpInside];
    [keypadView addSubview:payButton];
    self.payBtn = payButton;
    [payButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(side + 3 * (colW + gap));
        make.top.mas_equalTo(top + rowSpace);
        make.width.mas_equalTo(colW);
        make.height.mas_equalTo(3 * rowH + 2 * rowGap);
    }];
}

- (void)p_updatePayButton {
    BOOL active = self.amountText.floatValue > 0;
    self.payBtn.enabled = active;
    self.payBtn.backgroundColor = active
        ? [self pPayGreen]
        : [UIColor colorWithRed:0.8392156863 green:0.9137254902 blue:0.8705882353 alpha:1];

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
        ? [UIColor colorWithRed:0.07 green:0.07 blue:0.07 alpha:1]
        : [UIColor colorWithRed:193/255.0 green:193/255.0 blue:191/255.0 alpha:1];
    [self p_layoutCursor];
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
