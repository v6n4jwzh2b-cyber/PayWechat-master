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
@property (nonatomic, strong) UIView *panelView;
@property (nonatomic, strong) WCLPassWordView *passWord;
@end

@implementation YQPayKeyWordVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // 不使用旧 xib 的静态布局，完全用代码重建
    for (UIView *subview in [self.view.subviews copy]) {
        [subview removeFromSuperview];
    }
    [self.view removeConstraints:self.view.constraints];
    self.view.backgroundColor = [UIColor clearColor];
    [self p_buildUI];
}

#pragma mark - UI -
- (void)p_buildUI {
    // 遮罩
    UIView *maskView = [[UIView alloc] init];
    maskView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
    maskView.alpha = 0;
    [self.view addSubview:maskView];
    self.maskView = maskView;
    [maskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.view);
    }];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMissAction:)];
    [maskView addGestureRecognizer:tap];

    // 底部面板
    UIView *panel = [[UIView alloc] init];
    panel.backgroundColor = [UIColor whiteColor];
    panel.layer.cornerRadius = 12;
    panel.layer.masksToBounds = YES;
    [self.view addSubview:panel];
    self.panelView = panel;
    [panel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.and.bottom.mas_equalTo(self.view);
        make.height.mas_equalTo(607);
    }];

    // 关闭按钮
    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [closeBtn setTitle:@"✕" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor colorWithWhite:0.4 alpha:1] forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont systemFontOfSize:20];
    [closeBtn addTarget:self action:@selector(disMissAction:) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(12);
        make.top.mas_equalTo(8);
        make.width.and.height.mas_equalTo(40);
    }];

    // 商家名
    UILabel *nameLabel = [[UILabel alloc] init];
    nameLabel.text = self.payeeName.length > 0 ? self.payeeName : @"泰州盈捷餐饮";
    nameLabel.font = [UIFont systemFontOfSize:15];
    nameLabel.textColor = [UIColor colorWithWhite:0.2 alpha:1];
    nameLabel.textAlignment = NSTextAlignmentCenter;
    [panel addSubview:nameLabel];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(panel);
        make.top.mas_equalTo(73);
    }];

    // 金额
    UILabel *moneyLabel = [[UILabel alloc] init];
    // 正版：¥ 细体偏小，数字粗体，二者之间留空隙
    {
        UIColor *mc = [UIColor colorWithWhite:0.1 alpha:1];
        NSMutableAttributedString *as = [[NSMutableAttributedString alloc] init];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:@"¥"
                                                                attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:22 weight:UIFontWeightLight],
                                                                             NSForegroundColorAttributeName:mc,
                                                                             NSKernAttributeName:@(4)}]];
        [as appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%.2f", self.money]
                                                                attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:32 weight:UIFontWeightBold],
                                                                             NSForegroundColorAttributeName:mc}]];
        moneyLabel.attributedText = as;
    }
    moneyLabel.textColor = [UIColor colorWithWhite:0.1 alpha:1];
    moneyLabel.textAlignment = NSTextAlignmentCenter;
    [panel addSubview:moneyLabel];
    [moneyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(panel);
        make.top.mas_equalTo(nameLabel.mas_bottom).mas_offset(14);
    }];

    // 分隔线
    UIView *line1 = [[UIView alloc] init];
    line1.backgroundColor = [UIColor colorWithWhite:0.92 alpha:1];
    [panel addSubview:line1];
    [line1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(panel);
        make.top.mas_equalTo(moneyLabel.mas_bottom).mas_offset(28);
        make.height.mas_equalTo(0.6);
    }];

    // 付款方式标题 + 更改
    UILabel *methodTitle = [[UILabel alloc] init];
    methodTitle.text = @"付款方式";
    methodTitle.font = [UIFont systemFontOfSize:12];
    methodTitle.textColor = [UIColor colorWithWhite:0.55 alpha:1];
    [panel addSubview:methodTitle];
    [methodTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(line1.mas_bottom).mas_offset(26);
    }];

    UILabel *changeLabel = [[UILabel alloc] init];
    changeLabel.text = @"更改⌄";
    changeLabel.font = [UIFont systemFontOfSize:12];
    changeLabel.textColor = [UIColor colorWithWhite:0.55 alpha:1];
    [panel addSubview:changeLabel];
    [changeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-20);
        make.centerY.mas_equalTo(methodTitle);
    }];

    // 零钱行
    UIView *balanceRow = [[UIView alloc] init];
    balanceRow.backgroundColor = [UIColor colorWithRed:254/255.0 green:249/255.0 blue:232/255.0 alpha:1];
    balanceRow.layer.cornerRadius = 4;
    [panel addSubview:balanceRow];
    [balanceRow mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.mas_equalTo(methodTitle.mas_bottom).mas_offset(8);
        make.height.mas_equalTo(55);
    }];

    UILabel *coin = [[UILabel alloc] init];
    coin.text = @"¥";
    coin.textAlignment = NSTextAlignmentCenter;
    coin.textColor = [UIColor whiteColor];
    coin.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    coin.layer.cornerRadius = 9;
    coin.layer.masksToBounds = YES;
    coin.backgroundColor = [UIColor colorWithRed:0.98 green:0.76 blue:0.24 alpha:1];
    [balanceRow addSubview:coin];
    [coin mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(12);
        make.centerY.mas_equalTo(balanceRow);
        make.width.and.height.mas_equalTo(18);
    }];

    UILabel *balanceLabel = [[UILabel alloc] init];
    balanceLabel.text = @"零钱";
    balanceLabel.font = [UIFont systemFontOfSize:15];
    balanceLabel.textColor = [UIColor colorWithWhite:0.25 alpha:1];
    [balanceRow addSubview:balanceLabel];
    [balanceLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(coin.mas_right).mas_offset(10);
        make.centerY.mas_equalTo(balanceRow);
    }];

    UILabel *checkLabel = [[UILabel alloc] init];
    checkLabel.text = @"✓";
    checkLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightMedium];
    checkLabel.textColor = [self pGreen];
    [balanceRow addSubview:checkLabel];
    [checkLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.mas_equalTo(balanceRow);
    }];

    // 密码框
    WCLPassWordView *passWord = [[WCLPassWordView alloc] init];
    passWord.backgroundColor = [UIColor whiteColor];
    passWord.passWordNum = 6;
    passWord.squareWidth = 40;
    passWord.pointRadius = 5;
    passWord.rectColor = [UIColor colorWithRed:243/255.0 green:243/255.0 blue:243/255.0 alpha:1];
    passWord.pointColor = [UIColor colorWithWhite:0.15 alpha:1];
    passWord.delegate = self;
    [panel addSubview:passWord];
    self.passWord = passWord;
    [passWord mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.mas_equalTo(panel);
        make.top.mas_equalTo(balanceRow.mas_bottom).mas_offset(25);
        make.height.mas_equalTo(40);
    }];

    // 自定义数字键盘
    [self p_buildKeypadInView:panel below:passWord];
}

