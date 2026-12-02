//
//  WCLPassWordView.m
//  Youqun
//
//  Created by 王崇磊 on 16/6/1.
//  Copyright © 2016年 W_C__L. All rights reserved.
//

#import "WCLPassWordView.h"

@interface WCLPassWordView ()

@property (strong, nonatomic) NSMutableString *textStore;//保存密码的字符串

@end

@implementation WCLPassWordView

static NSString  * const MONEYNUMBERS = @"0123456789";

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self p_setup];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self p_setup];
        [self becomeFirstResponder];
    }
    return self;
}

- (void)p_setup {
    self.textStore = [NSMutableString string];
    self.squareWidth = 45;
    self.passWordNum = 6;
    self.pointRadius = 6;
    self.rectColor = [UIColor colorWithRed:51.0/255.0 green:51.0/255.0 blue:51.0/255.0 alpha:1.0];
    self.pointColor = [UIColor colorWithRed:223.0/255.0 green:223.0/255.0 blue:223.0/255.0 alpha:1.0];
}

/**
 *  设置正方形的边长
 */
- (void)setSquareWidth:(CGFloat)squareWidth {
    _squareWidth = squareWidth;
    [self setNeedsDisplay];
}

/**
 *  设置键盘的类型
 */
- (UIKeyboardType)keyboardType {
    return UIKeyboardTypeNumberPad;
}

/**
 *  设置密码的位数
 */
- (void)setPassWordNum:(NSUInteger)passWordNum {
    _passWordNum = passWordNum;
    [self setNeedsDisplay];
}

- (BOOL)becomeFirstResponder {
    if ([self.delegate respondsToSelector:@selector(passWordBeginInput:)]) {
        [self.delegate passWordBeginInput:self];
    }
    return [super becomeFirstResponder];
}

/**
 *  是否能成为第一响应者
 */
- (BOOL)canBecomeFirstResponder {
    return YES;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (![self isFirstResponder]) {
        [self becomeFirstResponder];
    }
}

#pragma mark - UIKeyInput
/**
 *  用于显示的文本对象是否有任何文本
 */
- (BOOL)hasText {
    return self.textStore.length > 0;
}

/**
 *  插入文本
 */
- (void)insertText:(NSString *)text {
    if (self.textStore.length < self.passWordNum) {
        //判断是否是数字
        NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:MONEYNUMBERS] invertedSet];
        NSString*filtered = [[text componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
        BOOL basicTest = [text isEqualToString:filtered];
        if(basicTest) {
            [self.textStore appendString:text];
            if ([self.delegate respondsToSelector:@selector(passWordDidChange:)]) {
                [self.delegate passWordDidChange:self];
            }
            if (self.textStore.length == self.passWordNum) {
                if ([self.delegate respondsToSelector:@selector(passWordCompleteInput:)]) {
                    [self.delegate passWordCompleteInput:self];
                }
            }
            [self setNeedsDisplay];
        }
    }
}

/**
 *  删除文本
 */
- (void)deleteBackward {
    if (self.textStore.length > 0) {
        [self.textStore deleteCharactersInRange:NSMakeRange(self.textStore.length - 1, 1)];
        if ([self.delegate respondsToSelector:@selector(passWordDidChange:)]) {
            [self.delegate passWordDidChange:self];
        }
    }
    [self setNeedsDisplay];
}

// Only override drawRect: if you perform custom drawing.
- (void)drawRect:(CGRect)rect {
    CGFloat height = rect.size.height;
    CGFloat width = rect.size.width;
    CGFloat gap = 8;
    CGFloat total = self.squareWidth * self.passWordNum + gap * (self.passWordNum - 1);
    CGFloat x0 = (width - total) / 2.0;
    CGFloat y = (height - self.squareWidth) / 2.0;
    CGContextRef context = UIGraphicsGetCurrentContext();
    // 6 个独立的浅灰圆角块
    for (NSUInteger i = 0; i < self.passWordNum; i++) {
        CGRect box = CGRectMake(x0 + i * (self.squareWidth + gap), y, self.squareWidth, self.squareWidth);
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:box cornerRadius:3];
        [self.rectColor setFill];
        [path fill];
    }
    // 已输入的黑点
    CGContextSetFillColorWithColor(context, self.pointColor.CGColor);
    for (NSUInteger i = 1; i <= self.textStore.length; i++) {
        CGFloat cx = x0 + (i - 1) * (self.squareWidth + gap) + self.squareWidth / 2.0;
        CGContextAddArc(context, cx, y + self.squareWidth / 2.0, self.pointRadius, 0, M_PI * 2, YES);
        CGContextDrawPath(context, kCGPathFill);
    }
}

@end
