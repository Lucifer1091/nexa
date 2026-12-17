# Migrating from common_tools to nexa

`common_tools` is now split into the `nexa_*` packages. The quickest move is
to depend on the umbrella and replace every `common_tools` import with it:

```yaml
dependencies:
  nexa: ^0.1.0
```

```dart
import 'package:nexa/nexa.dart';
```

To depend on less, map each old entrypoint to its new library:

| `package:common_tools/...` | New import |
|---|---|
| `common_tools.dart` | `package:nexa_ui/nexa_ui.dart` + `package:nexa_theme/localization.dart` |
| `components.dart`, `components/*.dart`, `layout.dart`, `theme.dart`, `files.dart`, `utilities.dart` | `package:nexa_ui/<same path>` |
| `extensions/context.dart`, `extensions/widget.dart` | `package:nexa_ui/extensions/<same name>` |
| `extensions/date.dart`, `extensions/iterable.dart` | `package:nexa_core/date.dart` / `iterable.dart`; the Flutter parts (`TimeOfDay`, `DateTimeRange`) are in `package:nexa_ui/extensions/<same name>` |
| `extensions/duration.dart`, `map.dart`, `number.dart`, `string.dart` | `package:nexa_core/<same name>` |
| `localization.dart` | `package:nexa_theme/localization.dart` |
| `network.dart` | `package:nexa_network/nexa_network.dart` |
| `services.dart` | `package:nexa_services/nexa_services.dart`; `MyIPAddressService` and `MyJwtDecoder` are in `nexa_network` |
| URL launcher (`MyUrlLauncher`, `MyLaunchMode`, ...) | `package:nexa_services/url_launcher.dart` |

## Breaking changes

- **Flutter 3.50 and `material_ui`.** nexa requires Flutter 3.50+ and Dart
  3.14+, and uses `package:material_ui` and `package:cupertino_ui` instead of
  the deprecated `package:flutter/material.dart` and `cupertino.dart`. Those
  are separate copies of the libraries, so types such as `ThemeData` from
  `toMaterialTheme()` belong to `material_ui`. Migrate the app the same way:

  ```sh
  dart fix --apply --code=migrate_design_widgets
  ```

  If a dependency still uses `package:flutter/material.dart`, wrap the app in
  `MaterialUiCompatibilityBridge` (from `material_ui`) in `MaterialApp.builder`
  so its widgets see the theme and localizations.
- **`MyUILayer(platform: ...)`.** `MyUpload` and `MyLinkText` no longer call
  the image picker and `url_launcher` directly; they use the
  `MyPlatformDelegate` installed by `MyUILayer`. Pass
  `platform: const MyPlatformServices()` (from `nexa_services`). Without it,
  `MyUpload` throws an error that explains the fix, and `MyLinkText` needs an
  `onLinkTap`.
- **Font family names.** The Geist fonts ship in `nexa_theme`, so the families
  are `packages/nexa_theme/Geist` and `packages/nexa_theme/GeistMono`. Only
  code that hard-coded `packages/common_tools/Geist` is affected; `MyTypography`
  picks the right name.
- **`MyPickedFile` is an interface.** It is pure Dart now, with the same
  members and the same `fromPath` / `fromData` factories, but it can no longer
  be extended; implement it instead. Convert from and to `XFile` with
  `xFile.toMyPickedFile()` and `pickedFile.toXFile()` from `nexa_services`.
  Further changes:
  - Classes that implement `MyPickedFile` must add `bool get isInMemory`:
    `true` when the contents are held in memory and `path` is only a label.
    `toXFile()` uses it, so an in-memory file with a path keeps its bytes
    instead of pointing the `XFile` at a path that may not exist.
  - `MyPickedFile.fromData` no longer takes `length`; the size is always the
    number of bytes.
  - `fromData` takes `name` from the last segment of `path` when no `name` is
    given, as `fromPath` already did. Both decode URL paths, so
    `.../a%20b.pdf?x=1` gives `a b.pdf`.
  - Both factories guess `mimeType` from the extension when none is given;
    the lookup is public as `MyPickedFile.guessMimeType(fileName)`. Wrapped
    `XFile`s without a MIME type use the same guess.
  - `openRead` with an `end` past the end of the file stops at the end on
    every platform. In-memory and web files used to throw a `RangeError`.
  - `readAsBytes()` on in-memory and web files returns an unmodifiable view;
    copy it before changing it.
  - On the web, `lastModified()` without a given time is fixed when the file
    is created instead of changing on every call. Calls to `readAsBytes()`
    made at the same time share one fetch, a failed fetch is retried on the
    next call, and network failures throw a `StateError`. `saveTo` uses only
    the last segment of its path as the download name.
  - Files print as `MyPickedFile(photo.png, image/png, /path)`.
- **`Map.printDebug`** logs through the nexa logger, in debug builds only.
- **`MyBiometric.authenticate` returns a `MyBiometricResult`** instead of `bool`:
  `MyBiometricSuccess`, `MyBiometricCancelled`, `MyBiometricNotEnrolled`,
  `MyBiometricLockedOut(permanent:)`, `MyBiometricUnavailable` or
  `MyBiometricFailed(error)`. Use `result.isSuccess` for the old behaviour, or
  `switch` over it. The `message` parameter is now `reason`; pass `context:`
  to take the prompt from `MyTranslations.biometricReason`.
- **`MyNetworkClient.clearCache()`** is new; custom `MyNetworkClient`
  implementations must add it. Set `MyNetworkConfig.cacheScope` (for example
  `() => session.userId`) so cached responses are never shared between users,
  or call `clearCache()` on sign-out.
- **`nexa_network` API changes:**
  - **Caching:** `CacheMode` and the `CachePolicy.memory()` / `.disk()`
    constructors are gone; the mode never changed anything, because the
    client always used `cacheStore`. Write `MyCachePolicy(ttl: …)`.
    `allowStale` is now **`staleIfError`**, with a new meaning: an expired
    entry is used only when the request fails with a connection error, a
    timeout or a 5xx (it used to be served forever without refetching).
  - **`MyNetworkInterceptor.onResponse` is generic:** override
    `Future<MyNetworkResponse<T>> onResponse<T>(MyNetworkResponse<T> response)`
    and return `response.copyWith(…)` to change it. Building a new
    `NetworkResponse<dynamic>` used to crash the request with a `TypeError`.
  - **`MyIPAddressService.getIPAddress({version})` returns `Future<String>`**
    and throws `MyIPAddressException` on failure or an empty response.
    `IPAddressFormat`, `handleJSONResponse`, `defaultErrorMessage` and the
    `{status, ip_address}` map are gone, and `ipAddressVersion:` is now
    `version:`. The top-level `getIPAddress` changed the same way.
  - `RequestMethodX` is gone; `value` and `isIdempotent` are fields of
    `MyRequestMethod` itself, so `method.value` still works.
- **`nexa_services` API changes:**
  - **Pickers throw platform errors.** `MyFileService` used to return `null`
    for a denied permission or any other `PlatformException`, the same as a
    cancel. It now lets the `PlatformException` through; a cancel still
    returns `null`. `MyUpload` already handles it.
  - **Multiple picks return a list:** `pickMultipleImages`,
    `pickMultipleVideos` and `pickFiles` return `Future<List<MyPickedFile>>`
    (empty when cancelled) instead of a nullable list. Drop `?? []` and `?.`.
    Invalid or oversized files are dropped instead of failing the whole pick.
  - `maxLimit` below 1 throws an `ArgumentError`.
  - `MyImageConverter.toBase64String` throws an `ArgumentError` for an
    unsupported type instead of returning `''`, and the converters throw a
    `StateError` instead of a plain `Exception` when no Flutter view exists.
  - `ImageConverter.isCupertino` is gone; use `MyPlatform.isIOS ||
    MyPlatform.isMacOS` from nexa_ui.
  - `MyUrlLauncher.launch(isNewTab:)` is gone; pass `webOnlyWindowName:
    '_blank'` (new tab) or `'_self'`.