- (UIColor *)pGreen {
    return [UIColor colorWithRed:0.10196078431372549 green:0.67843137254901964 blue:0.098039215686274508 alpha:1];
}

// 正版密码键盘的实心退格图标
static UIImage *YQFilledBackspaceImage(void) {
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(28, 20)];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef c = ctx.CGContext;
        UIBezierPath *shape = [UIBezierPath bezierPath];
        [shape moveToPoint:CGPointMake(9, 1)];
        [shape addLineToPoint:CGPointMake(27, 1)];
        [shape addLineToPoint:CGPointMake(27, 19)];
        [shape addLineToPoint:CGPointMake(9, 19)];
        [shape addLineToPoint:CGPointMake(1, 10)];
        [shape closePath];
        [[UIColor blackColor] setFill];
        [shape fill];
        UIBezierPath *cross = [UIBezierPath bezierPath];
        [cross moveToPoint:CGPointMake(14, 6)];
        [cross addLineToPoint:CGPointMake(21, 14)];
        [cross moveToPoint:CGPointMake(21, 6)];
        [cross addLineToPoint:CGPointMake(14, 14)];
        [[UIColor whiteColor] setStroke];
        cross.lineWidth = 1.8;
        cross.lineCapStyle = kCGLineCapRound;
        [cross stroke];
    }];
}

