#import "ZJ_IFLYNativeViewController.h"

#import "ZJ_IFLYADUtil.h"
#import <ZJ_IFLYAdSDK/ZJ_IFLYAdSDK.h>

static NSInteger const ZJ_NativeFeedDemoAdRow = 4;
static NSInteger const ZJ_NativeFeedDemoRowCount = 16;
static NSString *const ZJ_NativeFeedDemoContentCellIdentifier = @"zj-native-feed-content";
static NSString *const ZJ_NativeFeedDemoAdCellIdentifier = @"zj-native-feed-ad";
static NSString *const ZJ_NativeFeedDemoAdItemIdentifier = @"zj-native-feed-stable-ad-item";

typedef void (^ZJ_NativeFeedDemoRenderCompletion)(BOOL ready, NSString *_Nullable failureReason);

/// 列表数据层中的逻辑广告条目。stableIdentifier 不随 Cell 复用变化；媒体只持有 Ad，
/// 数据层持有同一广告对象，使条目离屏后仍可恢复展示。
@interface ZJ_NativeFeedDemoItem : NSObject

@property (nonatomic, copy) NSString *stableIdentifier;
@property (nonatomic, strong, nullable) ZJ_IFLYNativeFeedAd *ad;
@property (nonatomic, assign) NSUInteger generation;

- (instancetype)initWithStableIdentifier:(NSString *)stableIdentifier;

@end

@implementation ZJ_NativeFeedDemoItem

- (instancetype)initWithStableIdentifier:(NSString *)stableIdentifier {
    self = [super init];
    if (self) {
        _stableIdentifier = [stableIdentifier copy];
    }
    return self;
}

@end

/// 可复用的广告 Cell。Cell 只负责渲染 UI、生成 Binder，并在离屏/复用时按容器反注册；
/// Cell 负责当前容器的渲染、挂载和解绑。
@interface ZJ_NativeFeedDemoTableViewCell : UITableViewCell

- (void)renderAd:(ZJ_IFLYNativeFeedAd *)ad completion:(ZJ_NativeFeedDemoRenderCompletion)completion;
- (ZJ_IFLYNativeFeedAdViewBinder *)viewBinderForAd:(ZJ_IFLYNativeFeedAd *)ad;
- (void)detachAdFromContainer;
- (void)updateVideoMessage:(NSString *)message visible:(BOOL)visible;

@end

@interface ZJ_NativeFeedDemoTableViewCell ()

@property (nonatomic, assign) NSUInteger renderGeneration;
@property (nonatomic, strong) UIView *adContainer;
@property (nonatomic, strong) UIView *videoView;
@property (nonatomic, strong) UILabel *placeholderLabel;
@property (nonatomic, strong) UIImageView *singleImageView;
@property (nonatomic, copy) NSArray<UIImageView *> *multipleImageViews;
@property (nonatomic, strong) UILabel *adBadgeLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIButton *ctaButton;
@property (nonatomic, strong) UIButton *closeButton;

@end


@implementation ZJ_NativeFeedDemoTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self zj_demoConfigureCell];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self zj_demoConfigureCell];
    }
    return self;
}

