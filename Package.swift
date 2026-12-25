// swift-tools-version:5.9

// ZJ 萤石定制 SDK；product 自动包含资源与隐私清单。
// 在宿主 App target 的 Other Linker Flags 中添加 -ObjC。

import PackageDescription

let package = Package(
    name: "ZJ_IFLYAdSDK",
    // 6.6.0 目标二进制继续按 iOS 11 构建；资源由资源 target 同步投递。
    platforms: [
        .iOS("11.0"),
    ],
    products: [
        .library(name: "ZJ_IFLYAdSDK", targets: ["ZJ_IFLYAdSDK", "ZJ_IFLYAdSDKResources"]),
    ],
    targets: [
        .binaryTarget(
            name: "ZJ_IFLYAdSDK",
            url: "https://download-adsdk.voiceads.cn/ios_sdk/6.6.2-beta.2/zjys/ZJ_IFLYAdSDK.xcframework.zip",
            checksum: "a8dc0a668b479626899bad192fa3abcae2ea6a8a17d232d324e8bef3a2a13474"
        ),
        .target(
            name: "ZJ_IFLYAdSDKResources",
            path: "spm/ZJ_IFLYAdSDKResources",
            resources: [
                .copy("ZJ_YSAdSDK.bundle"),
            ]
        ),
    ]
)
