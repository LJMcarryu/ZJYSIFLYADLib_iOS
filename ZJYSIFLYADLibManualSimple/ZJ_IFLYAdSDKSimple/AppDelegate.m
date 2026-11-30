//
//  AppDelegate.m
//  ZJ_IFLYAdSDKSimple
//
//  Created by admin on 3.3.25.
//

#import "AppDelegate.h"
#import "ViewController.h"

#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <ZJ_IFLYAdSDK/ZJ_IFLYAdSDK.h>

@interface AppDelegate ()

@property (nonatomic, assign) BOOL didRequestTrackingAuthorization;

@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    ViewController *rootViewController = [[ViewController alloc] init];
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:rootViewController];
    self.window.rootViewController = navigationController;
    [self.window makeKeyAndVisible];

    /// 记录媒体个性化状态，不替代隐私同意、ATT 或广告请求控制。
    [ZJ_IFLYAdConfig zj_setPersonalizedEnabled:YES];
    /// 示例工程默认开启日志，媒体正式上线前可关闭。
    [ZJ_IFLYAdConfig zj_setLogEnabled:YES];

    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [self requestTrackingAuthorizationIfNeeded];
}

- (void)requestTrackingAuthorizationIfNeeded {
    if (@available(iOS 14, *)) {
        if (self.didRequestTrackingAuthorization) {
            return;
        }

        ATTrackingManagerAuthorizationStatus currentStatus = ATTrackingManager.trackingAuthorizationStatus;
        if (currentStatus != ATTrackingManagerAuthorizationStatusNotDetermined) {
            self.didRequestTrackingAuthorization = YES;
            ZJ_IFLYSampleLogInfo(@"ATT", @"trackingAuthorizationStatus=%ld", (long)currentStatus);
            return;
        }

        self.didRequestTrackingAuthorization = YES;
        [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
            ZJ_IFLYSampleLogInfo(@"ATT", @"trackingAuthorizationStatus=%ld", (long)status);
        }];
    }
}

@end