- (void)zj_demoConfigureCell {
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.backgroundColor = UIColor.whiteColor;

    self.adContainer = [[UIView alloc] initWithFrame:CGRectZero];
    self.adContainer.translatesAutoresizingMaskIntoConstraints = NO;
    self.adContainer.backgroundColor = UIColor.whiteColor;
    self.adContainer.layer.cornerRadius = 8;
    self.adContainer.layer.borderColor = [UIColor colorWithWhite:0.86 alpha:1.0].CGColor;
    self.adContainer.layer.borderWidth = 1;
    self.adContainer.clipsToBounds = YES;
    [self.contentView addSubview:self.adContainer];

    UILayoutGuide *margins = self.contentView.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [self.adContainer.leadingAnchor constraintEqualToAnchor:margins.leadingAnchor],
        [self.adContainer.trailingAnchor constraintEqualToAnchor:margins.trailingAnchor],
        [self.adContainer.topAnchor constraintEqualToAnchor:margins.topAnchor],
        [self.adContainer.bottomAnchor constraintEqualToAnchor:margins.bottomAnchor],
    ]];

    self.videoView = [[UIView alloc] initWithFrame:CGRectZero];
    self.videoView.backgroundColor = [UIColor colorWithRed:0.11 green:0.12 blue:0.14 alpha:1.0];
    self.videoView.layer.cornerRadius = 6;
    self.videoView.clipsToBounds = YES;
    [self.adContainer addSubview:self.videoView];

    self.placeholderLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.placeholderLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.placeholderLabel.textAlignment = NSTextAlignmentCenter;
    self.placeholderLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    self.placeholderLabel.font = [UIFont systemFontOfSize:14];
    [self.videoView addSubview:self.placeholderLabel];

    self.singleImageView = [[UIImageView alloc] initWithFrame:CGRectZero];
    self.singleImageView.backgroundColor = [UIColor colorWithWhite:0.95 alpha:1.0];
    self.singleImageView.contentMode = UIViewContentModeScaleAspectFill;
    self.singleImageView.clipsToBounds = YES;
    self.singleImageView.layer.cornerRadius = 6;
    [self.adContainer addSubview:self.singleImageView];

    NSMutableArray<UIImageView *> *multipleImageViews = [NSMutableArray arrayWithCapacity:3];
    for (NSUInteger index = 0; index < 3; index++) {
        UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectZero];
        imageView.backgroundColor = [UIColor colorWithWhite:0.95 alpha:1.0];
        imageView.contentMode = UIViewContentModeScaleAspectFill;
        imageView.clipsToBounds = YES;
        imageView.layer.cornerRadius = 6;
        [self.adContainer addSubview:imageView];
        [multipleImageViews addObject:imageView];
    }
    self.multipleImageViews = multipleImageViews;

    self.adBadgeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.adBadgeLabel.textAlignment = NSTextAlignmentCenter;
    self.adBadgeLabel.textColor = UIColor.whiteColor;
    self.adBadgeLabel.font = [UIFont systemFontOfSize:10];
    self.adBadgeLabel.backgroundColor = [UIColor colorWithWhite:0.3 alpha:0.45];
    self.adBadgeLabel.layer.cornerRadius = 4;
    self.adBadgeLabel.clipsToBounds = YES;
    [self.adContainer addSubview:self.adBadgeLabel];

    self.closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.closeButton.backgroundColor = [UIColor colorWithWhite:0.3 alpha:0.45];
    self.closeButton.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    [self.closeButton setTitle:@"×" forState:UIControlStateNormal];
    [self.closeButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [self.adContainer addSubview:self.closeButton];

    self.ctaButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.ctaButton.backgroundColor = UIColor.systemBlueColor;
    self.ctaButton.layer.cornerRadius = 5;
    self.ctaButton.clipsToBounds = YES;
    self.ctaButton.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    [self.ctaButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [self.adContainer addSubview:self.ctaButton];

    self.descLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.descLabel.font = [UIFont systemFontOfSize:13];
    self.descLabel.textColor = UIColor.darkGrayColor;
    self.descLabel.numberOfLines = 1;
    self.descLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [self.adContainer addSubview:self.descLabel];

    [self zj_demoResetCard];
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat width = CGRectGetWidth(self.adContainer.bounds);
    if (width <= 0) {
        return;
    }
    CGFloat padding = 12;
    CGFloat mediaWidth = width - padding * 2;
    CGFloat mediaHeight = 170;
    CGRect mediaFrame = CGRectMake(padding, padding, mediaWidth, mediaHeight);
    self.videoView.frame = mediaFrame;
    self.placeholderLabel.frame = self.videoView.bounds;
    self.singleImageView.frame = mediaFrame;

    CGFloat imageGap = 4;
    CGFloat imageWidth = floor((mediaWidth - imageGap * 2) / 3.0);
    for (NSUInteger index = 0; index < self.multipleImageViews.count; index++) {
        CGFloat x = padding + (imageWidth + imageGap) * index;
        CGFloat itemWidth = index == self.multipleImageViews.count - 1
                                ? CGRectGetMaxX(mediaFrame) - x
                                : imageWidth;
        self.multipleImageViews[index].frame = CGRectMake(x, padding, itemWidth, mediaHeight);
    }

    CGFloat rowY = CGRectGetMaxY(mediaFrame) + 10;
    CGFloat rowHeight = 28;
    CGFloat badgeWidth = 42;
    CGFloat badgeHeight = 20;
    CGFloat closeSide = 28;
    CGFloat gap = 8;
    self.adBadgeLabel.frame = CGRectMake(padding,
                                         rowY + (rowHeight - badgeHeight) * 0.5,
                                         badgeWidth,
                                         badgeHeight);
    self.closeButton.frame = CGRectMake(width - padding - closeSide, rowY, closeSide, closeSide);
    self.closeButton.layer.cornerRadius = closeSide * 0.5;

    CGFloat ctaWidth = 72;
    self.ctaButton.frame = CGRectMake(CGRectGetMinX(self.closeButton.frame) - gap - ctaWidth,
                                      rowY + 2,
                                      ctaWidth,
                                      rowHeight - 4);
    CGFloat descX = CGRectGetMaxX(self.adBadgeLabel.frame) + gap;
    CGFloat descRight = self.ctaButton.hidden ? CGRectGetMinX(self.closeButton.frame)
                                              : CGRectGetMinX(self.ctaButton.frame);
    self.descLabel.frame = CGRectMake(descX, rowY, MAX(0, descRight - gap - descX), rowHeight);
}

- (void)renderAd:(ZJ_IFLYNativeFeedAd *)ad completion:(ZJ_NativeFeedDemoRenderCompletion)completion {
    // 可见行 reload 可能不会先触发 prepareForReuse。必须在改写媒体子视图前按容器反注册，
    // 避免上一条广告的手势、曝光或播放器继续作用于新 UI。
    [self detachAdFromContainer];
    NSUInteger generation = self.renderGeneration;

    ZJ_IFLYNativeFeedAdData *data = ad.adData;
    if (!data || ![data zj_isMaterialComplete] ||
        data.materialType == ZJ_IFLYNativeFeedAdMaterialTypeUnknown) {
        if (completion) {
            completion(NO, @"素材不完整或类型未知");
        }
        return;
    }

    BOOL clickable = [self zj_demoIsClickableData:data];
    self.adBadgeLabel.hidden = NO;
    self.adBadgeLabel.text = data.adSourceMark.length > 0 ? data.adSourceMark : @"广告";
    self.closeButton.hidden = NO;
    NSString *primaryText = data.appName.length > 0 ? data.appName
                                                    : (data.title.length > 0 ? data.title : data.brand);
    NSString *secondaryText = data.desc.length > 0 ? data.desc : data.content;
    self.descLabel.text = primaryText.length > 0 && secondaryText.length > 0
                              ? [NSString stringWithFormat:@"%@ · %@", primaryText, secondaryText]
                              : (primaryText.length > 0
                                     ? primaryText
                                     : (secondaryText.length > 0 ? secondaryText : @"广告"));
    self.ctaButton.hidden = !clickable;
    [self.ctaButton setTitle:(clickable ? (data.ctaText.length > 0 ? data.ctaText : @"查看详情") : nil)
                    forState:UIControlStateNormal];
    [self setNeedsLayout];

    if (data.materialType == ZJ_IFLYNativeFeedAdMaterialTypeVideo) {
        self.videoView.hidden = NO;
        self.placeholderLabel.hidden = NO;
        self.placeholderLabel.text = @"视频等待曝光后自动播放";
        if (completion) {
            completion(YES, nil);
        }
        return;
    }

    NSArray<NSString *> *imageURLs = data.imageURLs;
    if (data.materialType == ZJ_IFLYNativeFeedAdMaterialTypeSingleImage) {
        NSString *imageURL = imageURLs.firstObject;
        self.videoView.hidden = NO;
        self.placeholderLabel.hidden = NO;
        self.placeholderLabel.text = @"图片加载中…";
        __weak typeof(self) weakSelf = self;
        [ZJ_IFLYADUtil loadImageWithURLString:imageURL
                                  completion:^(UIImage *image, NSError *error) {
                                      __strong typeof(weakSelf) self = weakSelf;
                                      if (!self || self.renderGeneration != generation) {
                                          return;
                                      }
                                      if (!image) {
                                          if (completion) {
                                              completion(NO, error.localizedDescription ?: @"图片加载失败");
                                          }
                                          return;
                                      }
                                      self.videoView.hidden = YES;
                                      self.placeholderLabel.hidden = YES;
                                      self.singleImageView.image = image;
                                      self.singleImageView.hidden = NO;
                                      if (completion) {
                                          completion(YES, nil);
                                      }
                                  }];
        return;
    }

    NSUInteger imageCount = MIN(imageURLs.count, self.multipleImageViews.count);
    if (imageCount < 2) {
        if (completion) {
            completion(NO, @"多图素材不足两张");
        }
        return;
    }

    self.videoView.hidden = NO;
    self.placeholderLabel.hidden = NO;
    self.placeholderLabel.text = @"多图加载中…";
    dispatch_group_t group = dispatch_group_create();
    __block NSUInteger loadedCount = 0;
    __weak typeof(self) weakSelf = self;
    for (NSUInteger index = 0; index < imageCount; index++) {
        dispatch_group_enter(group);
        [ZJ_IFLYADUtil loadImageWithURLString:imageURLs[index]
                                  completion:^(UIImage *image, NSError *error) {
                                      (void)error;
                                      __strong typeof(weakSelf) self = weakSelf;
                                      if (self && self.renderGeneration == generation && image) {
                                          UIImageView *imageView = self.multipleImageViews[index];
                                          imageView.image = image;
                                          imageView.hidden = NO;
                                          loadedCount += 1;
                                      }
                                      dispatch_group_leave(group);
                                  }];
    }
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        __strong typeof(weakSelf) self = weakSelf;
        if (!self || self.renderGeneration != generation) {
            return;
        }
        if (loadedCount < 2) {
            if (completion) {
                completion(NO, @"多图成功图片不足两张");
            }
            return;
        }
        self.videoView.hidden = YES;
        self.placeholderLabel.hidden = YES;
        if (completion) {
            completion(YES, nil);
        }
    });
}

