//
//  TLConversationCell.m
//  TLChat
//
//  Created by 李伯坤 on 16/1/23.
//  Copyright © 2016年 李伯坤. All rights reserved.
//

#import "TLConversationCell.h"
#import <UIImageView+WebCache.h>
#import "NSDate+TLChat.h"

#define     CONV_SPACE_X            16.0f
#define     SEPARATOR_SPACE_X       74.0f
#define     CONV_AVATAR_TOP         9.0f
#define     CONV_AVATAR_SIZE        45.5f
#define     CONV_TEXT_GAP           10.0f
#define     CONV_RIGHT_SPACE        8.0f
#define     REDPOINT_WIDTH          10.0f

@interface TLConversationCell()

@property (nonatomic, strong) UIImageView *avatarImageView;

@property (nonatomic, strong) UILabel *usernameLabel;

@property (nonatomic, strong) UILabel *detailLabel;

@property (nonatomic, strong) UILabel *timeLabel;

@property (nonatomic, strong) UIImageView *remindImageView;

@property (nonatomic, strong) UIImageView *miniAppImageView;

@property (nonatomic, strong) UIView *redPointView;

@end

@implementation TLConversationCell

- (id) initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.leftSeparatorSpace = SEPARATOR_SPACE_X;
        
        [self.contentView addSubview:self.avatarImageView];
        [self.contentView addSubview:self.usernameLabel];
        [self.contentView addSubview:self.detailLabel];
        [self.contentView addSubview:self.timeLabel];
        [self.contentView addSubview:self.remindImageView];
        [self.contentView addSubview:self.miniAppImageView];
        [self.contentView addSubview:self.redPointView];
        
        [self p_addMasonry];
    }
    return self;
}

#pragma mark - Public Methods
- (void) setConversation:(TLConversation *)conversation
{
    _conversation = conversation;
    
    if ([conversation.avatarPath hasPrefix:@"msg_avatar_"]) {
        [self.avatarImageView setImage:TLImageNamedOrFile(conversation.avatarPath)];
    }
    else if (conversation.avatarPath.length > 0) {
        if ([conversation.avatarPath hasPrefix:@"/"]) {
            [self.avatarImageView setImage:[UIImage imageWithContentsOfFile:conversation.avatarPath]];
        }
        else {
            NSString *path = [NSFileManager pathUserAvatar:conversation.avatarPath];
            [self.avatarImageView setImage:TLImageNamedOrFile(path)];
        }
    }
    else if (conversation.avatarURL.length > 0){
        [self.avatarImageView sd_setImageWithURL:TLURL(conversation.avatarURL) placeholderImage:[UIImage imageNamed:DEFAULT_AVATAR_PATH]];
    }
    else {
        [self.avatarImageView setImage:nil];
    }
    [self.usernameLabel setText:conversation.partnerName];
    [self.detailLabel setText:conversation.content];
    [self.timeLabel setText:conversation.date.conversaionTimeInfo];
    switch (conversation.remindType) {
        case TLMessageRemindTypeNormal:
            [self.remindImageView setHidden:YES];
            break;
        case TLMessageRemindTypeClosed:
        case TLMessageRemindTypeNotLook:
        case TLMessageRemindTypeUnlike:
            [self.remindImageView setHidden:NO];
            [self.remindImageView setImage:[UIImage imageNamed:@"conv_remind_msg"]];
            break;
        default:
            break;
    }
    
    [self.miniAppImageView setHidden:!conversation.showMiniAppIcon];
    [self p_updateUsernameConstraints];
    
    self.conversation.isRead ? [self markAsRead] : [self markAsUnread];
}


/**
 *  标记为未读
 */
- (void) markAsUnread
{
    if (_conversation) {
        switch (_conversation.clueType) {
            case TLClueTypePointWithNumber:
            case TLClueTypePoint:
                [self.redPointView setHidden:NO];
                break;
            case TLClueTypeNone:
                
                break;
            default:
                break;
        }
    }
}

/**
 *  标记为已读
 */
- (void) markAsRead
{
    if (_conversation) {
        switch (_conversation.clueType) {
            case TLClueTypePointWithNumber:
            case TLClueTypePoint:
                [self.redPointView setHidden:YES];
                break;
            case TLClueTypeNone:
                
                break;
            default:
                break;
        }
    }
}

