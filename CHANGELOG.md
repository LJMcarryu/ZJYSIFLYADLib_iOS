# 更新记录

## [6.6.2] - 发布说明

<!-- ifly-release-status: {"version":"6.6.2","status":"FAST_UNVERIFIED","distribution":"tos","releaseUrl":"https://download-adsdk.voiceads.cn/ios_sdk/6.6.2/zjys/fast-release-record.json"} -->

修复插屏视频广告跳转其他 App 或切到后台后返回可能停播的问题。

优化广告加载与视频首帧表现。

SDK 自动生成的请求 ID 已改为 `AD_<UUID>`。如需获取请求时间，请读取时间字段。自行传入请求 ID 的接入方无需调整。

## [6.6.2-beta.2] - 发布说明

修复插屏视频广告跳转其他 App 或切到后台后返回可能停播的问题。

优化广告加载与视频首帧表现。接入方式与公开 API 不变，无需迁移。

## [6.6.2-beta.1] - 发布说明

SDK 自动生成的请求 ID 已改为 `AD_<UUID>`。如需获取请求时间，请读取时间字段。自行传入请求 ID 的接入方无需调整。

## [6.6.0] - 发布说明



开屏图片按展示区域适配。留白较大时完整显示图片，并用同图模糊背景填充留白。

CocoaPods 用户请将 Podfile 中的旧版本声明替换为 `pod 'ZJ_IFLYAdSDK', :podspec => 'https://download-adsdk.voiceads.cn/ios_sdk/6.6.0/zjys/ZJ_IFLYAdSDK.podspec'`，再运行 `pod install`。

## [6.5.7] - 发布说明



外置资源包恢复为 `ZJ_YSAdSDK.bundle`。从 6.5.6 手动升级时，请替换资源包并更新工程引用。

## [6.5.6] - 发布说明

SDK 模块更名为 `ZJ_IFLYAdSDK`。升级时请同步更新依赖、导入和资源包引用。

## [6.5.5] - 发布说明

更新 CocoaPods、SwiftPM 和手动接入示例。

## [6.5.4] - 发布说明

修复信息流广告打开竖屏落地页时可能反复旋转的问题。

## [6.5.3] - 发布说明

<a id="653-变更"></a>

新增 SwiftPM 和手动接入示例。

## 6.5.3-beta.2

预发布版支持开屏、插屏和自渲染信息流，支持图片与视频素材。