- (ZJ_IFLYNativeFeedAdViewBinder *)viewBinderForAd:(ZJ_IFLYNativeFeedAd *)ad {
    ZJ_IFLYNativeFeedAdData *data = ad.adData;
    BOOL video = data.materialType == ZJ_IFLYNativeFeedAdMaterialTypeVideo;
    BOOL multipleImages = data.materialType == ZJ_IFLYNativeFeedAdMaterialTypeMultipleImages;
    BOOL clickable = [self zj_demoIsClickableData:data];

    NSMutableArray<UIView *> *mediaViews = [NSMutableArray array];
    if (video) {
        [mediaViews addObject:self.videoView];
    } else if (multipleImages) {
        for (UIImageView *imageView in self.multipleImageViews) {
            if (!imageView.hidden && imageView.image) {
                [mediaViews addObject:imageView];
            }
        }
    } else {
        [mediaViews addObject:self.singleImageView];
    }

    ZJ_IFLYNativeFeedAdViewBinder *binder = [[ZJ_IFLYNativeFeedAdViewBinder alloc] init];
    binder.containerView = self.adContainer;
    NSMutableArray<UIView *> *renderViews = [mediaViews mutableCopy];
    [renderViews addObjectsFromArray:@[self.adBadgeLabel, self.descLabel, self.closeButton]];
    if (clickable) {
        [renderViews addObject:self.ctaButton];
    }
    binder.renderViews = renderViews;
    // nil 会回退为整容器可点击；Exposure / Unknown 必须显式传空数组。
    if (clickable) {
        NSMutableArray<UIView *> *clickViews = [mediaViews mutableCopy];
        [clickViews addObject:self.ctaButton];
        binder.clickViews = clickViews;
    } else {
        binder.clickViews = @[];
    }
    binder.closeView = self.closeButton;
    binder.videoView = video ? self.videoView : nil;
    binder.imageView = video ? nil : (UIImageView *)mediaViews.firstObject;
    binder.descView = self.descLabel;
    binder.adSourceView = self.adBadgeLabel;
    binder.ctaView = clickable ? self.ctaButton : nil;
    return binder;
}

