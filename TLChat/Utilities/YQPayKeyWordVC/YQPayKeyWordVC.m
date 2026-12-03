//
//  YQPayKeyWordVC.m
//  Youqun
//
//  Created by 王崇磊 on 16/6/1.
//  Copyright © 2016年 W_C__L. All rights reserved.
//

#import "YQPayKeyWordVC.h"
#import "Masonry.h"
#import "WCLPassWordView.h"

@interface YQPayKeyWordVC ()<WCLPassWordViewDelegate>
// 旧 xib 的 outlet，保留声明仅为让 xib 能正常加载（界面已用代码重建）
@property (weak, nonatomic) IBOutlet UIButton *leftBT;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UIView *customView;
@property (weak, nonatomic) IBOutlet UIView *backGroundView;
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *cutomViewHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *contentViewCenterY;

@property (nonatomic, strong) UIView *maskView;
@property (nonatomic, strong) WCLPassWordView *passWord;
@end

@implementation YQPayKeyWordVC

- (void)viewDidLoad {
    [super viewDidLoad];
    for (UIView *subview in [self.view.subviews copy]) {
        [subview removeFromSuperview];
    }
    [self.view removeConstraints:self.view.constraints];
    self.view.backgroundColor = [UIColor clearColor];
    [self p_buildUI];
}

#pragma mark - UI -
- (void)p_buildUI {
    // 整页正版截图做背景（390x844pt，1:1 铺满）；状态栏文字与金额区域已擦除
    UIImageView *bgView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"pay_dialog_bg"]];
    bgView.contentMode = UIViewContentModeScaleToFill;
    [self.view addSubview:bgView];
    [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.view);
    }];

    // 透明点击层：点击空白处关闭（不拦截按钮）
    UIView *maskView = [[UIView alloc] init];
    maskView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:maskView];
    self.maskView = maskView;
    [maskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.view);
    }];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMissAction:)];
    tap.cancelsTouchesInView = NO;
    [maskView addGestureRecognizer:tap];

    // 金额：背景图上该区域已擦白，按实际金额动态绘制
    // 原版文字 bbox (419,1036)-(746,1118) @3x → pt (140,345)-(249,373)
    UILabel *moneyLabel = [[UILabel alloc] init];
    {
        UIColor *mc = [UIColor colorWithWhite:0.1 alpha:1];
        NSMutableAttributedString *as = [[NSMutableAttributedString alloc] init];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:@"¥"
                                                                attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:26 weight:UIFontWeightBold],
                                                                             NSForegroundColorAttributeName:mc,
                                                                             NSBaselineOffsetAttributeName:@(8),
                                                                             NSKernAttributeName:@(3)}]];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%.2f", self.money]
                                                                attributes:@{NSFontAttributeName:[UIFont fontWithName:@"Arial" size:38],
                                                                             NSForegroundColorAttributeName:mc,
                                                                             NSStrokeColorAttributeName:mc,
                                                                             NSStrokeWidthAttributeName:@(-0.17),
                                                                             NSKernAttributeName:@(-1.3)}]];
        moneyLabel.attributedText = as;
    }
    moneyLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:moneyLabel];
    [moneyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(self.view);
        make.top.mas_equalTo(338);
        make.height.mas_equalTo(45);
    }];

    // 密码框：原版 6 个灰块已在背景图上，这里用透明控件只叠加已输入的黑点
    // 原版块 x 59..339pt（每块 40pt、间隔 8pt），中心 y≈546pt
    WCLPassWordView *passWord = [[WCLPassWordView alloc] init];
    passWord.passWordNum = 6;
    passWord.squareWidth = 40;
    passWord.pointRadius = 5;
    passWord.opaque = NO;              // 否则 clearColor 区域会被系统填成黑底
    passWord.backgroundColor = [UIColor clearColor];
    passWord.rectColor = [UIColor clearColor];
    passWord.pointColor = [UIColor colorWithWhite:0.15 alpha:1];
    passWord.delegate = self;
    [self.view addSubview:passWord];
    self.passWord = passWord;
    [passWord mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(4);      // 使内部 x0=59pt，与原版灰块对齐
        make.top.mas_equalTo(523);
        make.width.mas_equalTo(390);
        make.height.mas_equalTo(46);
    }];

    // 关闭按钮：覆盖原版 ✕（3x bbox (75,784)-(117,826) → pt (25,261)-(39,275)）
    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [closeBtn addTarget:self action:@selector(disMissAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(8);
        make.top.mas_equalTo(252);
        make.width.and.height.mas_equalTo(44);
    }];

    // 透明数字键：原版网格 x=0/130/260/390pt，行 y=590/645/700/755pt，行高 55pt
    NSArray *titles = @[@"1",@"2",@"3",@"4",@"5",@"6",@"7",@"8",@"9"];
    for (NSInteger i = 0; i < titles.count; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.tag = [titles[i] integerValue];
        [btn addTarget:self action:@selector(p_keyPressed:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo((i % 3) * 130);
            make.top.mas_equalTo(590 + (i / 3) * 55);
            make.width.mas_equalTo(130);
            make.height.mas_equalTo(55);
        }];
    }

    // 0 键：原版白块 x 391..778px → pt 130..259，y 2266..2429px → pt 755..810
    UIButton *zero = [UIButton buttonWithType:UIButtonTypeCustom];
    zero.tag = 0;
    [zero addTarget:self action:@selector(p_keyPressed:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:zero];
    [zero mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(130);
        make.top.mas_equalTo(755);
        make.width.mas_equalTo(130);
        make.height.mas_equalTo(55);
    }];

    // 删除键：原版图标 bbox (947,2324)-(1005,2371) @3x → pt (316,775)-(335,790)
    UIButton *del = [UIButton buttonWithType:UIButtonTypeCustom];
    del.tag = 100;
    [del addTarget:self action:@selector(p_keyPressed:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:del];
    [del mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(270);
        make.top.mas_equalTo(755);
        make.width.mas_equalTo(120);
        make.height.mas_equalTo(55);
    }];
}

- (void)p_keyPressed:(UIButton *)btn {
    if (btn.tag == 100) {
        [self.passWord deleteBackward];
    } else {
        [self.passWord insertText:[NSString stringWithFormat:@"%ld", (long)btn.tag]];
    }
}

#pragma mark - Show / Dismiss -
- (void)showInViewController:(UIViewController *)vc money:(CGFloat)money completed:(void (^)(CGFloat money))completed {
    if (vc) {
        self.block = completed;
        self.money = money;
        [vc addChildViewController:self];
        [vc.view addSubview:self.view];
        [self.view mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.insets(UIEdgeInsetsZero);
        }];
        [self show];
    }
}

- (void)show {
    self.view.alpha = 0;
    [UIView animateWithDuration:0.22 animations:^{
        self.view.alpha = 1;
    }];
}

- (IBAction)disMissAction:(id)sender {
    [UIView animateWithDuration:0.2 animations:^{
        self.view.alpha = 0;
    } completion:^(BOOL finished) {
        [self.view removeFromSuperview];
        [self removeFromParentViewController];
    }];
}

#pragma mark - WCLPassWordViewDelegate -
- (void)passWordCompleteInput:(WCLPassWordView *)passWord {
    [UIView animateWithDuration:0.2 animations:^{
        self.view.alpha = 0;
    } completion:^(BOOL finished) {
        [self.view removeFromSuperview];
        [self removeFromParentViewController];
        if (self.block) {
            self.block(_money);
        }
    }];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end
