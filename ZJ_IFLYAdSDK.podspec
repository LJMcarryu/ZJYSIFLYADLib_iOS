# ZJ 萤石定制 SDK：开屏、插屏和信息流（含视频）。

Pod::Spec.new do |s|
  s.name     = 'ZJ_IFLYAdSDK'
  s.version = '6.6.2'
  s.summary  = 'ZJ_IFLYAdSDK —— ZJ 萤石媒体定制广告 SDK（开屏/插屏/信息流，含视频）。'
  s.homepage = 'https://github.com/LJMcarryu/ZJYSIFLYADLib_iOS'
  s.author   = { 'LJMcarryu' => 'jmliu6@iflytek.com' }
  s.source = { :http => 'https://download-adsdk.voiceads.cn/ios_sdk/6.6.2/zjys/ZJ_IFLYAdSDK-6.6.2.zip', :sha256 => 'a9440f268cbcd64d373856af07a2d85f853d25567cd98ab13a554ca12742cbb3' }
  s.license  = { :type => 'MIT', :file => 'LICENSE' }
  s.platform = :ios, '11.0'
  s.static_framework = true
  s.vendored_frameworks = 'ZJ_IFLYAdSDK.xcframework'
  s.resources = ['ZJ_YSAdSDK.bundle']
  s.pod_target_xcconfig = { 'OTHER_LDFLAGS' => '$(inherited) -ObjC' }
  # 静态 XCFramework 最终由宿主 App 链接，必须把 -ObjC 传播到 aggregate/user target。
  s.user_target_xcconfig = { 'OTHER_LDFLAGS' => '$(inherited) -ObjC' }
  s.frameworks = 'AdSupport'
  # iOS 14 起使用 ATT；弱链接保证 iOS 11～13 不要求该系统 framework 存在。
  s.weak_frameworks = 'AppTrackingTransparency'
end