- (void)detachAdFromContainer {
    self.renderGeneration += 1;
    [ZJ_IFLYNativeFeedAd zj_detachAdFromContainerView:self.adContainer];
    [self zj_demoResetVisuals];
}

- (void)prepareForReuse {
    [super prepareForReuse];
    [self detachAdFromContainer];
}

- (void)updateVideoMessage:(NSString *)message visible:(BOOL)visible {
    self.placeholderLabel.text = message;
    self.placeholderLabel.hidden = !visible;
}

- (BOOL)zj_demoIsClickableData:(ZJ_IFLYNativeFeedAdData *)data {
    return data.interactionType == ZJ_IFLYNativeFeedAdInteractionTypeRedirect ||
           data.interactionType == ZJ_IFLYNativeFeedAdInteractionTypeDownload;
}

- (void)zj_demoResetCard {
    self.renderGeneration += 1;
    [self zj_demoResetVisuals];
}

- (void)zj_demoResetVisuals {
    // 视频展示由容器级 detach 清理；媒体同时清理自己的图片和文案。
    self.videoView.hidden = NO;
    self.placeholderLabel.hidden = NO;
    self.placeholderLabel.text = @"等待加载广告";
    self.singleImageView.hidden = YES;
    self.singleImageView.image = nil;
    for (UIImageView *imageView in self.multipleImageViews) {
        imageView.hidden = YES;
        imageView.image = nil;
    }
    self.adBadgeLabel.hidden = YES;
    self.adBadgeLabel.text = @"广告";
    self.descLabel.text = @"";
    self.ctaButton.hidden = YES;
    [self.ctaButton setTitle:nil forState:UIControlStateNormal];
    self.closeButton.hidden = YES;
    [self setNeedsLayout];
}