- **`nexa_theme` API changes:**
  - `MyColors.pick`, `pickOrNull`, `get` and `getOrNull` are gone. Use
    `MyColors.values[i]` (`pick(i)` counted from the end:
    `MyColors.values.reversed.elementAt(i)`). `MyColors.names` is now
    `static const`; it used to be an instance field nobody could reach.
  - `Color.getBrightness` is now `perceivedBrightness`, and `getLuminance` is
    gone; use Flutter's `computeLuminance()`. `mix` returns `Color`, not
    `Color?`.
  - `MyColorScheme.fromName` throws an `ArgumentError` for an unknown name
    instead of an `Exception`, and `MyColorScheme.schemes` is `static final`
    (it can't be used in `const` expressions).
  - `MyColorScheme.fromJson` throws a `FormatException` naming the token for
    a missing or invalid color, and `fromColors` an `ArgumentError`; both
    used to fail on a null check in release builds.
  - `MyTheme.of` throws a `FlutterError` without a `MyTheme` above it; the
    new `MyTheme.maybeOf` returns `null`. `MyThemeAnimationState` is private.
  - `MyColors`, `MyRadius`, `MyRadi`, `MyBorderRadius` and `MyBoxShadows` are
    `abstract final`.
- **`nexa_ui` API changes:**
  - `MyOtpState.registeredOTPs` is a read-only view; slots register and
    unregister through `registerSlot` / `unregisterSlot`. `values` is no
    longer `final`, so it can follow a changed `maxLength`.
  - New, all optional: `Country.areaCodes`, `MyOtp.readOnly`,
    `FocusableControlState.showFocusHighlight`,
    `MyBottomSheet.buildBottomSheetContent(color:)`,
    `BottomSheetRoute(useSafeArea:)`,
    `MyImageProvider.precache(headers:, cache:)`,
    `MyTailChatBubbleType.copyWith(padding:)`, and
    `MyDateRangePickerDialog(minRangeDays:, maxRangeDays:)`.
  - More optional parameters: `MyDialog.show(useRootNavigator:,
    routeSettings:)`, `MyDialogScaffold(scrollable:)`, and `semanticsLabel`
    on `MyLoadingController.show` / `run` and `MyLoadingOverlay.show` /
    `async`. `MyToast.debugActiveToastCount` is new, for tests.
  - `MySlidePopupRoute.startFocusListener` / `stopFocusListener` take an
    optional (unused) `BuildContext`; only subclasses that override them
    need updating.
  - `MyAnchorAuto.followTargetOnResize` is removed: popups always follow
    their target.
  - New for long lists: `MyIndexes(itemCount:, itemBuilder:, itemExtent:)`
    builds rows lazily (`builder` is now optional), and
    `MySelectItemBuilder(itemExtent:, indexOfValue:, shrinkWrap:)`.
  - `MyCheckboxGroup(ids:)` lists every id, so `toggleAll` and
    `controller.hasUnchecked()` cover checkboxes that aren't built yet
    (`hasUnchecked`'s count argument is now optional).
    `MyCheckboxGroupInherited` is an `InheritedModel<String>` and no longer
    `const`; `getCheckBoxStateById` is deprecated in favour of
    `checkStateOf`. The `notify` argument of `toggle` / `toggleAll` is
    ignored.
  - `MyTreeItemNode` / `MyTreeRootNode` take an optional `key`, and
    `MyTreeNode` has `key` and `indeterminate` getters. Nodes compare by key
    and state, not by their whole subtree, and the tree helpers
    (`selectNode`, `expandNode`, `replaceNode`, ...) match nodes by key: a
    freshly built lookalike node no longer matches, a stale copy of the same
    node does. Give nodes keys when you rebuild them from data.
  - New optional parameters: `MySlidingToastSetting.maxVisible`,
    `MyTimeCounter(updateInterval:)`, `MyReadMoreText(selectable:)`; new
    `MySkeletonScope`. nexa_ui now depends on `package:clock`.
- **`LifecycleEventHandler.isPaused`** can no longer be assigned; it, and
  `stateCurrent`, now read the binding's real lifecycle state.
- **`List.replaceWhere(predicate, newElement: / replaceWith:)`**, which
  replaced only the first match, is now **`updateFirstWhere`**. Two `List`
  extensions both defined `replaceWhere`, so a plain call didn't compile.
  `list.replaceWhere(test, replacement)` (every match, in place, returns
  `bool`) and the lazy `Iterable.replaceWhere` are unchanged.
- **TDesign names are gone.** Rename:

  | common_tools | nexa_ui |
  |---|---|
  | `TDSwipeCell` | `MySwipeCell` |
  | `TDSwipeCellAction` | `MySwipeCellAction` |
  | `TDSwipeCellPanel` | `MySwipeCellPanel` |
  | `TDSwipeDirection` | `MySwipeDirection` |
  | `TDPopupBottomDisplayPanel` | `MyPopupBottomDisplayPanel` |
  | `TDPopupBottomConfirmPanel` | `MyPopupBottomConfirmPanel` |
  | `TDPopupCenterPanel` | `MyPopupCenterPanel` |
  | `MyRadioGroup(directionalTdRadios:)` | `MyRadioGroup(radios:)` |
  | `Position` (range slider thumb) | `MySliderThumb` |

- **`nexa_core` utilities take the `My` prefix.** Rename:

  | common_tools | nexa_core |
  |---|---|
  | `Regex` | `MyRegex` |
  | `RegexFileType` | `MyFileType` |
  | `RegexMatcher` | `MyRegexMatcher` |
  | `Guid` | `MyGuid` |
  | `TimeUtils` | `MyStopwatch` |
  | `TimeAgo` | `MyTimeAgo` |
  | `Debouncer` | `MyDebouncer` |
  | `Throttler` | `MyThrottler` |
  | `InMemoryCache` | `MyCache` |
  | `CancelableRetry` | `MyCancelableRetry` |
  | `CancelableOperation` | `MyCancelableOperation` |
  | `CancelableCompleter` | `MyCancelableCompleter` |

  `MyPickedFile` and the `logger` instance keep their names.

- **`nexa_network` types take the `My` prefix.** Add `My` to every class,
  enum, typedef and exception (`NetworkClient` → `MyNetworkClient`,
  `DioNetworkClient` → `MyDioNetworkClient`, `NotFoundNetworkException` →
  `MyNotFoundNetworkException`, and so on), except:

  | common_tools | nexa_network |
  |---|---|
  | `LogLevel` | `MyNetworkLogLevel` (nexa_core already has `MyLogLevel`) |
  | `ResponseDecoder` | `MyNetworkResponseDecoder` |
  | `RequestMethodX` | removed; its members are on `MyRequestMethod` |
  | `getIPAddress`, `createDioDownloadDelegate` | unchanged (functions) |

  The full list: `MyAuthRefreshStrategy`, `MyCachePolicy`, `MyCacheScope`,
  `MyCacheStore`, `MyMemoryCacheStore`, `MyNetworkCacheEntry`,
  `MyConnectivityProbe`, `MyDioCancelToken`, `MyDioDownloadDelegate`,
  `MyDioNetworkClient`, `MyDownloadArtifact`, `MyPreparedDownload`,
  `MyDownloadRequest`, `MyDownloadResult`, `MyIPAddressException`,
  `MyIPAddressService`, `MyIPAddressVersion`, `MyJwtDecoder`,
  `MyNetworkCancelToken`, `MyNetworkClient`, `MyNetworkConfig`,
  `MyNetworkException` and its twelve subclasses, `MyNetworkInterceptor`,
  `MyNetworkLogSink`, `MyNetworkLoggerConfig`, `MyNetworkRequest`,
  `MyNetworkResponse`, `MyProgressCallback`, `MyRequestMethod`,
  `MyRetryPolicy` and `MyTokenProvider`.
- **`nexa_services` types take the `My` prefix:**

  | common_tools | nexa_services |
  |---|---|
  | `FileService` | `MyFileService` |
  | `ImageConverter` | `MyImageConverter` |
  | `UrlLauncher` | `MyUrlLauncher` |
  | `PlatformServices` | `MyPlatformServices` |
  | `Biometric` | `MyBiometric` |
  | `BiometricResult` and its six subclasses | `MyBiometricResult`, `MyBiometricSuccess`, `MyBiometricCancelled`, `MyBiometricNotEnrolled`, `MyBiometricLockedOut`, `MyBiometricUnavailable`, `MyBiometricFailed` |
  | `XFileToMyPickedFile` (extension) | `MyXFileToPickedFile` |
- **`nexa_theme` extensions and scroll behavior take the `My` prefix:**
  `StringToColor` → `MyStringToColor`, `HexColor` → `MyColorExtension`,
  `ContextThemeExtension` → `MyContextTheme`, `ContextTypographyExtension` →
  `MyContextTypography`, `NoThumbScrollBehavior` →
  `MyNoThumbScrollBehavior`. Only code that names an extension explicitly
  (or hides it in an import) needs to change.
- **`nexa_ui` types take the `My` prefix.** Add `My` to every exported
  class, enum, typedef, mixin and extension (`Gap` → `MyGap`, `ToastStyle` →
  `MyToastStyle`, `Clipboard` → `MyClipboard`, `ProgressIndicator` →
  `MyProgressIndicator`, and so on), except:

  | common_tools | nexa_ui |
  |---|---|
  | `GapPackageListExtension` | `MyGapListExtension` |
  | `SliverGapPackageListExtension` | `MySliverGapListExtension` |
  | `ToastController` | `MyToastHandle` (the value `MyToast.show` returns) |
  | `ImageBg` | `MyRandomImageBackground` |
  | `ImageColor` | `MyRandomImageColor` |
  | `ImageSet` | `MyRandomImageSet` |
  | `ImageType` | `MyRandomImageFormat` |
  | `TextStyleX` | `MyTextStyleExtension` (also takes `fallback` from the former `TextStyleExtension`) |
  | `WidgetExtensions` | `MyWidgetExtension` |
  | `WidgetListMapping` (`list.toWidgetList(f)`) | removed: use `[...?list?.map(f)]` |
  | `EdgeInsetsX` (`insets.except(...)`) | removed: use `insets.copyWith(...)` or `EdgeInsets.fromLTRB` |
  | `FHUScaffoldMessengerExtension` (`context.showSnackBar` and the other messenger shortcuts) | removed: use `ScaffoldMessenger.of(context)`, or nexa_ui's toasts |
  | `BuildContextPlatformExtension` | `MyContextPlatformExtension` |
  | `AppLifecycleStateExt` | `MyAppLifecycleStateExtension` |
  | `ProviderReadExt` | `MyProviderReadExtension` |
  | `ProviderWatchExt` | `MyProviderWatchExtension` |
  | `FormStateX` | `MyFormKeyExtension` |
  | `GlobalKeyExt` | `MyGlobalKeyExtension` |
  | `StateExtensions` (`safeSetState`) | removed: write `if (!mounted) return;` before `setState` |
  | `AsyncSnapshotExt` | `MyAsyncSnapshotExtension` |
  | `TextStyleExtension` | merged into `MyTextStyleExtension` |
  | `TrimMode.Length` / `TrimMode.Line` | `MyTrimMode.length` / `MyTrimMode.line` |

  Only code that names an extension explicitly (or hides it in an import)
  needs to change for the extension renames. Four internals that appear in
  public signatures were renamed too: `SliverStickyHeaderState` →
  `MySliverStickyHeaderState`, `ScrollSpeedController` →
  `MyScrollSpeedController`, `SliderMeasureData` → `MySliderMeasureData` and
  `MouseAreaRegistry` → `MyMouseAreaRegistry`. The full list, by area:

  - Gap: `MyAnimatedGap`, `MyGap`, `MyMaxGap`, `MyMinGap`,
    `MySliverAnimatedGap`, `MySliverGap`.
  - Layout and responsive: `MyAdaptiveWidget`, `MyBreakpoint`,
    `MyBreakpointLayoutBuilder`, `MyBreakpointProvider`, `MyBreakpointType`,
    `MyPlatformInfoLayoutBuilder`, `MyPlatformSizeInfo`, `MyResponsive`,
    `MyResponsiveVisibility`, `MySplitView`.
  - Animations: `MyAnimatedBlur`, `MyAnimatedBounce`, `MyAnimatedChildBuilder`,
    `MyAnimatedChildValueBuilder`, `MyAnimatedFadeScale`, `MyAnimatedFadeSlide`,
    `MyAnimatedHover`, `MyAnimatedOnTap`, `MyAnimatedShake`, `MyAnimatedText`,
    `MyAnimatedTextKit`, `MyAnimatedTextReveal`, `MyAnimatedTypewriter`,
    `MyAnimatedValueBuilder`, `MyPageRouteAnimation`,
    `MyRepeatedAnimationBuilder`, `MyRippleWave`, `MyValueLerp`.
  - Builders: `MyAutoRefreshBuilder`, `MyBoolWidgetBuilder`,
    `MyBoxValueConstraints`, `MyDelayedBuilder`, `MyFocusableControlBuilder`,
    `MyFocusableControlState`, `MyFutureOrBuilder`, `MyHoverBuilder`,
    `MyKeepAliveWrapper`, `MyLifecycleEventHandler`, `MyLifecycleMixin`,
    `MyListenablesBuilder`, `MyScrollControllerBuilder`, `MyValueBuilder`,
    `MyValueBuilderCallback`, `MyValueLayoutBuilder`,
    `MyValueLayoutWidgetBuilder`.
  - Components: `MyActionSheetItem`, `MyAxisAlignment`,
    `MyAxisAlignmentDirectional`, `MyAxisAlignmentGeometry`,
    `MyAxisDirectional`, `MyAxisInsets`, `MyAxisInsetsDirectional`,
    `MyAxisInsetsGeometry`, `MyBaseUnit`, `MyBottomSheetDialog`,
    `MyBottomSheetRoute`, `MyCalendarValue`, `MyContentBuilder`, `MyCountry`,
    `MyCountryData`, `MyCurrencyInfo`, `MyCustomRectTween`, `MyDataHandler`,
    `MyDataHandlerConfig`, `MyDataHandlerList`, `MyDataState`,
    `MyDateTimeFieldPickerMode`, `MyDefaultRefreshIndicator`,
    `MyDismissKeyboard`, `MyDoublePressBackWidget`, `MyDragEnableConfig`,
    `MyDragWidgetBuilder`, `MyFocusWidgetBuilder`, `MyFutureVoidCallback`,
    `MyGradientBorder`, `MyGradientWidget`, `MyHeroDialogRoute`,
    `MyIconBuilder`, `MyItemDistanceCalculator`,
    `MyKeyboardDismissalNavigatorObserver`, `MyLimitTextScaleWidget`,
    `MyMouseAreaRegistry`, `MyMultiCalendarValue`, `MyMultiLinkedPickerModel`,
    `MyMultiPickerCallback`, `MyNoWaveBehavior`, `MyNumEditController`,
    `MyNumberTickerBuilder`, `MyOnCellTap`, `MyOnCheckBoxGroupChange`,
    `MyOnDateTimeSelect`, `MyOnDragStart`, `MyOnDragUpdate`,
    `MyOnDropIndexChange`, `MyOnGroupChange`, `MyOnRadioGroupChange`,
    `MyOnRowSelect`, `MyOnScroll`, `MyOnSelect`, `MyOnSliderThemeDataUpdate`,
    `MyOnSwitchChanged`, `MyOnTapMyDrawerItem`, `MyOverflowableStack`,
    `MyPlaceholderBuilder`, `MyPopupClick`, `MyProgressIndicator`,
    `MyRadioCorner`, `MyRadioCornerIcon`, `MyRefreshIndicatorBuilder`,
    `MyRefreshTriggerPhysics`, `MyRefreshTriggerStage`, `MyReorderableGridView`,
    `MyReorderableSliverGridView`, `MyRowCheckFunc`, `MyScrollSpeedController`,
    `MySelectableFunc`, `MySingleCalendarValue`, `MySliderMeasureData`,
    `MySlidingToastSetting`, `MySliverStickyHeader`,
    `MySliverStickyHeaderState`, `MySliverStickyHeaderWidgetBuilder`,
    `MyStickyHeaderController`, `MySwipeMotion`, `MyTextEditController`,
    `MyTimeRangeViewType`, `MyToastHandle`, `MyToastPosition`, `MyToastStyle`,
    `MyTriggerStage`, `MyTrimMode`, `MyValueTransformer`.
  - Extensions: `MyAppLifecycleStateExtension`, `MyAsyncSnapshotExtension`,
    `MyContextPlatformExtension`, `MyContextSizeExtension`,
    `MyContextStateExtension`, `MyDateRange`, `MyDateRangeConversions`,
    `MyDateRangeOperators`, `MyDateRangeValidators`,
    `MyDateTimeFlutterConversions`, `MyDateTimeWithinRange`,
    `MyFormKeyExtension`, `MyFunctionExtension`, `MyGapListExtension`,
    `MyGlobalKeyExtension`, `MyLongPressDownDetailsExtension`,
    `MyLongPressEndDetailsExtension`, `MyLongPressMoveUpdateDetailsExtension`,
    `MyLongPressStartDetailsExtension`,
    `MyParseTimeOfDay`, `MyProviderReadExtension`, `MyProviderWatchExtension`,
    `MyRTimeOfDay`, `MySliverGapListExtension`, `MyTapDownDetailsExtension`,
    `MyTapUpDetailsExtension`, `MyTextStyleExtension`, `MyTimeConversions`,
    `MyWidgetExtension`.
  - Utilities, input formatters and data types: `MyBottomSheetBuilder`,
    `MyClipboard`, `MyCommonUtils`, `MyContextCallback`,
    `MyContextValueChanged`, `MyFormatters`, `MyInputFormat`,
    `MyIpAddressInputFormatter`, `MyLowerCaseTextInputFormatter`,
    `MyNoLeadingSpaceFormatter`, `MyNoSpaceFormatter`,
    `MyRandomImageBackground`, `MyRandomImageColor`, `MyRandomImageFormat`,
    `MyRandomImageSet`, `MySystem`, `MyTimeRange`,
    `MyUpperCaseTextInputFormatter`, `MyVibration`.
- **`MySwiper` is first-party code.** The copied `flutter_swiper` folder is
  gone and its second, unprefixed API is renamed or removed:

  | common_tools / before | nexa_ui |
  | --- | --- |
  | `SwiperLayout.DEFAULT` / `STACK` / `TINDER` / `CUSTOM` | `MySwiperLayout.defaultLayout` / `stack` / `tinder` / `custom` |
  | `PageIndicatorLayout.NONE` / `SLIDE` / `WARM` / `COLOR` / `SCALE` / `DROP` | `MyPageIndicatorLayout.none` / `slide` / `worm` / `color` / `scale` / `drop` |
  | `SwiperPlugin`, `SwiperPluginConfig` | `MySwiperPlugin`, `MySwiperPluginConfig` |
  | `SwiperCustomPagination`, `SwiperPaginationBuilder` | `MySwiperCustomPagination`, `MySwiperPaginationBuilder` |
  | `SwiperDataBuilder<T>` | `MySwiperDataBuilder<T>` |
  | `SwiperOnTap` | `ValueChanged<int>` |
  | `CustomLayoutOption`, `MySwiper(customLayoutOption:)` | `MySwiperCustomLayout`, `MySwiper(customLayout:)` (use the `add*` methods; `builders` is private) |
  | `PageTransformer`, `TransformInfo` | `MyPageTransformerBase`, `MyPageTransformInfo` |
  | `SwiperPagination`, `SwiperPagination.dots` / `.fraction` | `MySwiperPagination`, `MySwiperPagination.dots` / `.fraction` (the fraction is now a pill) |
  | `DotSwiperPaginationBuilder`, `FractionPaginationBuilder` | `MySwiperDotsPagination`, `MyFractionPagination` |
  | `RectSwiperPaginationBuilder` / `SwiperPagination.rect` | `MySwiperDotsPagination(roundedRectangleWidth:)` or `MySwiperCustomPagination` |
  | `ScaleAndFadeTransformer` | `MyPageTransformer(scale:, fade:)` |
  | `IndexController` | `MySwiperController` |

  `PageIndicator`, the `TransformBuilder` family, the `k*` constants and the
  unused parallax helpers are no longer exported. `MySwiperController` keeps
  `next`, `previous`, `move`, `startAutoplay` and `stopAutoplay`; its event
  constants and `event` / `index` / `animation` / `config` / `pos` /
  `complete()` are gone, and `autoplay` is read-only.
  `MySwiperControl.buildButton` is private. `MySwiper.list` is generic:
  `MySwiper.list<T>(list: ..., builder: (context, item, index) => ...)`.
- **`nexa_ui` names sides by reading direction, not by left and right.**
  Widgets now mirror in right-to-left locales, so APIs that named a
  physical side use `start` / `end` (geometry) or `leading` / `trailing`
  (content slots), as Flutter does. Parameters typed `Alignment`,
  `EdgeInsets` or `BorderRadius` now take `AlignmentGeometry`,
  `EdgeInsetsGeometry` or `BorderRadiusGeometry`, so both the physical and
  the `...Directional` values work.

  | common_tools / before | nexa_ui |
  | --- | --- |
  | `widget.padding(left:, right:)` | `widget.padding(start:, end:)` |
  | `MyBorder(left:, right:)`, `toBorder()` | `MyBorder(start:, end:)`, `toBorder(textDirection:)` |
  | `MyAnchor` / `MyGlobalAnchor` defaults `topLeft` / `bottomLeft` | `AlignmentDirectional.topStart` / `bottomStart` |
  | `MyButtonIconPosition.left` / `.right` | `.start` / `.end` |
  | `MyContentDirection.left` / `.right`, `checkBoxLeftSpace` | `.start` / `.end`, `checkBoxStartSpace` |
  | `MyCell(leftIcon:, leftIconWidget:, rightIcon:, rightIconWidget:)`, `MyCellStyle.leftIconColor` / `rightIconColor` | `leadingIcon`, `leadingIconWidget`, `trailingIcon`, `trailingIconWidget`, `leadingIconColor` / `trailingIconColor` |
  | `MySlider` / `MyRangeSlider(leftLabel:, rightLabel:)` | `leadingLabel:`, `trailingLabel:` |
  | `MyMultiPicker` / `MyMultiLinkedPicker` / `MyPicker.show*(leftText:, rightText:, leftPadding:, rightPadding:)` | `leadingText:`, `trailingText:`, `startPadding:`, `endPadding:` |
  | `MyAlertDialog`, `MyImageDialog`, `MyInputDialog`, `MyDialogShrinkButtons`, `MyDialogExpandedButtons` `leftBtn` / `rightBtn` / `leftBtnAction` / `rightBtnAction` | `leadingBtn` / `trailingBtn` / `leadingBtnAction` / `trailingBtnAction` |
  | `MyDialogAnimation.slideLeftRight` / `slideRightLeft` | `.slideStartEnd` / `.slideEndStart` |
  | `MyDraggableDialog(dialogLeft:)` | `dialogStart:` |
  | `MyPopupBottomConfirmPanel(leftText:, leftTextColor:, leftTextFontSize:, leftClick:, right...)` | `leadingText:`, `leadingTextColor:`, `leadingTextFontSize:`, `leadingClick:`, `trailing...` |
  | `MyPopupBottomDisplayPanel(titleLeft:)` | `titleAtStart:` |
  | `MySlideFrom.left` / `.right`, `MySlidePopupRoute.modalLeft` | `.start` / `.end`, `modalStart` |
  | `MyDrawerPlacement.left` / `.right` | `.start` / `.end` |
  | `MyActionSheetAlign.left` / `.right` | `.start` / `.end` |
  | `MySwipeCell(left:, right:)` | `start:`, `end:` |
  | `MySwipeDirection.right` / `.left` (the right / left pane) | `.endToStart` / `.startToEnd` (the swipe that opens it, as in `DismissDirection`) |
  | `MyToastPosition.left` / `.right` | `.start` / `.end` |
  | `MyNoticeBar(left:, right:)`, `MyNoticeBarStyle.leftIconColor` / `rightIconColor` | `leading:`, `trailing:`, `leadingIconColor` / `trailingIconColor` |
  | `MyTableColumnFixed.left` / `.right`, `MyTableColumnAlign.left` / `.right` | `.start` / `.end` |
  | `MyPagination` icons (`IconData`, LTR chevrons by default) | `IconData?`; null picks chevrons by direction |
  | `MyBadgeWrapper(left:, right:)`, `MyBadgeConfig.right` | `start:`, `end:`, `MyBadgeConfig.end` |
  | `MyBannerPosition.topLeft` / `.topRight` | `.topStart` / `.topEnd` |
  | `MyThumbnailAlignment.left` / `.right` | `.start` / `.end` |
  | `MyTextAlignment.left` / `.right` (divider) | `.start` / `.end` |
  | `MyProgressLabelPosition.left` / `.right` | `.start` / `.end` |
  | `MySkeletonDirection.ltr` / `.rtl` | `.startToEnd` / `.endToStart` |
  | `MyChatBubbleCorner.topLeft` ... and `MyChatBubbleCornerDirectional` | `MyChatBubbleCorner.topStart` / `topEnd` / `bottomStart` / `bottomEnd` (the physical enum is private) |
  | `MyMarqueeWidget.textDirection`, `MyDropCapText.textDirection` (default `ltr`) | `TextDirection?`, default is the ambient direction |

- **`nexa_ui` `BuildContext` size members are renamed.** `context.size`
  never reached the extension (Flutter's own `BuildContext.size`, the size of
  the render box, always wins), and the short names clashed with other
  packages:

  | common_tools | nexa_ui |
  |---|---|
  | `context.size` (screen size) | `context.screenSize` |
  | `context.width` / `context.height` | `context.screenWidth` / `context.screenHeight` |
  | `context.padding` | `context.safePadding` |
  | `context.value(compact: ...)` | `context.responsiveValue(compact: ...)` |
  | `context.callback(compact: ...)` | `context.responsiveCallback(compact: ...)` |

  A `context.size` that meant the render box size keeps working; it was
  Flutter's getter all along.
- **`MyProvider` lookups are `context.readMy<T>()` and
  `context.watchMy<T>()`** (were `read` / `watch`, which clashed with
  `package:provider`). `maybeRead` and `maybeWatch` are unchanged.
- **The alignment widgets are removed.** Use `Align` with an
  `AlignmentDirectional`:

  | common_tools | nexa_ui |
  |---|---|
  | `TopLeft(child: c)` | `Align(alignment: AlignmentDirectional.topStart, child: c)` |
  | `TopCenter`, `TopRight` | `AlignmentDirectional.topCenter`, `.topEnd` |
  | `CenterLeft`, `CenterRight` | `AlignmentDirectional.centerStart`, `.centerEnd` |
  | `BottomLeft`, `BottomCenter`, `BottomRight` | `AlignmentDirectional.bottomStart`, `.bottomCenter`, `.bottomEnd` |

  The directional values mirror in right-to-left locales; use `Alignment.topLeft`
  and so on to keep the old fixed placement.
- **Three widget-extension getters are removed.** Write the widget out:

  | common_tools | nexa_ui |
  |---|---|
  | `child.repaintBoundary` | `RepaintBoundary(child: child)` |
  | `child.mouseRegion` | `MouseRegion(cursor: SystemMouseCursors.click, child: child)` |
  | `child.preferredSize` | `PreferredSize(preferredSize: const Size.fromHeight(kToolbarHeight), child: child)` |
- **`IconData.edit()` is removed.** Write `Icon(Icons.add, size: 12)` instead
  of `Icons.add.edit(size: 12)`.
- **App-wide component defaults are scoped instead of global.** The static
  setters of `DataHandlerConfig` and `DelayedBuilder.defaultDelay`,
  `defaultDuration` and `defaultPlaceholder` are removed. Pass a
  `MyUIDefaults` to `MyUILayer` (or wrap a subtree in `MyUIDefaultsScope`);
  arguments passed to a widget still take precedence:

  ```dart
  // Before
  DataHandlerConfig.setGlobalWidgets(loadingWidget: () => const MyLoading());
  DelayedBuilder.defaultDelay = const Duration(milliseconds: 100);

  // After
  MyUILayer(
    theme: theme,
    defaults: MyUIDefaults(
      dataHandler: MyDataHandlerConfig(loadingWidget: () => const MyLoading()),
      delayedBuilderDelay: const Duration(milliseconds: 100),
    ),
    child: child,
  )
  ```

  `MyDataHandlerConfig` is now an immutable value (`loadingWidget`,
  `errorWidget`, `emptyWidget`), and the `useGlobalWidgets:` argument of
  `MyDataHandler.when`, `whenSliverList` and `whenList` is
  `useDefaultWidgets:`. `MyDataHandler.whenList` without `onEmptyList` now
  falls back to the scoped empty widget too. `MyPageRoute.kDefaultTransitionDuration`
  stays a static: `MyPageRoute.build` has no `BuildContext` to read a scope
  from.
- **More `nexa_ui` removals and renames:**
  - No longer exported (internal): `CrossFadedTransition`,
    `DefaultStickyHeaderController`, `GalleryImageViewWrapper`,
    `LerpedAnimatable`, `ModalDrawerHandle` and `MouseAreaSurfaceRenderBox`.
  - `MyInputFormat`, `MyCommonUtils`, `MyPlatform`, `MySystem`,
    `MyVibration`, `MyClipboard`, `MyRandomImage`, `MyBottomSheet` and
    `MyPageRoute` are `abstract final` classes of static members; they can't
    be implemented or extended. `CommonUtils.timer`, an instance method of a
    class that couldn't be instantiated, is removed; use `Timer.periodic`.
  - `MyAnchorAuto.followTargetOnResize` is removed; popups always follow
    their target. Delete the argument.
  - `MyGestureDetector.correctGlobalPosition` is renamed
    `overlayLocalPosition`. Its behaviour is unchanged: the `globalPosition`
    passed to the detector's callbacks is local to the nearest navigator's
    overlay when that navigator is nested, and the screen position otherwise.
  - `MyDataHandler`, `MyDataHandlerConfig`, `MyDataHandlerList` and
    `MyDataState` are exported from `package:nexa_ui/components/data_display.dart`;
    `MyFormKeyExtension`, `MyGlobalKeyExtension`, `MyFunctionExtension` and `MyAsyncSnapshotExtension` from
    `package:nexa_ui/extensions/widget.dart`. Both are also in
    `package:nexa_ui/nexa_ui.dart`.

- **Internals are no longer exported:** `TDPopupBasePanel`, the slider's
  `TDCapsule*` track shapes, `TDLoadingPainter` (unused, removed), the page
  indicator painters, `DelayTween` (unused, removed), the reorderable grid's
  internals (`ReorderableWrapperWidget`, `ReorderableItemView`, `DragInfo`,
  the grid mixins and position delegates), `RenderSliverStickyHeader`,
  `InfiniteProgressMixin`, `ChevronPainter`, and the `State` classes of
  `AnimatedHover`, `AnimatedValueBuilder`, `RippleWave` and
  `KeepAliveWrapper`. Use `ReorderableGridView` / `ReorderableSliverGridView`
  and the public widgets instead. `MyOtpState.listenable` (never assigned, so
  reading it always threw) is removed.
- **`MyMultiTapDetector.tapCount`** defaults to 2 (the old default of 1 failed
  its own assert).
- **`MyGuid.uuid()`** returns a real RFC 4122 version 4 UUID
  (`f47ac10b-58cc-4372-a567-0e02b2c3d479`) and no longer takes a length. For
  the old random letters-and-digits string use `MyGuid.randomId([length])`. All
  IDs now come from `Random.secure()`.
- **`logger`** no longer uses `package:logger` (it imported `dart:io`,
  which made every nexa package incompatible with Wasm). It has the same
  methods and still prints in debug builds only, but as one plain line
  (`[nexa] INFO message`) instead of a boxed `PrettyPrinter` block; the
  stack is printed only for `showDetails: true` or a given `stackTrace`. Apps
  that relied on nexa for `package:logger` must depend on it themselves.
- **Renamed and retyped before 0.1.0:**
  - `DateTime.timeStamp` is now `DateTime.timestamp` (still Unix seconds).
  - The `DynamicJson` typedef is now `DynamicMap` (still
    `Map<dynamic, dynamic>`; JSON object keys are always strings, so it
    was never JSON-shaped).
  - `FuturePredicate<T>` takes a `T`, like `Predicate<T>`, instead of a
    `T?`. Use `FuturePredicate<String?>` if the predicate must accept null.
  - `Either`: `left` / `right` on the wrong side throw a `StateError` (was a
    plain `Exception`), so `on Exception` no longer catches them. `Left` and
    `Right` are `final` classes, print as `Left(x)` / `Right(x)`, and
    `Left(x)` and `Right(x)` no longer share a `hashCode`. `mapAsync`,
    `thenAsync`, `mapLeftAsync` and `thenLeftAsync` report a throwing
    callback through the returned `Future` instead of throwing at the call.
  - `Either` has one name per operation. Removed or renamed:

    | common_tools | nexa_core |
    |---|---|
    | `either(fnL, fnR)` (also on `Future<Either>`) | `bimap(fnL, fnR)` |
    | `orElse(f)`, `handleErrorWith(f)` | `thenLeft(f)` |
    | `redeemWith(leftOperation:, rightOperation:)` | `fold(fnL, fnR)` |
    | `redeem(leftOperation:, rightOperation:)` | `Right(fold(fnL, fnR))` |
    | `alt(() => other)` | `thenLeft((_) => other)` |
    | `extend(f)` | `map((_) => f(either))` |
    | top-level `left<L, R>(l)` / `right<L, R>(r)` | `Left<L, R>(l)` / `Right<L, R>(r)` |
    | `value.left<R>()` / `value.right<L>()` (on any object) | `Left<T, R>(value)` / `Right<L, T>(value)` |
    | `Either.of(r)` | `Right(r)` / `Either.right(r)` |
    | `Either.condition(test, l, r)` / `conditionLazy(...)` | `test ? Right(r) : Left(l)` |
    | `Either.tryExcept<Err, R>(fn)` | `Either.tryCatch<Err, R, Err>((e) => e, fn)` |
    | `when(ifLeft, ifRight)` | `switch (e) { Left(:final value) => …, Right(:final value) => … }` |
    | `getOrHandle(f)` | `getOrElse(f)` |
    | `getOrElse(() => x)` | `getOrElse((_) => x)` (it now receives the left value) |
    | `handleError(f)` | `Right(getOrElse(f))` |
    | `all(p)` | `isLeft \|\| p(right)` |
    | `typedef Lazy<T>` | `T Function()` |

    The top-level functions clashed with dartz / fpdart, and the extension
    added `left()` / `right()` to every object.
  - Stacks: `UnboundedStack.iterate` / `BoundedStack.iterate` are now
    `values`, and both stacks extend the new sealed `LifoStack`.
    **`pop()` and `peek` now throw a `StateError` on an empty stack** (they
    returned `null`), like `List.removeLast` / `List.last`. Code such as
    `stack.pop() ?? fallback` still compiles but throws when empty; use the
    new `popOrNull()` / `peekOrNull` for the old behaviour.
    `BoundedStack(maxSize: 1)` is allowed (the minimum was 2), `pushAll`
    accepts a view of the same stack, and `StackOperationException` has a
    `const` constructor.
  - `DateTime.timeAgo` is now a method, `timeAgo({locale, clock})`, and is a
    shorthand for `MyTimeAgo.format`. Its English wording follows
    `MyTimeAgo` ("a moment ago" instead of "45 seconds ago", and weeks for
    7 to 29 days, such as "2 weeks ago"), and future dates read "3 hours
    from now" instead of a formatted date.
  - `MyTimeAgo.format` always uses the "from now" wording for future dates
    (they used to read "a moment ago"), and its `allowFromNow` parameter is
    removed.
  - `MyTimeAgo.format` no longer rounds past a unit: 23 h 40 min is "a day
    ago" (was "24 hours ago"), 364 days "a year ago" (was "12 months ago").
  - `MyTimeAgo` locale codes match loosely: `de_DE`, `de-DE` and `DE` use
    German instead of falling back to English. Greek is `el`. New
    `MyTimeAgo.setLocaleMessages` and
    `MyTimeAgo.setDefaultLocale` add a language or change the default.
  - `MyTimeAgo` texts are corrected in several languages, so their output
    changes: singular forms for one unit (fr, it, nl, sv, ro, pl, el, he, ta,
    hi), Hebrew dual forms, Romanian "de" from 20, Polish future ("za 2
    godziny"), Czech future ("za 2 hodiny", was "2 hodinami od teď"; new
    `MyTimeAgoFutureMessages` lets a language give future-only forms) and
    years from 5 ("před 7 lety", "7 let"), no
    doubled "ago" (hi, pl, th, ku), Vietnamese "less than a
    minute" (said "a month"), Chinese months (個月) and spacing, and the
    `pl_short`, `fa_short` and `id_short` units (were English). Also:
    Arabic past dates say "منذ" (they had no "ago"), Hungarian future ("2
    óra múlva", was "2 órával mostantól"), Korean "잠시 후" and Russian
    "через мгновение" / "меньше минуты назад" for less than a minute,
    Turkish "2 saat sonra" (was "kaldı"), Danish "om 2 timer" (was "fra
    nu"), `en_short` / `es_short` months ("1 mo", "1 mes", were "1 m" like
    minutes), `es_short` years ("a", was "y"), `hu_short` months and years
    (were Arabic), the space in `zh_short` ("1 小时"), and `fr_short`
    "1 heure" / "1 an" (were "une heure" / "un an").
  - Date extensions are renamed with the `My` prefix. This only matters
    where an extension is named explicitly, such as
    `MyDateValidators(a).isAfter(b)` or in `show` / `hide`:

    | common_tools | nexa_core |
    |---|---|
    | `DateConversions` | `MyDateConverters` |
    | `ParseDateTime` | `MyDateParsing` |
    | `DateValidators` | `MyDateValidators` |
    | `DateTimeOperators` | `MyDateOperators` |
    | `DateTimeOperations` | `MyDateArithmetic` |
    | `DateTimeGetters` | `MyDatePeriods` |
    | `DateTimeSetters` | `MyDateAdjusters` |
    | `DateTimeIterables` | `MyDateRanges` |
    | `IterableDateTimeHelper` | `MyDateIterable` |

  - `DateTime` extensions: removed duplicates, use the replacements:

    | common_tools | nexa_core |
    |---|---|
    | `copyWith(...)` (nexa's own) | `copyWith(...)` from `dart:core` (same fields, plus `isUtc`) |
    | `setYear(y, ...)` … `setMicrosecond(us)` | `copyWith(year: y, ...)` |
    | `only(...)` | `DateTime(...)` / `DateTime.utc(...)` |
    | `clone` | the value itself (`DateTime` is immutable) |
    | `utc` / `local` | `toUtc()` / `toLocal()` |
    | `truncateTime()` / `truncateMinutes()` | `startOfDay` / `startOfHour` |
    | `MyDate.nowWithTimezone(isUtc)` | `isUtc ? DateTime.now().toUtc() : DateTime.now()` |
    | `MyDate.withTimezone(isUtc, ...)` / `dateWithTimezone(...)` | `DateTime.utc(...)` or `DateTime(...)` |
    | `MyDate.compareAsc` / `compareDesc` | `a.compareTo(b)` / `b.compareTo(a)` |
    | `dates.closestTo(target)` (on `Iterable<DateTime>`) | `target.closestTo(dates)` (returns `null` when empty) |
    | `date.closestIndexTo(dates)` | `dates.indexOf(date.closestTo(dates)!)` on a `List` |
    | `IsTimeZero` | `isTimeZero` |
    | `dates.spanInDays` | `dates.span.inDays` |
    | `dates.weekdaysOnly` / `weekendsOnly` | `dates.where((d) => d.isWorkday)` / `.where((d) => d.isWeekend)` |
    | `dates.sortAscending()` / `sortDescending()` | `[...dates]..sort()` / `[...dates]..sort((a, b) => b.compareTo(a))` |
    | `dates.median()` / `dates.mode()` | removed, no replacement |
    | `truncateMicros()` / `truncateMillis()` | `copyWith(microsecond: 0)` / `copyWith(millisecond: 0, microsecond: 0)` |
    | `isMonday` … `isSunday` | `weekday == DateTime.monday` … `DateTime.sunday` |
    | `isInJanuary` … `isInDecember` | `month == DateTime.january` … `DateTime.december` |
    | `isNull` / `isNotNull` on `DateTime?` | `date == null` / `date != null` |
    | `isUTC` | `isUtc` (from `dart:core`; on a nullable value, `date?.isUtc ?? false`) |
    | `startOfLastWeek` / `endOfNextWeek` | `previousWeek.startOfWeek` / `nextWeek.endOfWeek` |
    | `nearestQuarter()` / `nearestHalfHour()` | `roundToMinutes(15)` / `roundToMinutes(30)` |
    | `date.toUtcString()` / `toUtcString(utc: true)` | `date.format(pattern: MyDateFormats.defaultDateTime)` / `date.toUtc().format(...)` |
    | `text.toUtcString(...)` (on `String`) | `text.toDateTime(...)?.format(pattern: MyDateFormats.defaultDateTime)` |
    | `ParseDateTime.parse(value, ...)` | `value.toDateTime(...)` (strings only; non-string objects are no longer accepted) |
    | `date.toHuman` (getter) | `date.toHuman()`, which also takes `locale` and `clock` |
    | `n.toDay(...)` (weekday number to name, on `num`) | `n.toWeekday(...)`, matching `DateTime.toWeekday` |
    | `Abbreviation.none` / `.semi` / `.full` | `MyDateNameStyle.full` / `.short` / `.narrow` (for months, the old `.full` gave `Jan`: use `.short`) |
    | `MyDateFormats.months` / `shortMonths` | `m.toMonth()` / `m.toMonth(style: MyDateNameStyle.short)` |
    | `MyDateFormats.days` / `shortDays` / `veryShortDays` | `d.toWeekday()` / `.short` / `.narrow` (Monday = 1) |

  - `DateTime` calendar fixes that change results:
    - Month and year steps clamp to the end of the month instead of
      overflowing: `addMonths`, `subtractMonths`, `addQuarters`, `addYears`,
      `subtractYears`, `nextMonth`, `previousMonth`, `nextYear`,
      `previousYear`. Jan 31 + 1 month is Feb 29 (was Mar 2), Feb 29 + 1
      year is Feb 28 (was Mar 1).
    - Day steps use calendar days, so they keep the day and time of day
      across daylight saving changes: `subtractDays`, `previousWeek`,
      `startOfWeek`, `endOfWeek`, `nextWeekday`, `lastWeekday`,
      `addWorkingDays`, `subtractWorkingDays`, `roundToMinutes`,
      `isYesterday`, `isTomorrow` and `to()` with whole-day steps.
    - `addWorkingDays` with a negative count moves backwards (it returned
      the date unchanged).
    - `toAge` counts whole years by calendar (it was `inDays ~/ 365`, a year
      too high just before a birthday).
    - `format()` without `locale` uses `Intl.defaultLocale` (it always used
      `en_US`), and so does the weekday in `toHuman`.
    - `toHuman()` names the weekday for anything 2 to 6 days ahead
      (`Thursday at …`) and back (`Last Thursday at …`); dates later this
      week used to show the full date. Dates a week or more away leave out
      the year when it is the current year (`Mon, Mar 18 4:30 PM`).
    - Month and weekday names come from intl and follow the locale:
      `toMonth`, `toWeekday` (on `DateTime`) and `toMonth`, `toWeekday` (on
      `num`) take an optional `locale` and otherwise use
      `Intl.defaultLocale`; they were always English. English output is
      unchanged. Other locales need their date data loaded
      (`initializeDateFormatting`, or Flutter's `flutter_localizations`).
    - `asUtc` is non-nullable and keeps milliseconds and microseconds.
    - `null.isWorkday` is `false` (was `true`).
    - `isSameMonth` compares year and month fields, so a UTC and a local
      value in the same month match.
    - Checks against the current date convert the value to local time
      first: `isToday`, `isYesterday`, `isTomorrow`, `isInPreviousMonth`,
      `isInNextMonth`, `isInPreviousYear` and `isInNextYear`. A UTC server
      timestamp now counts for the local day it falls on (23:30 in New York
      is today, not tomorrow). `toHuman()` also shows UTC values in local
      time. A date-only value stored as UTC midnight can land on the day
      before outside UTC, so create those in local time.
    - String parsing: `toDateTime` reads day-first
      dates such as `31/12/2024` (everything `isDate` accepts), and fall
      back to ISO 8601 when an explicit `format` does not match, so
      `'2024-01-01T10:00:00Z'.toUtcString()` works.
  - `num.timeAgo()` (seconds to "1 minute ago") is removed. Use
    `DateTime.timeAgo()` or `MyTimeAgo.format` for a moment in the past.
  - Generic helpers (scope functions, predicates, `runCaching`):

    | common_tools | nexa_core |
    |---|---|
    | `ScopeFunction` on `T?` | `MyScopeFunctions` on non-null `T`: results keep their type (`5.let(...)` is no longer nullable); on a nullable value use `x?.let(...)` |
    | `x.run(f)` | `x.let(f)` |
    | `x.apply(f)` | `x.also(f)` |
    | `x.orDefault(y)` | `x ?? y` |
    | `x.isTruthy` / `isFalsy` | an explicit check, such as `x != null && x.isNotEmpty` |
    | `x.cast<R>()` | `x is R ? x : null` |
    | `throwIf(c, () => e)` / `throwIfNot(c, () => e)` | `if (c) throw e;` / `if (!c) throw e;` |
    | `runCaching(f)` (sync) | `runCatching(f)`, which returns `T?` |
    | `runCaching(f)` (async) | `runCatchingAsync(f)`, which returns `Future<T?>` |
    | `BooleanPredicateExtensions` / `UnaryBooleanPredicateExtensions` | `MyPredicate` / `MyUnaryPredicate` |

    `runCatching` and `runCatchingAsync` catch only `Exception`s: an `Error`
    such as a `StateError`, or anything `onError` throws, reaches the caller
    (`runCaching` returned `null` for both). `onError` receives an
    `Exception`. `tryJsonDecode` now catches only `FormatException`, so an
    error from `reviver` is no longer turned into `null`.

    Both log the exceptions they catch through `logs` at warn level (debug
    builds only by default); pass `label:` to name the call, or
    `log: false` for expected failures. In debug builds, `runCatching`
    fails an assertion when its action returns a `Future`, whose errors it
    could never catch: use `runCatchingAsync`, or the new
    `future.orNull()`.
  - Iterable and list helpers. The extensions are renamed, which matters only
    where code names one explicitly or in `show` / `hide`:

    | common_tools | nexa_core |
    |---|---|
    | `IterableValidators` / `SetBasics` / `IterableJoinToString` | `MyIterableValidators` / `MySetHelpers` / `MyIterableJoin` |
    | `NumListConverter` / `EnumConverter` | `MyNumIterable` / `MyEnumIterable` |
    | `IterableScrewDriver` / `IterableGetters` / `IterableExtensions` | `MyIterableAggregates` / `MyIterableGetters` / `MyIterableRandom` |
    | `IterableSanitizers2` / `CollectionsExtensions` / `IterableWhereIndexed` | `MyIterableSorting` / `MyIterableSlices` / `MyIterableWhere` |
    | `IterableMapNotNull` / `ListExtension2` / `IterableSanitizers` | `MyIterableMapping` / `MyListHelpers` / `MyIterableSanitizers` |
    | `GenericListExtensions` / `ListExt` / `IterableSC` | `MyIterableOperators` / `MyNullableListHelpers` / `MyIterableReplace` |
    | `ListUtils` / `ListExtensions1` / `FicIterableExtension` / `IterableMinus` | `MyListUtils` / `MyListMutations` / `MyIterableExtras` / `MyIterableConcat` |

    Removed members and their replacements:

    | common_tools | nexa_core |
    |---|---|
    | `x.firstOrNull` / `lastOrNull` on a nullable iterable | `x?.firstOrNull` / `x?.lastOrNull` (Dart SDK) |
    | `x.getOrNull(i)` | `x.elementAtOrNull(i)` (Dart SDK) |
    | `x.records` | `x.indexed` (Dart SDK) |
    | `x.whereNotNull()` / `filterNotNull()` | `x.nonNulls` (Dart SDK) |
    | `x.withoutFirst()` / `drop(n)` | `x.skip(1)` / `x.skip(n).toList()` |
    | `x.takeFirst(n)` / `takeOnly(n)` | `x.take(n).toList()` |
    | `x.firstWhile(f)` | `x.takeWhile(f)` |
    | `x.toIterable()` / `toMutableSet()` / `toHashSet()` / `toSet()` on a nullable iterable | `x` / `x.toSet()` / `HashSet.of(x)` / `{...?x}` |
    | `x.intersectSet(o)` | `x.intersect(o)` |
    | `x.mapWithIndex(f)` | `x.mapIndexed(f)` |
    | `x.onEachIndexed(f)` | `x.indexed.map(...)` or `forEachIndexed` |
    | `x.countWhere(f)` | `x.count(f)` |
    | `x.distinctByTo(list, f)` | `list.addAll(x.distinctBy(f))` |
    | `x.whereNoDuplicates()` / `(by: f)` / `(removeNulls: true)` | `x.distinct()` / `x.distinctBy(f)` / `x.nonNulls.distinct()` |
    | `x.chunksOrFill(n, fill: f)` / `list.divideListByRange(n)` | `x.chunks(n, fill: f)` / `list.chunks(n).toList()` |
    | `list.sortByAscending(f)` / `sortByDescending(f)` | `list.sortByAsc(f)` / `sortByDesc(f)` (keys must be `Comparable`; `bool` keys are no longer supported) |
    | `list.joinBy(sep, prefix:, suffix:, transform:)` | `list.joinToString(separator: sep, prefix:, postfix:, transform:)` |
    | `list.separatorEvery(s, start:, end:)` / `x.separateBy(s, wrap: true)` | `x.separateBy(s, start:, end:)` / `x.separateBy(s, start: true, end: true)` |
    | `x.duplicate(n)` | `x * n` |
    | `x.exceptElement(e)` / `prependElement(e)` / `appendElement(e)` | `x.except([e])` / `x.prepend([e])` / `x.append([e])` |
    | `list.takeIf(f)` | `list.where(f).toList()` |
    | `list.copyWith(e)` / `copyWithAll(l)` | `[...list, e]` / `[...list, ...l]` |
    | `list.copyWithReplace(a, b)` / `copyWithReplaceWhere(f, b)` | `list.replaceWhere((e) => e == a, b).toList()` / `list.replaceWhere(f, b).toList()` |
    | `list.copyWithInsertAll(i, l)` | `[...list.take(i), ...l, ...list.skip(i)]` |
    | `list.replaceWhere(f, v)` (in place, returned `bool`) | `list.updateWhere(f, (_) => v)`; `replaceWhere` is now always lazy |
    | `list.updateFirstWhere(f, newElement: v)` / `(replaceWith: g)` | `list.updateFirstWhere(f, (_) => v)` / `(f, g)`, which returns whether it replaced |
    | `list.swap(i, j)` on a non-list iterable (returned a copy) | `x.toList()..swap(i, j)` |
    | `x.lastIndex` on a nullable iterable / `list.firstIndex` | `list.lastIndex` (`-1` when empty) / `list.isEmpty ? -1 : 0` |
    | `x.sumOrNull()` / `sumOr(v)` / `sumOrZero()` | `x.sum()` (`0` when empty; `x.isEmpty ? v : x.sum()` for another default) |
    | `x.prodOrNull()` / `prodOr(v)` / `prodOrZero()` | `x.prod()` (`1` when empty) |
    | `x.averageOr(v)` / `averageOrZero()` | `x.averageOrNull() ?? v` / `?? 0` |
    | `x.maxOr(v)` / `maxOrZero()` / `minOr(v)` / `minOrZero()` | `x.maxOrNull() ?? v` / `x.minOrNull() ?? v` |
    | `x.sumOfSquares()` | `x.map((e) => e * e).sum()` |
    | `x.random(r, seed)`, `randomOrNull(r, seed)`, `randomOr(e, r, seed)`, `set.takeRandom(seed: s)`, `MyColors.random(r, seed)` | pass `Random(seed)` as the only argument |
    | `x.union(o)` / `x.intersect(o)` on a non-null iterable (lazy) | now return a `Set` on every receiver |
    | `x.getOr(i, v)` / `firstOr(v)` / `lastOr(v)` | `x.elementAtOrNull(i) ?? v` / `x.firstOrNull ?? v` / `x.lastOrNull ?? v` |
    | `x.flatMap(f)` / `x.mapList(f)` / `x.whereNot(f)` | `x.expand(f)` / `x.map(f).toList()` / `x.where((e) => !f(e))` |
    | `list.dropWhile(f)` / `list.indices` | `list.skipWhile(f).toList()` / `List.generate(list.length, (i) => i)` |
    | `values.byValueOrNull(f)` / `byValueOr(f, v)` | `values.firstWhereOrNull(f)` / `?? v` |
    | `list.toMap(k, v)` | `{for (final e in list) k(e): v(e)}` |
    | `x.reverseIf(b)` | `b ? x.reversed : x` |
    | `x.putIfAbsent(v)` / `x.toggle(v)` | `x.withIfAbsent(v)` / `x.withToggled(v)`, which always return a new `List` |
    | `list.divideListByFunction(f)` | `x.splitWhere(f)`, on any iterable |
    | `list.removeAll(item)` | `list.removeEvery(item)` |
    | `x.maxBy((a, b) => a.age.compareTo(b.age))` / `minBy(...)` | `x.maxBy((e) => e.age)` / `x.minBy((e) => e.age)`: they take a key, and the first element wins a tie |

    Behaviour changes:
    - `chunks`, `chunkWhile` and `windowed` give no lists for an empty
      iterable (they gave `[[]]`); `chunks(0)` throws an `ArgumentError`.
    - `slice(start, [end])` has an exclusive `end`, like JavaScript's
      `slice` and `sublist`: `slice(1, 3)` is now two elements.
    - `find(test, start:, end:)` has an exclusive `end` and returns `null`
      when `start` is past the end.
    - `after(value)` returns `null` when `value` is missing (it returned the
      first element).
    - `maxIndex` / `minIndex` are `-1` when empty (were `0`), and
      `prodBy` is `1` when empty (was `0`).
    - The number helpers keep the element type: on a `List<int>`, `sum()`,
      `prod()`, `maxOrNull()` and `minOrNull()` give `int`, and `sumBy` /
      `prodBy` give `R`. `averageOrNull`, `averageBy`, `variance` and
      `standardDeviation` give `double`.
    - `sumBy` returns `R` instead of `R?`. `partition` returns a record
      `(matching, rest)`. `whereIndexed` / `whereNotIndexed` pass
      `(index, element)` like `mapIndexed`.
    - `getOrElse` keeps a `null` element instead of using the
      fallback. `percentile` checks its range even when empty.
    - `clearAndAddAll(sameList)` keeps the contents (it emptied the list).
    - `random()` on an empty iterable throws a `StateError`.
    - `MySetHelpers` treats a `null` set as empty on either side, so
      `null.isEqualTo({})` is now `true`, and every comparison accepts a
      `Set<Object?>?`.
  - Utilities.

    | common_tools | nexa_core |
    |---|---|
    | `logger.info(...)` (and the other levels) | `logs.info(...)`; `MyLogger.minLevel` sets the least severe level printed |
    | `logger.error(msg, showDetails: true)` | `logs.error(msg, withStack: true)` |
    | `logger.error('$e', stackTrace: s)` | `logs.error('Failed', error: e, stackTrace: s)` |
    | `MyLogger.detailFrames` | `MyLogger.stackFrames` |
    | `cache.fetch(callback)` without a key | `cache.fetch(callback, key: 'some-key')`; `key` is required |
    | `class _ extends MyCache` / `implements MyCache` | not possible: `MyCache` is `final`; wrap it instead |
    | `MyThrottler(duration, true)` | `MyThrottler.immediate(duration)` |
    | `MyGuid.randomId(n)` | `MyGuid.randomId(length: n)` |
    | `MyGuid.randomId()` (36 characters) | `MyGuid.randomId(length: 36)`; the default is now 21, about as strong as a UUID |
    | `MyFaker.generateLoremIpsumWords(n)` | `MyFaker.loremIpsum(words: n)` |
    | `MyFaker.generateName()` / `generatePhoneNumber()` / `generateAddress()` | `MyFaker.name()` / `phoneNumber()` / `address()` |
    | `MyFaker.generateEmail(name)` | `MyFaker.email(name: name)` |
    | `MyFaker.generateUser(min, max)` | `MyFaker.user(minAge: min, maxAge: max)` |
    | `MyFaker.generateUsers(count, min, max)` | `MyFaker.users(count: count, minAge: min, maxAge: max)` |
    | `MyDebouncer()` / `MyThrottler()` with no duration | pass it: `MyDebouncer(const Duration(milliseconds: 300))` |
    | `debouncer.run(f, immediateFirstRun: true)` (per call) | `MyDebouncer.immediate(duration)` (same for `MyThrottler`) |
    | `debouncer.isRunning` / `throttler.isRunning` | `isActive` (a burst or window is open) or `isPending` (a call is waiting) |
    | `await retry.cancel()` | `retry.cancel()` (it no longer returns a future) |
    | `MyCancelableRetry(request, retryIf: ...)` | unchanged; `retryIf` is optional, and `retryOnError` retries thrown errors |
    | `MyCancelableOperation` / `MyCancelableCompleter` / `CancelableCompleterX` | `CancelableOperation` / `CancelableCompleter` from package:async |
    | `TimeUtils.executionDuration(task)` | `final (_, took) = await MyStopwatch.measure(task)` |
    | `TimeUtils.executionDurations(tasks)` | `MyStopwatch.benchmark(task, runs: n)` to compare timings, or `[for (final t in tasks) (await MyStopwatch.measure(t)).$2]` |
    | `TimeUtils.runWithTimeout(task: t, timeout: d)` | `Future.sync(t).timeout(d)` |
    | `TimeUtils.runPeriodically(interval: d, onExecute: f)` | `Timer.periodic(d, (t) => f(t, t.tick))` |
    | `TimeUtils.compareExecutionTimes(taskA: a, taskB: b)` | `(await MyStopwatch.benchmark(a), await MyStopwatch.benchmark(b))` |
    | `TimeUtils.throttle(f, d)` | `MyThrottler.immediate(d)` and `throttler.run(f)` |
    | `MyTimeAgo.toUnitString(n, unit: 'day', langCode: 'es')` | `MyTimeAgo.toUnitString(n, unit: MyTimeUnit.day, locale: 'es')` |
    | `MyTimeAgo.format(d, locale: 'gr')` | `locale: 'el'` (`gr` isn't a language code) |
    | `LookupMessages` / `FutureLookupMessages` | `MyTimeAgoMessages` / `MyTimeAgoFutureMessages`, extended rather than implemented |
    | `String prefixAgo() => …` (and `prefixFromNow`, `suffixAgo`, `suffixFromNow`, `wordSeparator`) | `String get prefixAgo => …` |
    | `EnMessages()`, `DeMessages()` and the other language classes | removed: pick a language by locale code (`locale: 'de'`), or extend `MyTimeAgoMessages` |

    Behaviour changes:
    - The logger has new static settings: `MyLogger.sink` (where records
      go; defaults to `MyLogger.printSink`), `enabled` (debug builds only by
      default, as before), `tag` (defaults to `nexa`), `showTime`, `colors`
      and `icons`. Every
      call accepts `tag:`, and a function passed as the message is called
      only when the message is logged.
    - The print sink prints each line separately and splits lines longer
      than 800 characters, so a multi-line message reaches `print` as
      several calls.
    - Console output is coloured by level with ANSI codes (`MyLogger.colors`
      is `true` by default). Xcode's console shows the codes as text; set
      `MyLogger.colors = false` there.
    - `MyDebouncer` and `MyThrottler` gained `flush()`, which runs the
      waiting call at once. `MyDebouncer` takes `maxWait:` so a call that
      keeps being replaced still runs that often, and
      `MyThrottler.immediate(d, trailing: true)` also runs the latest call
      dropped during a window when the window ends.
    - `MyCache` gained `maxEntries` (drops the least recently used value),
      `fetch(refresh: true)`, a per-call `ttl`, `peek`, `put` and a `clock`
      for tests. A negative duration or `maxEntries < 1` throws an
      `ArgumentError`, and a value now expires exactly at its duration
      (it used to stay valid for that one instant).
    - Console output starts each message with a level icon (🔎 🐛 💡 ⚠️ ⛔ 💀);
      set `MyLogger.icons = false` to turn it off.
    - A debounced or throttled call that is replaced by a newer call, or
      dropped by `cancel()` or by an immediate throttler, now fails with
      `MyCallCanceled` instead of never completing. These futures are
      marked as handled, so fire-and-forget calls stay silent.
    - `MyThrottler()` runs the latest call at the end of each window (it ran
      the first, by then stale, call). `MyThrottler.immediate` still runs
      the first call and drops the rest.
    - `MyCache` removes expired entries, has `invalidate(key)` and
      `clear()`, and uses a monotonic clock, so changing the device time no
      longer expires or revives entries.
    - `MyCancelableRetry` waits `delayFactor` before the first retry (it
      waited twice that) and validates its settings. A `cancel()` made while
      the retry check is running no longer waits out the next delay, and a
      `cancel()` while nothing is running still does nothing. Delays are
      capped before the random variation is applied, so retries at
      `maxDelay` still spread out, and very large delays no longer
      overflow. It is now a `final class`, with new `onRetry`, `random`
      and `wasCanceled` members.
    - `MyTimeAgo` English drops "about" and short English drops "~": "5
      minutes ago" (was "about 5 minutes ago"), "5 mins" (was "~5 mins").
      English shows weeks from 7 to 29 days ("2 weeks ago"); other
      languages keep showing days unless their messages override the new
      optional `weeks`. `MyTimeUnit.week` is new. Portuguese (`pt`,
      `pt_short`) is built in, and `MyTimeAgo` is an `abstract final class`.
    - `MyGuid.ulid()` is monotonic: ULIDs made in the same millisecond add 1
      to the previous random part, so they sort in creation order. The new
      `MyGuid.uuidV7()` makes time-ordered UUIDs (RFC 9562), `uuid` accepts
      a `random:` for repeatable test data, and `randomId` accepts an
      `alphabet:` and throws an `ArgumentError` for a negative length or an
      empty alphabet.
    - `MyFaker.random` can be set to a seeded `Random` for repeatable
      output, and now repeats every field of a fake user, its `id` (a UUID
      rather than a ULID) and image URL included. `user` throws an
      `ArgumentError` when `minAge` is greater than `maxAge`.
    - `MyFaker` data is safe to send to real services: emails use only
      `example.com` / `.org` / `.net` and look like
      `jane.smith42@example.com`; phone numbers are fictional
      `NXX-555-01XX` numbers; addresses have a matching city, state and
      zip code and a house number. Names include accented, non-Latin and
      long names, and users have a `birthday` matching their `age`.
  - Map helpers. The extensions are renamed: `MapUtils`, `MapBasics`,
    `MapGetOrElse` and `MapExt` → `MyMapHelpers`; `MapScrewdriver` →
    `MyMapFilters` (and `MyMapHelpers` for `toJson`); `JsonGetters` →
    `MyJsonGetters`. The new `MyMapTransforms` holds `mapKeys`,
    `mapValues`, `camelCaseKeys` and `snakeCaseKeys`.

    | common_tools | nexa_core |
    |---|---|
    | `map.contains(k, v)` / `map.removeExact(key: k, value: v)` | `map.containsEntry(k, v)` / `map.removeEntry(k, v)` |
    | `map.filter(test)` / `map.reject(test)` | `map.where(test)` / `map.whereNot(test)` |
    | `map.whereKey(t)` / `map.whereValue(t)` | `map.where((k, _) => t(k))` / `map.where((_, v) => t(v))` |
    | `map.filterKeys(keys)` / `map.rejectKeys(keys)` | `map.only(keys)` / `map.except(keys)` |
    | `map.filterValues(vs)` / `map.rejectValues(vs)` | `map.where((_, v) => vs.contains(v))` / `map.whereNot((_, v) => vs.contains(v))` |
    | `map.removeKeys(keys)` | `map.except(keys)` for a copy, or `map.removeWhere((k, _) => keys.contains(k))` to change it |
    | `map.filterNull()` / `map.filterEmpty()` | `map.whereNotNull()` / `map.whereNotEmpty()` |
    | `map.get(k, defaultValue: d)` | `map.getOrElse(k, () => d)`, or `map[k] ?? d` |
    | `map.getValue<T>(k, defaultValue: d)` | `map.parse<T>(k, value: d)` |
    | `map + (k, v)` / `map << MapEntry(k, v)` | `map[k] = v` |
    | `map.prefixKeys(p)` / `suffixKeys(s)` | `map.mapKeys((k) => '$p$k')` / `map.mapKeys((k) => '$k$s')` |
    | `map.prefixValues(p)` / `suffixValues(s)` | `map.mapValues((v) => '$p$v')` / `map.mapValues((v) => '$v$s')` |
    | `map.capitalizeKeys()` / `kebabCaseKeys()` | `map.mapKeys((k) => k.capitalize!)` / `map.mapKeys((k) => k.paramCase!)` |
    | `map.capitalizeValues()` / `camelCaseValues()` / `snakeCaseValues()` / `kebabCaseValues()` | `map.mapValues((v) => v?.toString().capitalize)` and so on |
    | `map.join2(divider: d)` / `join2(convert: f)` | `map.values.join(d)` / `map.entries.map((e) => f(e.key, e.value)).join(d)` |
    | `map.records` | `map.entries.map((e) => (e.key, e.value))`, or `for (final MapEntry(:key, :value) in map.entries)` |
    | `map.forEachCanBreak(action)` | a `for` loop with `break`, or `map.entries.any((e) => action(e.key, e.value))` |

    Behaviour changes:
    - `getListOrNull<int>` no longer cuts fractions off: `[1.5, 2]` gives
      `null` instead of `[1, 2]`. List items are converted like
      `parseOrNull`, so `['1', '2']` gives `[1, 2]`.
    - `parse` / `parseOrNull` convert for nullable types too:
      `parseOrNull<int?>` on `3.0` gives `3` (it gave `null`).
      `parseOrNull<String>` converts numbers and booleans like
      `getStringOrNull`.
    - `getIntOrNull('3.0')` gives `3`, like `getIntOrNull(3.0)`. Numbers
      parsed from text must be finite.
    - `getMapOrNull` returns `null` for a map with any non-`String` key
      instead of catching the cast error.
    - `whereNotEmpty` (was `filterEmpty`) also drops whitespace-only text,
      empty lists and empty maps.
    - `only` and `except` always return a new map; `removeKeys`, which
      changed the map in place, is removed.
  - String helpers. The extensions are renamed: `StringConversions` →
    `MyStringConverters`, `StringNormalization` → `MyStringCase`,
    `StringValidators` → `MyStringValidators`, `StringToFileValidators` →
    `MyStringFileValidators`, `MiscExtensions` → `MyStringMisc`,
    `StringOperators` → `MyStringOperators`, `SanitizerExtensions` →
    `MyStringSanitizers` and `StringSimilarityExtensions` →
    `MyStringSimilarity`.

    | common_tools | nexa_core |
    |---|---|
    | `s.toDateOrNull()` / `toDateOr(d)` / `toDateOrNow()` | `s.toDateTime()` / `s.toDateTime() ?? d` / `?? DateTime.now()` |
    | `s.toNumOrZero()` | `s.toNum()` |
    | `s.ifEmpty(f)` / `s.ifNull(f)` / `s.ifBlank(o)` | `s.isBlank ? f() : s` / `s.getOrNull() ?? f()` / `s.getOrNull() ?? o` |
    | `s.ifNotBlank(o)` / `s.emptyIf(o)` / `s.nullIf(o)` / `s.asIf(test, a, b)` | `s.isNotBlank ? o : s` / `s == o ? '' : s` / `s == o ? null : s` / `test(s) ? a : b` |
    | `a > b` / `>=` / `<` / `<=` (compared lengths) | `a.length > b.length`, or `a.compareTo(b)` to sort |
    | `s.replaceFirst(a, b)` on a nullable string | `s?.replaceFirst(a, b)` |
    | `s.repeat(n)` / `s.append(x)` / `s.prepend(x)` | `s * n` / `s + x` / `x + s` |
    | `s.reverseSlash(0)` / `reverseSlash(1)` | `s.replaceAll('/', r'\')` / `s.replaceAll(r'\', '/')` |
    | `s.isLatin` | `s.matches(pattern: r'^[a-zA-Z\s]+$')`, or `s.isLettersOnly` for any alphabet |
    | `s.toArray` / `s.reverse` / `s.shuffle` | `s.toCharList()` / `s.reversed()` / `s.shuffled([random])` |
    | `s.obscure(obscure: true)` | `s.obscure()` (it always obscures) |
    | `s.isDivisibleBy('4')` / `isUuid('4')` / `isIP('4')` / `isISBN('10')` | pass an `int`: `isDivisibleBy(4)`, `isUuid(4)`, `isIP(4)`, `isISBN(10)` |
    | `s.isIn('text')` / `isIn(value)` | `'text'.contains(s)` / `s.isIn([value])`; `isIn` takes an `Iterable` |
    | `s.isPPT` / `s.isFile` | `s.isPpt` / `s.isKnownFileType` |
    | `LRUCache` | removed from the public API (the similarity cache is internal) |
    | `StringSimilarity.removeDiacriticsWithPackage` / `compareAsync` | pass `removeDiacritics` from the `diacritic` package as `preProcessor` / call `compare` |

    Behaviour changes:
    - The text `'null'` is an ordinary string: `'null'.isNull` and
      `'null'.isBlank` are now `false`, so `getOrNull`, `getOrDefault` and
      every check that skips blank text keep it.
    - `equalsIgnoreCase` treats two `null`s as equal and `''` as equal to
      `''`, but no longer treats a blank string as equal to `null`.
    - `isPhoneNumber` accepts formatted numbers such as `+1 (555) 123-4567`
      and any 3 to 15 digits (it required 9 to 16 characters).
    - `isUrl` needs a host (`mailto:` and `a:b` are no longer URLs).
    - `isNum` / `isDouble` / `toNumOrNull` / `toDoubleOrNull` reject `NaN`
      and `Infinity`. `toBoolOrNull` ignores surrounding whitespace.
    - `isLowerCase` / `isUpperCase` need at least one letter (`'123'` is
      neither). `isLettersOnly` and `onlyLetters` accept every alphabet.
    - `removeSpecial` and `hasSpecial` treat any letter or digit in any
      alphabet as normal and every other symbol as special;
      `removePunctuation` removes Unicode punctuation (including `_`) and
      keeps accented letters.
    - `strip`, `leftTrim`, `rightTrim`, `whitelist` and `blacklist` take
      their characters literally, so `-` is no longer a range.
    - `toEnum` returns `null` (or `orElse()`) when nothing matches instead
      of throwing, and ignores surrounding whitespace.
    - Case conversion keeps acronyms together: `'HTTPServer'.snakeCase` is
      `http_server` (was `h_t_t_p_server`).
    - `capitalize` only uppercases the first character (`'iPhone'` →
      `IPhone`, was `Iphone`), and `initials` gives one letter for a single
      word (`'John'` → `J`, was `JO`).
    - `charAt` returns `null` for an out-of-range index on any string, and
      `charOccurrences` returns a `Map<String, int>`.
    - `truncateMiddle(n)` returns the value unchanged when it is `n`
      characters or shorter. `reversed()`, `shuffled()`, `toCharList()` and
      `obscure()` keep emoji and other non-BMP characters whole.
    - `wordCount` counts words in any alphabet; `trimAll` also collapses
      tabs and newlines.
    - File checks also recognise MIME types (`'image/png'.isImage`).
  - Number helpers. The extensions are renamed: `NumConverters` →
    `MyNumConverters`, `NumTimeConverters` → `MyNumDurations`,
    `HumanReadableWords` → `MyNumWords`, `CurrencyNumX` / `CurrencyStringX` →
    `MyNumCurrency` / `MyStringCurrency`, `NumHelper` → `MyNumHelpers`,
    `NumOperators` → `MyNumOperators`, `NumSanitizers` → `MyNumSanitizers`
    and `NumValidators` → `MyNumValidators`. `NumbersHelper` is now the
    `abstract final class MyNumbers`.

    | common_tools | nexa_core |
    |---|---|
    | `x.swapSign()` / `half` / `third` / `quarter` / `fifth` / `tenth` | `-x` / `x / 2` / `x / 3` / `x / 4` / `x / 5` / `x / 10` |
    | `x.doubled` / `tripled` / `quadrupled` / `squared` / `absolute` | `x * 2` / `x * 3` / `x * 4` / `x * x` / `x.abs()` |
    | `x.asPercentage()` / `x.percentageOf(p)` | `x / 100` / `x * p / 100` |
    | `x.roundWithDigit(d)` | `x.roundToPrecision(d)` |
    | `x.coerceIn(a, b)` / `coerceAtLeast(a)` / `coerceAtMost(b)` | `x.clamp(a, b)` / `math.max(x, a)` / `math.min(x, b)` |
    | `x.count(s)` / `indexesOf` / `indexOfFirst` / `indexOfLast` / `padLeft` / `padRight` / `startsWith` / `endsWith` / `contains` | the same method on `x.toString()` |
    | `x.digitsBetween(a, b)` / `digitsBeforeFirst` / `digitsAfterFirst` / `digitsBeforeLast` / `digitsAfterLast` | slice `x.toString()` with `indexOf` / `substring`, then `num.tryParse` |
    | `x.isInteger` | `x.isWhole` |
    | `n.minutesAgo` / `minutesAfter` (and the `hours`, `days`, `weeks` versions) | `n.minutes.ago` / `n.minutes.fromNow` |
    | `n.month` | `n.months` |
    | `n.range` / `a.until(b)` | `0.to(n)` / `a.to(b)` |
    | `NumbersHelper.fromRomanNumeral(s)` | `s.fromRomanNumeral` |
    | `SizeUnit.BYTES` / `KB` / `MB` / `GB` / `TB`, `unit.id` | `SizeUnit.bytes` / `kb` / `mb` / `gb` / `tb`, `unit.exponent` |

    Behaviour changes:
    - `1.5.hours`, `0.5.days` and the other `Duration` getters keep the
      fraction (they cut it off: `1.5.hours` was 1 hour).
    - `isPrime`, `isPerfectSquare`, `isPerfectCube`, `isFibonacci`,
      `isPowerOf` and `isLeapYear` are `false` for fractions (`7.5.isPrime()`
      was `true`). `isEven` / `isOdd` are both `false` for fractions
      (`2.5.isOdd` was `true`).
    - `between(min, max, inclusive: false)` leaves out both bounds (it
      included `min`).
    - `toInt()` / `toIntOrNull()` / `toIntOr()` treat `NaN` and infinity like
      `null` instead of throwing, so `primeFactors` and similar no longer
      throw on them. `primeFactors` ignores the sign (`-12` gives
      `[2, 2, 3]`; it threw).
    - `factorial` throws above `20`, where it used to overflow silently.
    - `toSignificantDigits` keeps zeros before the decimal point (`100` with
      3 digits is `100`, was `1`). `toPrecision` drops all trailing zeros
      (`1.5.toPrecision()` is `1.5`, was `1.50`).
    - `toWords()` reads values like `1e-7` (it threw), throws an
      `ArgumentError` for `NaN` / infinity, and takes `decimals` to round
      first: `(0.1 + 0.2).toWords(decimals: 2)` is `zero point three`.
    - `to(end, step:)` rounds each value to the decimals of the start and
      step, so `0.to(1, step: 0.1)` gives `0.3`, not `0.30000000000000004`.
    - `repeat` passes indexes from `0` like `List.generate` (they started at
      `1`) and gives an empty list for negative counts (it used the absolute
      value). `randomList` returns `List<int>` and takes a `Random`.
    - `ordinal` is `''` for `null` (was `'0'`) and uses the whole part
      (`21.0` is `21st`, was `21.0st`). `bitCount` ignores the sign.
      `compact` / `formatComma` give `0` for `null` (they threw).
      `toClockFormat(showSeconds: true)` gives `00:00:00` for `null`.
    - `toPrice` / `toPercentage` put no space before or after the symbol
      (`$12.50`, `12%`; were `$ 12.50`, `12 %`); pass `unit: 'Rs '` if you
      want one. `NaN` and infinity format as `0`.
  - Bool, `Duration` and `MyPickedFile` helpers. The extensions are renamed:
    `BooleanExtensions` → `MyBoolHelpers`, `DurationTimeExtension` →
    `MyDurationHelpers` and `FileExtensionX` → `MyPickedFileHelpers`.

    | common_tools | nexa_core |
    |---|---|
    | `b.isTrue` / `b.isFalse` | `b == true` / `b == false` |
    | `b.binary` | `'${b.toInt()}'` |
    | `b.toInt` (getter) / `b.toggle` | `b.toInt()` / `b.toggled` |
    | `randomBool()` | `Random().nextBool()` |
    | `d.times(n)` / `d.divide(n)` | `d * n` / `d ~/ n` |
    | `DurationTimeExtension.daysPerWeek` / `nanosecondsPerMicrosecond` | `DateTime.daysPerWeek` / `1000` |
    | `d.absoluteHours` / `absoluteMinutes` / `absoluteSeconds` | `d.hoursPart` / `minutesPart` / `secondsPart` |
    | `d.delay(() => v)` / `d.delay<void>()` | `d.delayThen(() => v)` / `d.delay()` |
    | `file.isPPT` / `file.isFile` | `file.isPpt` / `file.isKnownType` |

    Behaviour changes:
    - `and` / `or` follow three-valued logic: `false.and(null)` is `false`
      and `true.or(null)` is `true` (both were `null`).
    - `inWeeks` cuts off the remainder like `inDays` (8 days is now 1 week,
      was 2).
    - `isInDays` is `false` when `isInYears` is `true`, so exactly one
      `isIn…` getter is `true`; they now also work for negative durations.
    - `hoursPart` / `minutesPart` / `secondsPart` keep the sign: 90 minutes
      back is `-1` / `-30` (the old getters gave `23` / `30`).
    - `MyPickedFile` helpers read `name` before `path`, so files made from
      bytes or picked on the web (`blob:` paths) get a file name, extension
      and type. Type checks match the MIME type or the extension.
    - `getSizeWithSuffix` now uses `num.fileSizeWithSuffix`, so it says
      `bytes` (was `Bytes`), and byte counts never get decimals (`3 bytes`,
      was `3.0 Bytes` with `decimals: 1`). The same decimals fix applies to
      `num.fileSizeWithSuffix`.
  - `MyRegex` and `MyRegexMatcher` are `abstract final` classes, every
    `MyRegex` pattern is `final` and `MyRegex.uuid` is unmodifiable, so
    assigning a pattern no longer compiles. `MyRegexMatcher.matchFile`
    accepts a `String?` and `matchMultiple` any `Iterable<RegExp>`.
  - `MyRegex` patterns are corrected, so some inputs match differently:
    - `email` and `uuid` ignore case (lowercase UUIDs used to fail).
    - `phone` accepts `+1 (555) 123-4567` and rejects junk like `++++1`,
      `1-----` and `555)123`; it needs 3 to 15 digits.
    - `creditCard` accepts MasterCard 2221-2720 and UnionPay `62…`.
    - `password` counts any non-alphanumeric, non-space character as
      special (was only `!@#$&*`).
    - `hexColor` also accepts 4 and 8 digit colors with alpha.
    - `ipv6` accepts embedded IPv4 (`::ffff:1.2.3.4`).
    - `imageUrl` must match the whole URL, ignores case, allows ports,
      `%` and `~`, and needs `//` after the scheme.
    - MIME patterns ignore case and parameters
      (`application/json; charset=utf-8`), and the Excel / PowerPoint dots
      are escaped. `mimeTypeTxt` adds `text/rtf`.
    - Archives include 7z / rar / gzip MIME types and `.tgz` / `.bz2`, so
      `isArchive` works for `.7z` and `.rar` files.
    - SVG is never an image: `mimeTypeImage` and `MyFileType.image` no
      longer match `image/svg+xml` (use `MyFileType.svg`).
    - `image` adds heic, heif, avif and ico; `audio` adds m4a, oga and opus.
    - `MyRegexMatcher.match` returns `false` for an empty `pattern` (it
      matched everything).
  - `ResponseDecoder` is now `MyNetworkResponseDecoder` (the old name clashed
    with dio's, so importing both needed `hide`).
  - `MyJwtDecoder.getExpirationDate` returns `DateTime?`, `getRemainingTime`
    and `getTokenTime` return `Duration?` (null when the claim is missing).
  - `MySliderThemeData.copyWith(themeData:)` is now
    `copyWith(sliderThemeData:)`.
  - `MySwiper.children` / `.list`: `scale` is `double?` with no default, and
    both take `fade`. `PageIndicator.activeSize` is `double?` (defaults to
    `size`). `MySwiperArrowPagination.autoHideWhenAtBoundary` is a `bool`.
  - `MyPicker.showMultiPicker` / `showMultiLinkedPicker`: `duration` is
    `Duration?` (null uses the Material default).
  - New: `MyImageViewer.thumbnailShape`, `MyChatCollapsible.duration` and
    `curve`.
- **Parameters that were silently ignored now work.** If you set them, the
  look may change: `MyBadge.style`, `MyBanner.bannerWidth`,
  `MyResult.iconSize` / `iconColor`, `MyTooltip.height`,
  `MyBreadcrumbLink.normalColor` / `hoverColor`, `MyCheckbox.duration`,
  `MyDecorator.borderWidth`, `MyUpload.onCancel`, `MyFractionPagination`
  `color` / `activeColor`, `ScaleTransformBuilder.alignment`,
  `PageIndicator.activeSize`, toast `maxHeight`,
  `MySwipeCellAction.iconColor`, `MyImageGrid.reverse`,
  `GalleryImageViewWrapper.radius`, `MyDurationPickerDialog.decoration`,
  `MyBottomSheet.show(duration:)`, the picker `duration` and
  `MyChatCollapsible.collapsed`.
- **Behaviour changes:**
  - `MyText` without `textScaler` follows the system text size (it used to
    ignore it). Pass `textScaler: 1` for the old look.
  - `MyFavoriteButton`: `icon` is the unselected icon and `selectedIcon` the
    selected one (they were swapped). Swap them back if you worked around it.
  - `MyDialogAnimation.slideLeftRight` / `slideRightLeft` move in the
    direction their names say (they were reversed).
  - `MyTable` no longer sorts your `data` list in place, and callback row
    indices always refer to your `data`. A third click on a sort arrow
    restores the original order.
  - `MyLinkText` shows a SnackBar with `MyTranslations.linkLaunchFailed`
    when a link can't be opened, instead of throwing.
  - `MyBadge` with no `count` and no `message` shows a dot, not "null".
  - `MySwiper`: an explicit `transformer` wins over `scale` / `fade`.
    `MySwiperArrowPagination` on a non-looping swiper hides (or, with
    `autoHideWhenAtBoundary: false`, disables) only the arrow at the end
    instead of hiding both.
  - `MySliderThemeData.copyWith` keeps the capsule style.
  - `MyImage` with a `MyPickedFile` reads its bytes (in-memory files work).
  - `MyTab(iconData:)` alone works; with text plus `iconData` its
    `preferredSize` is 72 (it was 46).
  - Draggable popup panels keep the dragged height.
  - `CrossFadedTransition` shows a new child of the same type and key at
    once (it used to keep the old one).
  - `MyMenuButton` / `MyMenuLabel` work in horizontal `MyMenuGroup`s.
  - `MyJwtDecoder.isExpired` is false for a token without `exp`, and true at
    exactly `exp`. A non-numeric `exp` / `iat` throws `FormatException`.
  - `MyRetryPolicy(maxAttempts:)` below 1 fails an assert (release builds
    send once).
  - `MyThrottler()` (default `immediateFirstRun: false`) runs the action when
    the window ends; use `MyThrottler.immediate()` to run it at once.
  - `MyCache.fetch` runs the callback once for concurrent calls on a
    key, and doesn't cache failures.
  - `start.to(end, inclusive: false)` excludes `start` as well as `end`.
- **All default UI text comes from `MyTranslations`** (`nexa_theme`), so
  an app translates nexa in one place via `MyLocalizationsDelegate` /
  `MyUILayer`. The English defaults are unchanged, apart from the hero dialog
  barrier label (now `dismiss`, "Dismiss"). Signature changes:
  - `cancelText` is `String?` (default `MyTranslations.cancel`) on
    `MyActionSheet`, its `show*ActionSheet` methods, `MyActionSheetList`,
    `MyActionSheetGrid`, `MyActionSheetGroup` and `buildCancelButton`.
  - `MyPagination.previousLabel` / `nextLabel`, `MyUploadFile.loadingText` /
    `retryText` / `errorText` and `MyReadMoreText.trimExpandedText` /
    `trimCollapsedText` are `String?`.
  - `MyError.generic` / `.empty` / `.noInternet` / `.restricted` /
    `.pageNotFound`: `title` / `subtitle` default to the translated text, so
    passing `null` no longer hides them; pass `''` instead.
  - `MySwiperControl.buildButton` takes a `BuildContext` first.
  - Custom `MyTranslations` subclasses get the new fields with English
    defaults; override the ones you translate.
- **More behaviour changes:**
  - Bottom popup panels (`MyPopupBottomDisplayPanel`,
    `MyPopupBottomConfirmPanel`) are 24 px shorter: the header space was
    reserved twice.
  - `MyTable.defaultSort` sorts the first display (it only highlighted the
    arrow), and the active sort stays applied when `data` changes.
  - `MyFavoriteButton` follows changes to `selected`.
  - `MySwipeCellAction`: `spacing` runs along `direction`, and the label
    uses `labelStyle.color` (white by default).
  - `MyImage` reads file paths and `File`s through `MyPickedFile` instead of
    `FileImage`; nexa_ui and nexa_services no longer import `dart:io`
    outside conditional imports.
- **Behaviour fixes you may notice** (each was a bug against the docs):
  - `DateTime.isNight` ends at 04:59, not 05:59. `isSameDate`, `isToday`
    and the month-boundary checks no longer slip a day near midnight outside
    UTC. `isSameWeek` also compares the year.
  - `MyCancelableRetry.maxAttempts` counts the first call (the default of 8
    used to allow 9 calls). A request that throws no longer leaves it stuck
    "running".
  - `runWithTimeout` now throws `TimeoutException` when the task is slow.
  - `String?.leftTrim` / `rightTrim` return `''` for blank input (null only
    for null). File-type checks such as `isPdf` ignore case.
  - `Iterable.joinToString` follows Kotlin: prefix and postfix wrap the whole
    result, and truncation is `1, 2, ...`.
  - **`nexa_network` requests:**
    - Query strings written in `path` (`/items?page=2`) are part of the
      cache key; pages used to share one entry.
    - A custom `Dio` passed to `MyDioNetworkClient` gets token refresh and
      error mapping like the built-in one, and an empty `baseUrl` is filled
      from the config.
    - Errors thrown by a token provider, connectivity probe, refresh
      strategy or interceptor reach the caller as a
      `MyUnknownNetworkException` (with the original as `cause`), and
      `onError` interceptors run once per failed request.
    - 429 is retried only if it is in `retryableStatusCodes` (it always
      was). A `Retry-After` header sets the wait; longer than
      `MyRetryPolicy.maxRetryAfter` (30 s by default, `null` to ignore the
      header) means no retry.
    - Requests that get a 401 at the same time share one `refreshToken()`
      call, and a request whose token was already replaced retries without
      refreshing.
    - Cancelling a request while it waits to retry ends the wait at once.
    - Native downloads without `savePath` are named after the
      `Content-Disposition` header, and a failed one leaves no empty temp
      folder.
    - Logs at `MyNetworkLogLevel.body` redact `password`, `client_secret`,
      tokens and similar fields in bodies and query strings; see
      `MyNetworkLoggerConfig.redactedFields`.
    - `copyWith` on requests and the config can clear a nullable field
      (`copyWith(timeout: null)`). `MyNetworkResponse.copyWith` is new.
    - `MyNetworkException.toString()` names the type and request:
      `MyNotFoundNetworkException: GET /users/7 → 404: User not found`.
  - `MyMemoryCacheStore.read` returns expired entries; the client drops them
    unless `MyCachePolicy.staleIfError` is set (stale entries used to be
    unreachable). Custom `MyCacheStore`s should do the same.
  - The `decimal`, `decimalWithDp` and `signNumber` input formatters reject
    only the invalid keystroke instead of clearing the field.
  - Tapping the mask of a `MySlidePopupRoute` (action sheets, drawers,
    popups) closes it immediately and calls `barrierClick`; it used to wait
    for the double-tap timeout, or never call it.
  - `MyIndexes` no longer disposes a `scrollController` you pass in.
  - The calendar date picker (`MyDatePicker.date` / `dates`,
    `MyCalendarPickerDialog`) follows the app's locale like the range picker
    does: the month header, month names and weekday row are translated, and
    the week starts on the locale's first day (Monday in most of Europe)
    instead of always Sunday. English apps look the same. The faded days of
    the next and previous month no longer slip a day around daylight saving
    changes.
  - **`nexa_services`:**
    - Image picks accept webp, heic/heif, bmp and any `image/` MIME type;
      video picks accept any `video/` MIME type. Only jpg, png and gif used
      to pass.
    - Extensions in `allowedExtensions` match without case or a leading dot
      (`'PDF'`, `'.pdf'`).
    - `pickMultipleImages(maxLimit: 1)` picks one image instead of crashing
      on mobile, and `maxSizeInBytes` (new on `pickMultipleImages`) and the
      format check apply on every platform.
    - `showFilePickerPopup(isFilePicker: true)` offers "Choose file" on
      mobile, limited to `allowedExtensions`. The dialog closes before the
      picker opens. New translations: `uploadFile`, `uploadFilePrompt`,
      `chooseFile`.
    - `MyUrlLauncher.launchWebUrl('example.com:8080')` and `'localhost:3000'`
      get `https://` added; they used to fail.
    - `launchPhone` allows 3–15 digit numbers, such as `112`, and keeps `*`,
      `#`, `,` and `;` for USSD codes and extensions. `launchSms` allows
      short codes. Both used to require 9–15 digits.
    - `MyUrlLauncher` logs through the nexa logger (tag `MyUrlLauncher`).
    - `MyImageConverter` disposes the images and the temporary widget tree it
      creates.
  - **`nexa_theme`:**
    - `MyTypography` compares by value, so rebuilding `MyUILayer` no longer
      notifies every widget that reads the theme, or restarts the theme
      animation. `MyThemeData` is `@immutable` with `const` constructors.
    - `MyColorScheme` equality ignores the subclass: a copy or a scheme read
      from JSON equals the built-in scheme with the same colors.
      `toString` starts with `MyColorScheme(`.
    - `MyColorScheme.toJson` always writes eight hex digits, so transparent
      colors keep their alpha (`0x00FFFFFF` used to come back opaque).
    - `toHex()` writes upper case (`#FF2196F3`). `fromHex()` also accepts
      `#RGB` / `#ARGB` shorthand and surrounding spaces, and rejects a `#`
      anywhere but the start.
    - `toMaterialColorScheme` maps the surface container levels, outline
      variant and surface tint from the scheme, and the scrim is black (it
      was the opaque `ring` color). Material 3 cards, dialogs, menus,
      navigation bars and dividers now match the theme.
    - `MyScrollBehavior` uses each platform's physics: bouncing on iOS and
      macOS, clamping elsewhere. It used to bounce everywhere, so Android's
      stretch effect never showed. Pass `physics:` to a scrollable to keep
      bouncing.
    - Geist and Geist Mono are variable fonts (Geist 1.10.0): about 700 KB
      instead of 4.8 MB, with the same families, weights and italics. Glyphs
      may differ slightly from the older static files.
    - English strings use sentence case without ` !!`: `Try again`,
      `Something went wrong`, `No records found`, `No internet connection`,
      `Restricted access`, `404: Page not found`, `Select date` (and the
      other `Select …` titles), `Last {count} months`, `This month` /
      `Last month` / `This year` / `Last year`, `Refreshing…`, and
      `Upload again` instead of `Re-Upload`. Update tests that find these
      texts.
  - **`nexa_ui`:**
    - State that was lost: turning on "reduce motion" (or toggling
      `enableThemeAnimation`) no longer rebuilds everything under
      `MyUILayer`. `MyIndexedStack` keeps visited pages unless
      `disposeUnused: true` (`maxCachedPages` only applies then). A
      `MySwipeCell` stays open when its parent rebuilds. A `MyForm` field that
      replaces one with the same id stays registered.
    - Crashes fixed: `MyTable` with columns wider than the screen, or sorting
      mixed or null values (nulls now sort last); pasting a long code into
      `MyOtp`, or remounting its slots; `MyTimerPageIndicator`, swiper STACK /
      TINDER layouts and dash or wave dividers with zero items or steps (the
      dividers used to hang); a shorter `AnimatedTextKit.texts` list;
      switching `MyPopover` between `controller` and `visible`; a
      `GlobalKey` on `MyImage` or `MyText`.
    - `MyImage(cache: false)` shows the image instead of the loader forever.
      Base64 images are decoded once, not on every build. URLs ending in
      `.SVG` or `.svg?…` and `data:image/svg+xml` URIs render as SVG.
      `precache` warms the cache the image actually uses. Invalid base64
      shows the `error` widget.
    - `MyImageViewer` images are `BoxFit.contain` by default instead of
      stretched, and the thumbnail strip follows the selected thumbnail.
      `MyImageGrid` with three or fewer images respects `numOfShowImages`.
    - `MyTimeCounter` gives the largest unit in the format the whole
      remaining time: `HH:mm:ss` with 30 hours left shows `30:00:00`, not
      `06:00:00`. Repeated controller commands (`pause` after an automatic
      restart) work, and style changes apply.
    - Phone input: the Dominican Republic and Puerto Rico dial code is `+1`
      with their area codes (809/829/849, 787/939); they showed `+18091829`
      and `+17871939`. Pasting `+1…` or `+7…` picks the country by area code,
      then the main country (US, Russia). `onChanged` no longer fires on
      cursor moves, and the cursor no longer jumps to the end.
    - `MyOtpFormField`: `reset()` clears the slots, `readOnly` works, the
      validator gets the entered characters without padding spaces (an empty
      code is `''`), and the first slot offers SMS code autofill.
    - `MyStepper` clamps a typed number when you submit, leave the field or
      press +/−, not on every keystroke, so `50` can be typed with `min: 10`.
      `onChange` and `onOverlimit` fire then too. A minus sign can be typed
      when `min < 0`, and `cleanValue` respects `min`.
    - `MyCheckboxGroup`: `toggleAll` and `reverseAll` call `onChangeGroup`
      once; a check rejected by `maxChecked` isn't reported; screen readers
      get the real checked state.
    - `MySelect`: an async `itemsBuilder` runs again only when the search
      text changes, and the selected option no longer takes focus from the
      search field.
    - Date pickers: a `firstDate` / `lastDate` with a time of day keeps its
      day selectable (`firstDate: DateTime.now()` used to disable today).
      `MyDatePicker.date` clamps its initial date into the bounds.
      `MyDatePicker.dates` returns `[]` when everything is deselected (null
      only means cancel), waits for `min` dates before OK, and no longer
      changes the list you passed in. In month and year views a period is
      disabled only when all its days are. Range lengths count calendar days
      across daylight saving changes, and quick ranges that break
      `minRangeDays` / `maxRangeDays` / the day predicate aren't offered.
      Time-range auto-adjust compares minutes, not only the hour.
    - The duration dial changes on tap, and dragging back past zero stops at
      zero instead of jumping to 59 minutes.
    - `MyColorPicker` keeps the hue on greys, black and white, and records
      recent colours only when an edit is committed, not on every keystroke.
    - `MyUpload` ignores a second pick while one is running, and reports
      errors (including too many initial files) to `onError` /
      `onMaxLimitReached` instead of throwing.
    - `MyTable` select-all reports only rows that can be selected.
      Shift-click ranges in `MyTree` keep the anchor selected.
    - `MySwiper`: `index` is applied only when it changes (a parent rebuild
      used to jump back), index changes animate, adding or removing items
      keeps the current page, autoplay stays stopped after `stopAutoplay()`,
      STACK / TINDER honour `index` and `controller.move`, and Tinder cards
      rotate in real degrees (about 20° instead of 6°).
    - `MySteps` shows each step's own state, so an error on a finished step
      stays visible; `jumpTo` clamps.
    - `MySideBar` follows later `loading` and `value` changes and scrolls far
      enough to show the selected item. `MyNavBar` items respond to taps on
      their padding.
    - `MyMultiTapDetector.duration` is the real maximum gap between taps
      (it was about 300 ms whatever you set).
    - `MyTab` text follows the tab bar's `labelStyle` /
      `unselectedLabelStyle` weight and size.
    - `MyRefreshTrigger` reports an `onRefresh` error through
      `FlutterError.onError` instead of rethrowing, and can't get stuck
      refreshing.
    - Overlapping `MyLoadingOverlay.async` calls keep the overlay until the
      last one finishes; `dismiss()` still closes it at once.
    - Popup panels ignore horizontal scrolling in their content and keep
      following the content's height.
    - `MyBottomSheet` uses the theme (or `color`) instead of white, so it
      works in dark mode; `floating` honours `useSafeArea`.
    - `MyFutureBuilder` / `MyStreamBuilder` show `initialData`, and
      `rememberFutureResult` keeps the first future. `FocusableControlBuilder`
      reports real focus, not only the keyboard highlight.
      `ListenablesBuilder` with a `threshold` shows the last change.
      `MyPlatform.targetPlatform` is correct on web.
    - Widgets keep what the user did when the parent rebuilds with the same
      props, and follow props that actually change:
      - `MyCheckboxGroup` / `MyRadioGroup` compare `checkedIds` /
        `selectId` by value, so a rebuild with an equal list no longer
        resets the selection. A changed list resets it fully: boxes not in
        the list end up unchecked.
      - `MySwitch`, `MyCheckbox`, `MySlider`, `MyRangeSlider` and
        `MySelectTag` re-sync from their value prop only when it changes.
        To force them back, pass a different value or a new key.
        `MyRatingBar` clamps the rating when `maxRating` drops.
      - `MyDateField` follows `selected` and `selectedRange`, including
        `null`, so `Form.reset()` and `setValue(null)` clear it.
      - `MyIndexes` keeps the active letter for an equal `indexList`, and
        `MySteps` keeps its progress when the step count changes.
        `MyCollapse` panel state follows `MyCollapsePanel.value` when panels
        are inserted, removed or reordered (give each panel a unique value).
      - `MyNoticeBar` doesn't restart its marquee for equal content, style
        or side widgets. `AnimatedBounce` and `AnimatedFadeScale` don't
        replay, and `MyMarqueeWidget` doesn't restart, for an equal child;
        give the child a new `Key` to replay.
    - Swapping or removing a `controller`, `focusNode` or `eventController`
      works on `MyInput`, `MyInputFormField`, `MyTextarea(FormField)`,
      `MyCheckbox`, `MyRadio`, `MyButton`, `MyStepper` and `MyFocusable`; it
      used to keep the old one or throw. A form field given an external
      controller takes its text as the value. `MyInputFormField` /
      `MyTextareaFormField` `reset()` call `onChanged` once, not twice.
      `MyStepper` re-clamps when `min` / `max` change, without calling
      `onChange`.
    - Turning a flag on or off no longer rebuilds the child from scratch:
      `MyUILayer(platform:)` (it now always inserts a `MyPlatformScope`),
      the keyboard focus ring, `AnimatedBlur`, `SplitView` at its breakpoint,
      and the `enabled:` flag of the `center`, `padding`, `opacity`,
      `sizedBox` and `clickable` widget extensions, which now leave an inert
      wrapper when disabled. `expanded` and `flexible` can't do this, since
      Flutter needs them directly inside a `Flex`.
    - `MyTabIndicator` reads the primary colour when it is created and has
      value equality, so the tab bar no longer rebuilds its indicator
      painter on every parent rebuild; its constructor is no longer
      `const`. `MyTabBar` fills its parent (capped at the screen width)
      instead of always taking the screen width.
    - Overlays close themselves and work with nested navigators (go_router
      `ShellRoute` and similar):
      - `MyDialog.show` passes the dialog route's context to `builder`, so
        `Navigator.pop(context)` closes the dialog and theme / MediaQuery
        lookups resolve at the dialog. It used to pass the caller's context.
        `autofocus` inside dialog content now works.
      - Action sheet items and cancel buttons close the sheet's own route,
        and the sheet closes before `onSelected` / `onCancel` run. A page
        pushed from `onSelected` used to be popped straight away.
      - `MyDrawer.close()` closes the drawer even when a dialog or page is
        above it (the drawer is removed without animation); it used to pop
        the top route.
      - `MySlidePopupRoute` listens to focus only with `focusMove`, and only
        moves fields inside its own route.
    - `MyLoadingOverlay` is modal: while it shows, back and Escape do
      nothing, focus stays in the overlay, screen readers skip the content
      below and announce "Loading" (or `semanticsLabel`). Focus returns
      when it closes.
    - Dialogs built on `MyDialogScaffold` move above the keyboard, and the
      alert, input and image dialogs scroll when they don't fit.
    - Popovers, hover cards and dropdowns follow their target while the page
      scrolls, appear on their first frame, and keep clear of the keyboard
      and notches (so they may flip or clamp where they didn't before).
      `MyAnchor` positions by the target's bounding box.
    - `MyContextMenu` opens at the pointer when the overlay is offset, such as
      beside a sidebar. `MyGlobalAnchor.offset` is a screen position; pass
      `details.globalPosition`, not an overlay-local offset.
    - `MyGestureDetector` without tap callbacks no longer takes part in tap
      handling, so taps reach an ancestor `InkWell` / `GestureDetector`. On
      touch screens an `onHover`-only detector no longer gets hover from a
      tap.
    - `MyHoverCard` opens when its trigger gets keyboard focus and closes on
      blur. `MyPopover` gives focus back to its trigger as soon as it closes.
    - Toasts move above the keyboard, and toasts not owned by a
      `MyToastController` are released (and `onDisposed` fires) when their
      overlay goes away.
    - `MyRefreshTrigger` refreshes when you release past the threshold;
      pulling back below it before releasing cancels. Its physics apply only
      to the main scrollable, so nested lists keep the app's physics.
    - Long lists and big data:
      - `MyImage` decodes images at the size they're shown (times the device
        pixel ratio, never upscaled). Pass `cacheWidth` / `cacheHeight` when
        you need full resolution. Cached network images are an `Image` with a
        `CachedNetworkImageProvider`, so `semanticLabel`, `opacity`,
        `frameBuilder`, `repeat` and the other options now apply to them.
      - `MyTable` builds only the rows in view, including with pinned
        columns, which now honour `height` and `showHeader`, scroll together
        and fire `onScroll`. Its width comes from the parent, not the screen,
        and without `height` the body scrolls inside a bounded parent instead
        of overflowing. Cells get a tap detector only with `onCellTap`.
      - `MyTree` builds only visible rows; collapsed children aren't in the
        list. Rows keep their state and focus when rows above them change,
        and selecting or expanding no longer remounts them. In
        `recursiveSelection` mode a parent is selected exactly when all its
        children are, and `onSelectionChanged` can include ancestors.
      - The phone input's country list, image-viewer thumbnails and
        `MyIndexes(itemBuilder:)` build lazily; index-bar jumps land at once.
      - `MyTimeCounter` rebuilds and calls `onChange` once per displayed unit
        (once a second for `HH:mm:ss`), not every frame, and counts against
        the wall clock, so it stays right after the app is suspended.
      - Skeletons share one shimmer clock and their bands line up across a
        `MySkeletonScope` (or the screen); they're static with reduced
        motion.
      - At most 5 toasts show per position by default; older ones close.
        Pass `maxVisible: null` for no limit.
      - `MyAutoComplete` listens to the keyboard only while its suggestions
        are open. `MyMouseArea` calls `onEnter` / `onExit` only when the
        pointer crosses a region (and on leaving the surface), and its
        `cursor` works. `MyHoverBuilder` rebuilds only when hover changes.
    - `MySwiper` autoplay pauses while the swiper is offstage (`TickerMode`)
      or the app isn't in the foreground, and resumes afterwards unless
      `stopAutoplay()` was called. With reduced motion (`disableAnimations`
      or `accessibleNavigation`) it never autoplays, and page changes jump
      instead of animating. Slides are announced as "Slide 2 of 5"
      (`slideSemanticsLabel` changes the text). The arrows of
      `MySwiperArrowPagination` and `MySwiperControl` are labelled
      Previous / Next buttons with 48×48 tap areas, disabled at the ends when
      not looping, and `MySwiperControl` uses the theme's primary and muted
      colours instead of Material's.
    - `MyReorderableGridView` takes `scrollDirection:` (horizontal grids
      auto-scroll too), no longer encodes a PNG when a drag starts, and
      offers screen-reader actions (move to start / up / down / end) that
      call `onReorder`. The `screenshot` passed to
      `MyDragWidgetBuilder.builder` is only valid during the drag. Removing
      the dragged item cancels the drag without calling `onReorder`.
    - Right-to-left: every component now lays out from the reading start
      under `Directionality(rtl)` (or an RTL locale): leading content on the
      right, chevrons and arrows mirrored, drawers, popups, swipe cells,
      toasts and refresh triggers coming from the mirrored edge, sliders,
      rating bars, colour sliders and progress bars filling from the right,
      tree arrow keys swapped, and directional gradients no longer throw.
      OTP slots follow the reading direction (wrap `MyOtp` in
      `Directionality(textDirection: TextDirection.ltr)` to keep digits LTR).
      Clock faces, `mm:ss` readings, circular progress and the colour plane
      stay physical, as in Material. `MyAnchor.offset` / `MyAnchorAuto.offset`
      stay physical.
    - Slider thumb text comes from the value rather than the pixel position,
      `MyRangeSlider.onTap` maps over the real track, and a `MyProgress` with
      an outside label fills `value` of the track rather than of the whole
      row.
    - Accessibility:
      - Screen readers: controls report their role and state (buttons,
        checked / mixed, toggled, selected, expanded, headers, links,
        adjustable values for sliders, ratings, steppers, page indicators,
        the index bar, colour sliders and the duration dial). Icon-only
        controls are labelled, decorative icons are hidden, and composite
        widgets read as one node (badge counts merge into their child,
        chat bubbles read sender, time and text, calendar days read the
        full date). Swipe-cell actions, refresh, storyboard next / previous
        and tree expand / collapse are also custom semantics actions.
      - Announcements: form errors, toasts, loaders, skeletons, data-handler
        states, refresh and upload results are live regions or announced.
        Toasts don't time out while a screen reader is on, and storyboards
        don't auto-advance.
      - Keyboard: `MyButton`, `MyCheckbox`, `MySwitch`, select options and
        tappable cells take Space as well as Enter; radio groups, tabs,
        ratings, page indicators, the index bar, colour sliders and time
        pickers take arrow keys (mirrored in RTL), Home and End.
        `MyGestureDetector(focusable: true)` and `.clickable(focusable:)`
        make custom tappables keyboard buttons. Dialogs, drawers, popups and
        action sheets close on Escape and give focus back on close.
      - Tap targets: `MyButton`, `MySwitch`, the stepper buttons, select
        tags, tappable avatars, pagination, the back-top button, sidebar
        and navbar items, breadcrumb links and calendar navigation take at
        least 48×48 when `ThemeData.materialTapTargetSize` is `padded` (the
        default on Android, iOS and Fuchsia), so layouts around them can
        grow. Pass `tapTargetSize: MaterialTapTargetSize.shrinkWrap` to
        `MyButton` / `MySwitch` / `MyStepper` to keep the old size. A
        disabled `MyButton` keeps its margin and size.
      - Large text: fixed heights on buttons, cells, badges, the stepper
        field and action-sheet rows are now minimum heights.
      - Reduced motion (`disableAnimations`): looping and decorative
        animations stand still (shimmers, loaders, marquees, shake, bounce,
        border beam, ripple, hover tilt, number tickers, text kits), and
        transitions jump (dialogs, popups, collapse, tabs, progress,
        rating, dial hands). `MyRepeatedAnimationBuilder` pauses unless
        `respectReduceMotion: false`.
      - New optional `semanticLabel` / `semanticsLabel` parameters on most
        components, `MyColorPickerSemanticLabels`, `MyStepStatus`,
        `MySteps.stepSemanticsLabel` and `MySlidePopupRoute(dismissOnEscape:,
        semanticLabel:)`.
      - `MyCell` without `onTap` is no longer announced as a button, and the
        duration dial no longer shows 5 min as 4 min.
    - Layout and rendering fixes found by the golden and gallery tests:
      - `MyTabBar` defaults to its tallest tab's height (72 when a tab has
        both an icon and a label, so text-only tabs beside it are no longer
        squeezed) plus the divider, so tabs keep a 48 px tap target.
      - `MyButton` labels can wrap in a bounded button instead of
        overflowing; `MyTab` icon-and-text labels and sortable `MyTable`
        headers ellipsize.
      - `MyCheckbox` / `MyRadio` card heights are minimums, and the
        horizontal radio cards are rows of equal-width cards instead of a
        `GridView`. A `MyCheckbox` with a title is at least 48 px high on
        touch platforms, as are `MyMenuBar` triggers and a tappable
        `MyNoticeBar`. `MyFractionPagination`'s default size is a minimum.
      - Input placeholders, form labels and date-field labels use the theme
        font again (a doubled font-package prefix made them fall back).
      - Toast shadows follow the card's rounded corners, and `MyImage` with
        `maxZoom: double.infinity` no longer crashes.
      - An input in the error state draws a destructive-coloured border to
        match its label and message (`MyDecoration.errorBorder` still
        overrides it). `MySelect` placeholders are muted like `MyInput`'s.
        A disabled `MySelect` is faded as well as greyed, and a disabled
        `MyCell` fades its content, so both read as disabled on neutral
        colours.
      - `MyResult` and `MyProgress` status icons are Material Icons instead
        of Cupertino Icons, so apps no longer need a `cupertino_icons`
        dependency for them to show. nexa_ui's icons do need
        `uses-material-design: true` in the app's pubspec (Flutter's
        default).

The sections below are the history of `common_tools` itself.

## common_tools: migration to 0.1.0

1. Pin the `v0.1.0` Git tag.
2. Replace `package:common_tools/index.dart` and deep imports with a documented
   entrypoint such as `common_tools.dart`, `components/forms.dart`, or
   `extensions/string.dart`.
3. Install `MyUILayer` in `MaterialApp.builder`.
4. Pass a context below `MyUILayer` to toast and loading operations.
5. Replace public `XFile` usage with `MyPickedFile`.
6. Replace `url_launcher` configuration types with `MyLaunchMode`,
   `MyWebViewConfiguration`, and `MyBrowserConfiguration`.

Theme construction and Lucide icon APIs are unchanged.

### common_tools: unreleased color-scheme migration

`MyColorScheme` now requires these additional colors:

- `warning` and `warningForeground`
- `success` and `successForeground`

Base and accent colors can now be composed without changing the serialized
color-scheme contract:

- Use `MyColorScheme.fromParts(base: MyBaseColor.taupe)` for a base-only
  shadcn-style scheme.
- Use `MyColorScheme.fromParts(base: MyBaseColor.mauve,
  accent: MyAccentColor.blue)` to keep mauve surfaces with blue brand tokens.
- `MyColorScheme.toColorMap()` still emits 29 colors and no `sidebar*` keys.
- Replace `MyThemeSwitcher` and `MyColorSwitcher` usage with `MyThemePicker`.
  Store `ThemeMode`, `MyBaseColor`, and nullable `MyAccentColor` instead of a
  single scheme-name string when you want shadcn-style composition.
- Use `accentColor: null` for the picker default, which means “same as base”.
- `slate` and `gray` are not part of the base/accent picker path.

Overlapping built-in schemes now use current official shadcn token values
converted from OKLCH to Flutter sRGB:

- Existing serialized color maps remain structurally valid but may no longer
  match the package defaults exactly.
- Chart colors changed to official shadcn `chart-1` through `chart-5` values.
- `fromParts` keeps focus rings base-derived and applies the selected accent to
  primary and chart tokens.
