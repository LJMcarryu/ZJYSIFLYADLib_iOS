# SwiftPM 接入示例

此独立示例固定使用 SDK `6.6.2`；仓库当前发布版本另见[根 README](../README.md)。工程包含与本仓 CocoaPods Demo 对应的广告示例页面，应用 Bundle Identifier 独立，可以分别安装对比。示例源码是生成时的独立副本。

## 获取示例

下载 [GitHub main 分支源码 ZIP](https://github.com/LJMcarryu/ZJYSIFLYADLib_iOS/archive/refs/heads/main.zip)，解压后进入 `ZJYSIFLYADLib_iOS-main/ZJYSIFLYADLibSwiftPMSimple/`。必须下载完整源码，不能只下载工程文件或准备脚本。也可使用 Git：

```bash
git clone --branch main --single-branch https://github.com/LJMcarryu/ZJYSIFLYADLib_iOS.git
cd ZJYSIFLYADLib_iOS/ZJYSIFLYADLibSwiftPMSimple
```

以下命令均在这个示例目录执行。历史 Tag 的示例不会随 main 更新；运行前核对本页、依赖锁文件及资源版本。将 SDK 接入自己的 App 时，请按[接入指南](../docs/接入指南/README.md)操作。

## 运行

无需运行 `pod install`。打开共享 workspace：

```bash
open ZJYSIFLYADLibSwiftPMSimple.xcworkspace
```

Xcode 自动从 `https://github.com/LJMcarryu/ZJYSIFLYADLib_iOS.git` 解析 **Exact Version 6.6.2**，选择的 Product 为 **ZJ_IFLYAdSDK**；二进制从 TOS 下载。首次解析后检查共享 workspace 的 `Package.resolved`。解析后核对版本与提交；更新依赖时重新生成并提交锁文件，勿手工修改。初次构建需联网，后续不要同时添加 Pods 或手动 framework。

在 Xcode 选择 **ZJYSIFLYADLibSwiftPMSimple** scheme，再选择模拟器或真机。真机运行时设置自己的 Team 与 Bundle Identifier，替换源码 `Supporting Files` 中的广告位配置。示例 ID 不保证填充。工程最低声明 iOS 11.0，实际可用系统范围需结合所用 Xcode 与 SDK 验证。

App target 已配置 `$(inherited) -ObjC`、`AdSupport.framework` 和 Optional 的 `AppTrackingTransparency.framework`。请保留应用隐私流程与系统授权处理；构建通过不代表广告已成功加载或展示。

页面使用与各广告形式 API 见[接入指南](../docs/接入指南/README.md)；广告位宏、页面按钮与回调观察见 [CocoaPods 示例说明](../ZJ_IFLYAdSDKSimple/README.md)。本副本的源码目录仍为 `ZJ_IFLYAdSDKSimple/`，请修改本副本中的配置文件。运行后检查首页 SDK 版本；日志或请求失败须按实际回调和系统日志定位，编译通过与广告有填充分开检查。

## 构建检查

```bash
xcodebuild -workspace ZJYSIFLYADLibSwiftPMSimple.xcworkspace \
  -scheme ZJYSIFLYADLibSwiftPMSimple -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO build
```

## 已验证范围

`6.6.2`（2026-12-28）。从 GitHub 解析 Exact Version `6.6.2`，示例的 `Package.resolved` 固定同版 Tag，二进制从 TOS 下载。已在 iOS 18.5 模拟器和 iPhone 11（iOS 18.5）上完成安装与启动，并核对 App 内的 SDK 资源和隐私清单。实际广告加载和展示需使用宿主广告位联调。

### 历史验证

2026-11-24，固定 SDK `6.5.4`，使用 Xcode 26.2 完成 Debug 的 iOS Simulator arm64 和 iOS 设备 arm64 构建，并核对依赖身份、链接符号、资源及隐私清单。设备架构构建关闭代码签名。未安装或运行 App，未验证广告加载、填充、展示、点击跳转、签名分发、x86_64 或 iOS 11 设备运行。

## 版本维护

发布时同步此示例的 SDK 依赖。更新依赖时同时更新工程、锁文件或资产摘要、同版资源及说明，并重新验证模拟器与设备架构。不得混用不同版本的库与资源。`示例来源.json` 记录示例源码来源和当前 SDK 依赖。