@end


@interface ZJ_IFLYNativeViewController ()
    <UITableViewDataSource, UITableViewDelegate, ZJ_IFLYNativeFeedAdDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UISegmentedControl *slotControl;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) ZJ_NativeFeedDemoItem *adItem;
@property (nonatomic, assign) NSUInteger loadGeneration;
@property (nonatomic, weak, nullable) ZJ_NativeFeedDemoTableViewCell *visibleAdCell;
@property (nonatomic, weak, nullable) ZJ_NativeFeedDemoTableViewCell *attachedAdCell;
@property (nonatomic, copy, nullable) NSString *visibleAdItemIdentifier;

- (void)startLoadingAdItem;
- (BOOL)attachCurrentAdToCell:(ZJ_NativeFeedDemoTableViewCell *)cell;
- (void)continueDisplayingAdItemAfterCellDetached;
- (void)retireCurrentAdItem;

@end


@implementation ZJ_IFLYNativeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"信息流列表复用";
    self.view.backgroundColor = UIColor.whiteColor;
    self.adItem = [[ZJ_NativeFeedDemoItem alloc] initWithStableIdentifier:ZJ_NativeFeedDemoAdItemIdentifier];
    [self setupUI];
    [self log:@"列表复用：数据层持有广告，Cell 离屏时解绑，回屏后重新挂载同一广告"];
}

- (void)dealloc {
    [self retireCurrentAdItem];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.adItem.ad.hasVideoTemplate) {
        [self.adItem.ad zj_pausePlay];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.adItem.ad.hasVideoTemplate && self.visibleAdCell) {
        [self.adItem.ad zj_resumePlay];
    }
}

- (void)setupUI {
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 64;
    [self.tableView registerClass:UITableViewCell.class
           forCellReuseIdentifier:ZJ_NativeFeedDemoContentCellIdentifier];
    [self.tableView registerClass:ZJ_NativeFeedDemoTableViewCell.class
           forCellReuseIdentifier:ZJ_NativeFeedDemoAdCellIdentifier];
    [self.view addSubview:self.tableView];

    CGFloat margin = 16;
    CGFloat width = CGRectGetWidth(self.view.bounds);
    CGFloat contentWidth = width - margin * 2;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 256)];

    UILabel *desc = [ZJ_IFLYADUtil
        createSectionTitleWithText:@"向下滚动让广告 Cell 离屏，再滚回：同一稳定条目会恢复原广告，曝光前后均可复用。"
                             frame:CGRectMake(margin, 12, contentWidth, 38)];
    [header addSubview:desc];

    self.slotControl = [[UISegmentedControl alloc] initWithItems:@[@"单图", @"多图", @"视频"]];
    self.slotControl.frame = CGRectMake(margin, 58, contentWidth, 32);
    self.slotControl.selectedSegmentIndex = 0;
    [header addSubview:self.slotControl];

    CGFloat buttonWidth = (contentWidth - 8) / 2.0;
    UIButton *loadButton = [ZJ_IFLYADUtil createADTypeButtonWithFrame:CGRectMake(margin, 100, buttonWidth, 42)
                                                              title:@"加载 / 换一条"
                                                             target:self
                                                             action:@selector(reloadAdItem)];
    [header addSubview:loadButton];

    UIButton *destroyButton = [ZJ_IFLYADUtil
        createADTypeButtonWithFrame:CGRectMake(margin + buttonWidth + 8, 100, buttonWidth, 42)
                              title:@"永久淘汰"
                             target:self
                             action:@selector(destroyAdItem)];
    destroyButton.backgroundColor = UIColor.systemRedColor;
    [header addSubview:destroyButton];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(margin, 150, contentWidth, 22)];
    self.statusLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    self.statusLabel.textColor = UIColor.systemBlueColor;
    self.statusLabel.text = @"广告行进入屏幕时自动加载";
    [header addSubview:self.statusLabel];

    self.logView = [ZJ_IFLYADUtil createLogTextViewWithFrame:CGRectMake(margin, 180, contentWidth, 64)];
    [header addSubview:self.logView];
    self.tableView.tableHeaderView = header;
}

- (void)reloadAdItem {
    [self retireCurrentAdItem];
    [self startLoadingAdItem];
}

