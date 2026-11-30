// swift-tools-version:5.9

// Release CI 将本次正式二进制和受版本控制的资源复制到本清单旁，
// 以本地 binaryTarget 实际构建 SwiftPM 产品，再链接最小消费端。

import PackageDescription

let package = Package(
    name: "ZJ_IFLYAdSDKReleaseValidation",
    platforms: [
        .iOS("11.0"),
    ],
    products: [
        .library(
            name: "ZJ_IFLYAdSDK",
            targets: ["ZJ_IFLYAdSDK", "ZJ_IFLYAdSDKResources"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "ZJ_IFLYAdSDK",
            path: "ZJ_IFLYAdSDK.xcframework"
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