#pragma mark - Private Methods -
- (void)p_addMasonry
{
    [self.avatarImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(CONV_SPACE_X);
        make.top.mas_equalTo(CONV_AVATAR_TOP);
        make.width.and.height.mas_equalTo(CONV_AVATAR_SIZE);
    }];
    
    [self.usernameLabel setContentCompressionResistancePriority:100 forAxis:UILayoutConstraintAxisHorizontal];
    
    [self.detailLabel setContentCompressionResistancePriority:110 forAxis:UILayoutConstraintAxisHorizontal];
    [self.detailLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.mas_equalTo(self.avatarImageView.mas_bottom).mas_offset(-3.0);
        make.left.mas_equalTo(self.usernameLabel);
        make.right.mas_lessThanOrEqualTo(self.remindImageView.mas_left).mas_offset(-5.0);
    }];
    
    [self.timeLabel setContentCompressionResistancePriority:300 forAxis:UILayoutConstraintAxisHorizontal];
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.usernameLabel);
        make.right.mas_equalTo(self.contentView).mas_offset(-CONV_RIGHT_SPACE);
    }];
    
    [self.remindImageView setContentCompressionResistancePriority:310 forAxis:UILayoutConstraintAxisHorizontal];
    [self.remindImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(self.timeLabel);
        make.centerY.mas_equalTo(self.detailLabel);
        make.width.and.height.mas_equalTo(16.0);
    }];
    
    [self.miniAppImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(self.timeLabel.mas_left).mas_offset(-5.0);
        make.centerY.mas_equalTo(self.usernameLabel);
        make.width.and.height.mas_equalTo(17.0);
    }];
    
    [self.redPointView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.avatarImageView.mas_right).mas_offset(-2.0);
        make.centerY.mas_equalTo(self.avatarImageView.mas_top).mas_offset(4.0);
        make.width.and.height.mas_equalTo(REDPOINT_WIDTH);
    }];
    
    [self p_updateUsernameConstraints];
}

- (void)p_updateUsernameConstraints
{
    BOOL hasMiniIcon = !self.miniAppImageView.hidden;
    [self.usernameLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.avatarImageView.mas_right).mas_offset(CONV_TEXT_GAP);
        make.top.mas_equalTo(self.avatarImageView.mas_top).mas_offset(4.0);
        if (hasMiniIcon) {
            make.right.mas_lessThanOrEqualTo(self.miniAppImageView.mas_left).mas_offset(-5.0);
        }
        else {
            make.right.mas_lessThanOrEqualTo(self.timeLabel.mas_left).mas_offset(-5.0);
        }
    }];
}

#pragma mark - Getter
- (UIImageView *)avatarImageView
{
    if (_avatarImageView == nil) {
        _avatarImageView = [[UIImageView alloc] init];
        [_avatarImageView.layer setMasksToBounds:YES];
        [_avatarImageView.layer setCornerRadius:3.0f];
    }
    return _avatarImageView;
}

- (UILabel *)usernameLabel
{
    if (_usernameLabel == nil) {
        _usernameLabel = [[UILabel alloc] init];
        [_usernameLabel setFont:[UIFont fontConversationUsername]];
        [_usernameLabel setTextColor:TLColor(20.0, 20.0, 20.0, 1.0)];
    }
    return _usernameLabel;
}

- (UILabel *)detailLabel
{
    if (_detailLabel == nil) {
        _detailLabel = [[UILabel alloc] init];
        [_detailLabel setFont:[UIFont fontConversationDetail]];
        [_detailLabel setTextColor:TLColor(170.0, 170.0, 170.0, 1.0)];
    }
    return _detailLabel;
}

- (UILabel *)timeLabel
{
    if (_timeLabel == nil) {
        _timeLabel = [[UILabel alloc] init];
        [_timeLabel setFont:[UIFont fontConversationTime]];
        [_timeLabel setTextColor:TLColor(200.0, 200.0, 200.0, 1.0)];
    }
    return _timeLabel;
}

- (UIImageView *)remindImageView
{
    if (_remindImageView == nil) {
        _remindImageView = [[UIImageView alloc] init];
        [_remindImageView setContentMode:UIViewContentModeScaleAspectFit];
    }
    return _remindImageView;
}

- (UIImageView *)miniAppImageView
{
    if (_miniAppImageView == nil) {
        _miniAppImageView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"conv_mini_app"]];
        [_miniAppImageView setContentMode:UIViewContentModeScaleAspectFit];
        [_miniAppImageView setHidden:YES];
    }
    return _miniAppImageView;
}

- (UIView *)redPointView
{
    if (_redPointView == nil) {
        _redPointView = [[UIView alloc] init];
        [_redPointView setBackgroundColor:TLColor(250.0, 80.0, 82.0, 1.0)];
        
        [_redPointView.layer setMasksToBounds:YES];
        [_redPointView.layer setCornerRadius:REDPOINT_WIDTH / 2.0];
        [_redPointView setHidden:YES];
    }
    return _redPointView;
}

@end