- (void)destroyAdItem {
    [self retireCurrentAdItem];
    [self updateStatus:@"逻辑广告条目已永久淘汰" color:[ZJ_IFLYADUtil demoTealColor]];
    [self log:@"容器 zj_detachAdFromContainerView: → 释放最后一个 Ad 强引用（zj_destroy 可选）"];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return ZJ_NativeFeedDemoRowCount;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == ZJ_NativeFeedDemoAdRow) {
        return [tableView dequeueReusableCellWithIdentifier:ZJ_NativeFeedDemoAdCellIdentifier
                                               forIndexPath:indexPath];
    }

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:ZJ_NativeFeedDemoContentCellIdentifier
                                                            forIndexPath:indexPath];
    cell.textLabel.text = [NSString stringWithFormat:@"内容行 %ld", (long)indexPath.row + 1];
    cell.textLabel.textColor = [ZJ_IFLYADUtil demoSecondaryLabelColor];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return indexPath.row == ZJ_NativeFeedDemoAdRow ? 250 : 64;
}

- (void)tableView:(UITableView *)tableView
 willDisplayCell:(UITableViewCell *)cell
forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row != ZJ_NativeFeedDemoAdRow ||
        ![cell isKindOfClass:ZJ_NativeFeedDemoTableViewCell.class]) {
        return;
    }

    ZJ_NativeFeedDemoTableViewCell *adCell = (ZJ_NativeFeedDemoTableViewCell *)cell;
    self.visibleAdCell = adCell;
    self.visibleAdItemIdentifier = self.adItem.stableIdentifier;

    ZJ_IFLYNativeFeedAd *ad = self.adItem.ad;
    if (ad.adData) {
        // SDK 处理同 Ad 迁移、同容器幂等和 UIKit 新旧 Cell 回调乱序；媒体无需判断首次/复用。
        [self attachCurrentAdToCell:adCell];
        return;
    }

    if (!ad) {
        [self startLoadingAdItem];
    }
}

- (void)tableView:(UITableView *)tableView
didEndDisplayingCell:(UITableViewCell *)cell
forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (![cell isKindOfClass:ZJ_NativeFeedDemoTableViewCell.class]) {
        return;
    }

    ZJ_NativeFeedDemoTableViewCell *adCell = (ZJ_NativeFeedDemoTableViewCell *)cell;
    [adCell detachAdFromContainer];
    if (self.attachedAdCell == adCell) {
        self.attachedAdCell = nil;
    }
    if (self.visibleAdCell == adCell) {
        self.visibleAdCell = nil;
        self.visibleAdItemIdentifier = nil;
    }

    // UIKit 可能先回调新 Cell 的 willDisplay，再回调旧 Cell 的 didEndDisplaying。
    // 旧容器真正反注册后，再对仍可见的新 Cell 重试；媒体无需记录首次展示或复用状态。
    [self continueDisplayingAdItemAfterCellDetached];
}

#pragma mark - Logical ad item lifecycle

- (void)startLoadingAdItem {
    if (self.adItem.ad) {
        return;
    }

    NSString *adUnitId = __TYPED_ONE_NATIVE_AD_UNIT_ID__;
    if (self.slotControl.selectedSegmentIndex == 1) {
        adUnitId = __TYPED_MORE_NATIVE_AD_UNIT_ID__;
    } else if (self.slotControl.selectedSegmentIndex == 2) {
        adUnitId = __FEED_VIDEO_AD_UNIT_ID__;
    }

    self.loadGeneration += 1;
    self.adItem.generation = self.loadGeneration;
    ZJ_IFLYNativeFeedAd *ad = [[ZJ_IFLYNativeFeedAd alloc] initWithAdUnitId:adUnitId];
    self.adItem.ad = ad;
    ad.delegate = self;
    ad.currentViewController = self;
    ad.muteOnStart = YES;

    [self updateStatus:@"正在加载稳定广告条目" color:UIColor.systemBlueColor];
    [self log:[NSString stringWithFormat:@"Load adUnitId=%@", adUnitId]];
    [ad zj_loadAdWithRequestConfig:[ZJ_IFLYADUtil mediaSampleRequestConfig]];
}

