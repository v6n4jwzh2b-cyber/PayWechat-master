//
//  MobClick.h
//  TLChat
//
//  No-op stub that replaces the obsolete UMengAnalytics 3.6.6 pod.
//  The old SDK archive contains a filename that cannot be extracted on
//  modern macOS/CocoaPods, so analytics is disabled while keeping the
//  same API used by the app.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, MobClickReportPolicy) {
    BATCH = 0,
    REALTIME = 1
};

@interface MobClick : NSObject

+ (void)startWithAppkey:(NSString *)appKey
           reportPolicy:(MobClickReportPolicy)policy
              channelId:(NSString *)channelId;

+ (void)beginLogPageView:(NSString *)pageName;
+ (void)endLogPageView:(NSString *)pageName;
+ (void)event:(NSString *)eventId;

@end
