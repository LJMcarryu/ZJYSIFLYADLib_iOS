# ZJ 萤石广告 SDK

<!-- ifly-fast-release-notice:start -->
当前版本：`6.6.2`。本仓 CocoaPods、SwiftPM 和手动示例已通过 iOS 18.5 模拟器及 iPhone 11 真机的安装与启动检查。广告加载和展示请使用宿主的实际广告位联调。

<!-- ifly-release-status: {"version":"6.6.2","status":"FAST_UNVERIFIED","distribution":"tos","releaseUrl":"https://download-adsdk.voiceads.cn/ios_sdk/6.6.2/zjys/fast-release-record.json"} -->

<!-- ifly-fast-release-notice:end -->

提供开屏、插屏和自渲染信息流，支持图片与视频素材，最低 iOS 11.0。

本仓提供 `6.6.2` 版本的接入材料，支持 Swift Package Manager（推荐）、CocoaPods 和手动集成。实际发布进度以 `release-state.json` 为准。

## 三种接入示例

| 接入方式 | 独立示例 | 首次准备 |
| --- | --- | --- |
| SwiftPM | [ZJYSIFLYADLibSwiftPMSimple](ZJYSIFLYADLibSwiftPMSimple/README.md) | 直接打开示例 workspace，Xcode 解析远程包 |
| CocoaPods | [ZJ_IFLYAdSDKSimple](ZJ_IFLYAdSDKSimple/README.md) | 在示例目录运行 `pod install` |
| 手动集成 | [ZJYSIFLYADLibManualSimple](ZJYSIFLYADLibManualSimple/README.md) | 运行示例内 `准备SDK.py`，再打开 workspace |

各示例固定的 SDK 版本与运行步骤以其 README 为准。一次只选择一种集成方式。

## 接入入口

- [完整接入指南](docs/接入指南/README.md)
- [CocoaPods 示例](ZJ_IFLYAdSDKSimple/README.md)
- [更新记录](CHANGELOG.md)

```objc
#import <ZJ_IFLYAdSDK/ZJ_IFLYAdSDK.h>
```

模块和 Pod 名为 `ZJ_IFLYAdSDK`，类名使用 `ZJ_IFLY` 前缀，业务方法与代理回调使用 `zj_` 前缀。初始化方法、系统协议方法和属性访问器沿用原名。

升级或迁移时替换旧 SDK 与资源包，勿同时链接旧 SDK。SwiftPM 与手动集成需在 App target 添加 `-ObjC`；手动集成同时复制 `ZJ_YSAdSDK.bundle`。