- (BOOL)attachCurrentAdToCell:(ZJ_NativeFeedDemoTableViewCell *)cell {
    ZJ_NativeFeedDemoItem *item = self.adItem;
    ZJ_IFLYNativeFeedAd *ad = item.ad;
    if (!cell || !ad || !ad.adData) {
        return NO;
    }
    if (self.attachedAdCell == cell) {
        return YES;
    }

    NSUInteger generation = item.generation;
    __weak typeof(self) weakSelf = self;
    __weak typeof(cell) weakCell = cell;
    __weak ZJ_IFLYNativeFeedAd *weakAd = ad;
    [cell renderAd:ad
        completion:^(BOOL ready, NSString *failureReason) {
            __strong typeof(weakSelf) self = weakSelf;
            __strong typeof(weakCell) cell = weakCell;
            ZJ_IFLYNativeFeedAd *ad = weakAd;
            if (!self || !cell || self.adItem != item || self.adItem.ad != ad ||
                self.adItem.generation != generation ||
                self.visibleAdCell != cell ||
                ![self.visibleAdItemIdentifier isEqualToString:item.stableIdentifier]) {
                return;
            }

            if (!ready) {
                [self log:[NSString stringWithFormat:@"媒体渲染失败：%@", failureReason ?: @"未知"]];
                [cell detachAdFromContainer];
                if (self.attachedAdCell && self.attachedAdCell != cell) {
                    [self updateStatus:@"等待旧广告容器离屏" color:[ZJ_IFLYADUtil demoIndigoColor]];
                    return;
                }
                [self updateStatus:@"素材渲染失败" color:UIColor.systemRedColor];
                [self retireCurrentAdItem];
                return;
            }

            ZJ_IFLYAdError *error = nil;
            BOOL attached = [ad zj_attachWithViewBinder:[cell viewBinderForAd:ad]
                                                      error:&error];
            if (!attached) {
                // attach 可能同步触发 delegate；先确认失败仍属于当前代次，再处理。
                if (self.adItem != item || self.adItem.ad != ad || self.adItem.generation != generation) {
                    return;
                }
                [self log:[NSString stringWithFormat:@"attach 失败 %@",
                                                   [ZJ_IFLYADUtil summaryForError:error]]];
                [cell detachAdFromContainer];
                if (self.attachedAdCell && self.attachedAdCell != cell) {
                    [self updateStatus:@"等待旧广告容器离屏" color:[ZJ_IFLYADUtil demoIndigoColor]];
                    return;
                }
                BOOL expired = error.errorCode == ZJ_IFLYAdErrorCodeNativeFeedAdExpired;
                BOOL invalidAd = ![ad zj_isAdValid];
                [self retireCurrentAdItem];
                if ((expired || invalidAd) && self.visibleAdCell == cell) {
                    [self log:@"旧容器已反注册；过期广告释放后请求替换广告"];
                    [self startLoadingAdItem];
                } else {
                    [self updateStatus:@"信息流挂载失败" color:UIColor.systemRedColor];
                }
                return;
            }

            if (self.visibleAdCell != cell || self.adItem != item || self.adItem.ad != ad ||
                self.adItem.generation != generation) {
                [cell detachAdFromContainer];
                return;
            }
            self.attachedAdCell = cell;
            [self updateStatus:@"广告挂载成功" color:UIColor.systemGreenColor];
            [self log:@"attach success：广告已挂载到当前 Cell"];
        }];
    return YES;
}

- (void)continueDisplayingAdItemAfterCellDetached {
    ZJ_NativeFeedDemoTableViewCell *visibleCell = self.visibleAdCell;
    ZJ_NativeFeedDemoItem *item = self.adItem;
    if (!visibleCell || !item.ad || !item.ad.adData ||
        ![self.visibleAdItemIdentifier isEqualToString:item.stableIdentifier]) {
        return;
    }
    [self attachCurrentAdToCell:visibleCell];
}

- (void)retireCurrentAdItem {
    ZJ_IFLYNativeFeedAd *ad = self.adItem.ad;
    if (!ad) {
        return;
    }

    self.loadGeneration += 1;
    self.adItem.generation = self.loadGeneration;
    self.adItem.ad = nil;

    ZJ_NativeFeedDemoTableViewCell *attachedCell = self.attachedAdCell;
    ZJ_NativeFeedDemoTableViewCell *visibleCell = self.visibleAdCell;
    self.attachedAdCell = nil;
    if (attachedCell) {
        [attachedCell detachAdFromContainer];
    }
    if (visibleCell && visibleCell != attachedCell) {
        [visibleCell detachAdFromContainer];
    }
    ad.delegate = nil;
    // 正常永久淘汰只需释放最后一个 Ad 强引用；仍要暂存 Ad 却需提前终止时才调用 zj_destroy。
}

#pragma mark - Status and logs

- (void)updateStatus:(NSString *)text color:(UIColor *)color {
    self.statusLabel.text = text;
    self.statusLabel.textColor = color;
}

- (void)log:(NSString *)text {
    [ZJ_IFLYADUtil appendLog:text toTextView:self.logView];
    ZJ_IFLYSampleLogInfo(@"NativeFeedList", @"%@", text);
}

#pragma mark - ZJ_IFLYNativeFeedAdDelegate