- (void)p_buildKeypadInView:(UIView *)panel below:(WCLPassWordView *)passWord {
    UIView *keys = [[UIView alloc] init];
    [panel addSubview:keys];
    [keys mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.and.bottom.mas_equalTo(panel);
        make.top.mas_equalTo(passWord.mas_bottom).mas_offset(24);
    }];

    // 最后一行是灰色底（0 与退格键）
    UIView *gray = [[UIView alloc] init];
    gray.backgroundColor = [UIColor colorWithRed:237/255.0 green:237/255.0 blue:237/255.0 alpha:1];
    [keys addSubview:gray];
    [gray mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.and.bottom.mas_equalTo(keys);
        make.height.mas_equalTo(89);
    }];

    UIColor *grid = [UIColor colorWithRed:229/255.0 green:229/255.0 blue:229/255.0 alpha:1];
    // 竖线（贯穿白色区和灰色区）
    for (NSInteger i = 1; i <= 2; i++) {
        UIView *line = [[UIView alloc] init];
        line.backgroundColor = grid;
        [keys addSubview:line];
        [line mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(i * 130);
            make.top.mas_equalTo(keys);
            make.width.mas_equalTo(0.6);
            make.height.mas_equalTo(220);
        }];
    }
    // 横线（前三行底边）
    for (NSInteger i = 0; i <= 3; i++) {
        UIView *line = [[UIView alloc] init];
        line.backgroundColor = grid;
        [keys addSubview:line];
        [line mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.and.right.mas_equalTo(keys);
            make.top.mas_equalTo(i * 55);
            make.height.mas_equalTo(0.6);
        }];
    }

    NSArray *titles = @[@"1",@"2",@"3",@"4",@"5",@"6",@"7",@"8",@"9"];
    for (NSInteger i = 0; i < titles.count; i++) {
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        [btn setTitle:titles[i] forState:UIControlStateNormal];
        [btn setTitleColor:[UIColor colorWithWhite:0.1 alpha:1] forState:UIControlStateNormal];
        btn.titleLabel.font = [UIFont systemFontOfSize:24];
        btn.tag = [titles[i] integerValue];
        [btn addTarget:self action:@selector(p_keyPressed:) forControlEvents:UIControlEventTouchUpInside];
        [keys addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo((i % 3) * 130);
            make.top.mas_equalTo((i / 3) * 55);
            make.width.mas_equalTo(130);
            make.height.mas_equalTo(55);
        }];
    }

    UIButton *zero = [UIButton buttonWithType:UIButtonTypeCustom];
    [zero setTitle:@"0" forState:UIControlStateNormal];
    [zero setTitleColor:[UIColor colorWithWhite:0.1 alpha:1] forState:UIControlStateNormal];
    zero.titleLabel.font = [UIFont systemFontOfSize:24];
    // 正版：0 键是独立白色圆角块，浮在灰底上
    zero.backgroundColor = [UIColor whiteColor];
    zero.layer.cornerRadius = 6;
    zero.layer.masksToBounds = YES;
    zero.tag = 0;
    [zero addTarget:self action:@selector(p_keyPressed:) forControlEvents:UIControlEventTouchUpInside];
    [keys addSubview:zero];
    [zero mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(140);
        make.top.mas_equalTo(168);
        make.width.mas_equalTo(110);
        make.height.mas_equalTo(49);
    }];

    UIButton *del = [UIButton buttonWithType:UIButtonTypeCustom];
    [del setImage:YQFilledBackspaceImage() forState:UIControlStateNormal];
    del.tag = 100;
    [del addTarget:self action:@selector(p_keyPressed:) forControlEvents:UIControlEventTouchUpInside];
    [keys addSubview:del];
    [del mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(260);
        make.top.mas_equalTo(165);
        make.width.mas_equalTo(130);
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
        // 先设置数据，再加到视图树（viewDidLoad 会用到 money / payeeName）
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
    [self.view layoutIfNeeded];
    CGAffineTransform target = self.panelView.transform;
    self.panelView.transform = CGAffineTransformMakeTranslation(0, 607);
    [UIView animateWithDuration:0.25 animations:^{
        self.maskView.alpha = 1;
        self.panelView.transform = target;
    }];
}

- (IBAction)disMissAction:(id)sender {
    [UIView animateWithDuration:0.2 animations:^{
        self.maskView.alpha = 0;
        self.panelView.transform = CGAffineTransformMakeTranslation(0, 607);
    } completion:^(BOOL finished) {
        [self.view removeFromSuperview];
        [self removeFromParentViewController];
    }];
}

#pragma mark - WCLPassWordViewDelegate -
- (void)passWordCompleteInput:(WCLPassWordView *)passWord {
    [UIView animateWithDuration:0.2 animations:^{
        self.maskView.alpha = 0;
        self.panelView.transform = CGAffineTransformMakeTranslation(0, 607);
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
