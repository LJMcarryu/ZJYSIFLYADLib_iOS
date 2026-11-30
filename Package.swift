// swift-tools-version:5.9

// ZJ 萤石定制 SDK；product 自动包含资源与隐私清单。
// 在宿主 App target 的 Other Linker Flags 中添加 -ObjC。

import PackageDescription

let package = Package(
    name: "ZJ_IFLYAdSDK",
    // 6.5.6 目标二进制继续按 iOS 11 构建；资源由资源 target 同步投递。
    platforms: [
        .iOS("11.0"),
    ],
    products: [
        .library(name: "ZJ_IFLYAdSDK", targets: ["ZJ_IFLYAdSDK", "ZJ_IFLYAdSDKResources"]),
    ],
    targets: [
        .binaryTarget(
            name: "ZJ_IFLYAdSDK",
            url: "https://download-adsdk.voiceads.cn/ios_sdk/6.5.6/zjys/ZJ_IFLYAdSDK.xcframework.zip",
            checksum: "08d2831673cb681dfdbdbc96a80050ca9d521cd1edd45f7e987568b8f7f50c7c"
        ),
        .target(
            name: "ZJ_IFLYAdSDKResources",
            path: "spm/ZJ_IFLYAdSDKResources",
            resources: [
                .copy("ZJ_IFLYAdSDK.bundle"),
            ]
        ),
    ]
)