- (void)zj_nativeFeedAdDidLoad:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad != self.adItem.ad) {
        return;
    }

    [self log:[NSString stringWithFormat:@"didLoad materialType=%ld %@",
                                         (long)ad.materialType,
                                         [ZJ_IFLYADUtil bidInfoSummaryForAd:ad]]];
    [self updateStatus:@"广告已加载，等待广告 Cell" color:[ZJ_IFLYADUtil demoIndigoColor]];
    ZJ_NativeFeedDemoTableViewCell *visibleCell = self.visibleAdCell;
    if (visibleCell) {
        [self attachCurrentAdToCell:visibleCell];
    }
}

- (void)zj_nativeFeedAdDidRender:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad == self.adItem.ad) {
        [self log:@"nativeFeedAdDidRender"];
    }
}

- (void)zj_nativeFeedAdDidExpose:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad == self.adItem.ad) {
        [self log:@"nativeFeedAdDidExpose（同一逻辑广告仅一次）"];
        [self updateStatus:@"信息流已曝光" color:UIColor.systemGreenColor];
    }
}

- (void)zj_nativeFeedAdDidClick:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad == self.adItem.ad) {
        [self log:@"nativeFeedAdDidClick"];
    }
}

- (void)zj_nativeFeedAdDidClose:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad != self.adItem.ad) {
        return;
    }
    [self log:@"nativeFeedAdDidClose"];
    [self retireCurrentAdItem];
    [self updateStatus:@"信息流已关闭" color:[ZJ_IFLYADUtil demoTealColor]];
}

- (void)zj_nativeFeedAd:(ZJ_IFLYNativeFeedAd *)ad didFailWithError:(ZJ_IFLYAdError *)error {
    if (ad != self.adItem.ad) {
        return;
    }
    [self log:[NSString stringWithFormat:@"nativeFeedAd didFailWithError %@",
                                           [ZJ_IFLYADUtil summaryForError:error]]];
    [self updateStatus:@"信息流加载失败" color:UIColor.systemRedColor];
    [self retireCurrentAdItem];
}

- (void)zj_nativeFeedAd:(ZJ_IFLYNativeFeedAd *)ad
 didFailToRenderWithError:(ZJ_IFLYAdError *)error {
    if (ad == self.adItem.ad) {
        [self log:[NSString stringWithFormat:@"nativeFeedAd didFailToRender %@",
                                               [ZJ_IFLYADUtil summaryForError:error]]];
    }
}

- (void)zj_nativeFeedAdDidStartPlay:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad == self.adItem.ad && self.visibleAdCell) {
        [self.visibleAdCell updateVideoMessage:@"视频播放中" visible:NO];
        [self log:@"nativeFeedAdDidStartPlay"];
    }
}

- (void)zj_nativeFeedAdDidPausePlay:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad == self.adItem.ad && self.visibleAdCell) {
        [self.visibleAdCell updateVideoMessage:@"视频已暂停" visible:YES];
        [self log:@"nativeFeedAdDidPausePlay"];
    }
}

- (void)zj_nativeFeedAdDidResumePlay:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad == self.adItem.ad && self.visibleAdCell) {
        [self.visibleAdCell updateVideoMessage:@"视频播放中" visible:NO];
        [self log:@"nativeFeedAdDidResumePlay"];
    }
}

- (void)zj_nativeFeedAdDidPlayFinish:(ZJ_IFLYNativeFeedAd *)ad {
    if (ad == self.adItem.ad && self.visibleAdCell) {
        [self.visibleAdCell updateVideoMessage:@"视频播放完成" visible:YES];
        [self log:@"nativeFeedAdDidPlayFinish"];
    }
}

- (void)zj_nativeFeedAd:(ZJ_IFLYNativeFeedAd *)ad
 didFailToPlayWithError:(ZJ_IFLYAdError *)error {
    if (ad == self.adItem.ad && self.visibleAdCell) {
        [self.visibleAdCell updateVideoMessage:@"视频播放失败" visible:YES];
        [self log:[NSString stringWithFormat:@"nativeFeedAd didFailToPlay %@",
                                               [ZJ_IFLYADUtil summaryForError:error]]];
    }
}

- (void)zj_nativeFeedAd:(ZJ_IFLYNativeFeedAd *)ad didJumpWithSuccess:(BOOL)success {
    if (ad == self.adItem.ad) {
        [self log:[NSString stringWithFormat:@"nativeFeedAd didJumpWithSuccess=%@",
                                               success ? @"YES" : @"NO"]];
    }
}

@end
