//
//  TLPayViewControllerViewController.h
//  TLChat
//
//  Created by Yang on 17/6/3.
//  Copyright © 2017年 李伯坤. All rights reserved.
//

#import "TLViewController.h"

@interface TLPayViewControllerViewController : TLViewController
@property (weak, nonatomic) IBOutlet UITextField *moneyTxt;
@property (weak, nonatomic) IBOutlet UIButton *payBtn;

/// 收款人名字（可编辑）
@property (nonatomic, strong) UITextField *payeeField;
/// 收款人头像（可点击从相册更换）
@property (nonatomic, strong) UIImageView *avatarView;
@end
