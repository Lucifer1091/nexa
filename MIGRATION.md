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
| `extensions/date.dart`, `extensions/iterable.dart` | `package:nexa_core/date.dart` / `iterable.dart`; the Flutter parts (`TimeOfDay`, `DateTimeRange`, `toWidgetList`) are in `package:nexa_ui/extensions/<same name>` |
| `extensions/duration.dart`, `map.dart`, `number.dart`, `string.dart` | `package:nexa_core/<same name>` |
| `localization.dart` | `package:nexa_theme/localization.dart` |
| `network.dart` | `package:nexa_network/nexa_network.dart` |
| `services.dart` | `package:nexa_services/nexa_services.dart`; `IPAddressService` and `JwtDecoder` are in `nexa_network` |
| URL launcher (`UrlLauncher`, `MyLaunchMode`, ...) | `package:nexa_services/url_launcher.dart` |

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
  `platform: const PlatformServices()` (from `nexa_services`). Without it,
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
- **`Map.printDebug`** logs through the nexa logger, in debug builds only.
- **`Biometric.authenticate` returns a `BiometricResult`** instead of `bool`:
  `BiometricSuccess`, `BiometricCancelled`, `BiometricNotEnrolled`,
  `BiometricLockedOut(permanent:)`, `BiometricUnavailable` or
  `BiometricFailed(error)`. Use `result.isSuccess` for the old behaviour, or
  `switch` over it. The `message` parameter is now `reason`; pass `context:`
  to take the prompt from `MyTranslations.biometricReason`.
- **`NetworkClient.clearCache()`** is new; custom `NetworkClient`
  implementations must add it. Set `NetworkConfig.cacheScope` (for example
  `() => session.userId`) so cached responses are never shared between users,
  or call `clearCache()` on sign-out.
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
- **`Guid.uuid()`** returns a real RFC 4122 version 4 UUID
  (`f47ac10b-58cc-4372-a567-0e02b2c3d479`) and no longer takes a length. For
  the old random letters-and-digits string use `Guid.randomId([length])`. All
  IDs now come from `Random.secure()`.
- **`logger`** no longer uses `package:logger` (it imported `dart:io`,
  which made every nexa package incompatible with Wasm). It has the same
  methods and still prints in debug builds only, but as one plain line
  (`[nexa] INFO message`) instead of a boxed `PrettyPrinter` block; the
  stack is printed only for `showDetails: true` or a given `stackTrace`. Apps
  that relied on nexa for `package:logger` must depend on it themselves.
- **Behaviour fixes you may notice** (each was a bug against the docs):
  - `DateTime.isNight` ends at 04:59, not 05:59. `isSameDate`, `isToday`
    and the month-boundary checks no longer slip a day near midnight outside
    UTC. `isSameWeek` also compares the year.
  - `CancelableRetry.maxAttempts` counts the first call (the default of 8
    used to allow 9 calls). A request that throws no longer leaves it stuck
    "running".
  - `runWithTimeout` now throws `TimeoutException` when the task is slow.
  - `String?.leftTrim` / `rightTrim` return `''` for blank input (null only
    for null). File-type checks such as `isPdf` ignore case.
  - `Iterable.joinToString` follows Kotlin: prefix and postfix wrap the whole
    result, and truncation is `1, 2, ...`.
  - `MemoryCacheStore.read` returns expired entries; the client drops them
    unless `CachePolicy.allowStale` is set (stale entries used to be
    unreachable). Custom `CacheStore`s should do the same.
  - The `decimal`, `decimalWithDp` and `signNumber` input formatters reject
    only the invalid keystroke instead of clearing the field.
  - Tapping the mask of a `MySlidePopupRoute` (action sheets, drawers,
    popups) closes it immediately and calls `barrierClick`; it used to wait
    for the double-tap timeout, or never call it.
  - `MyIndexes` no longer disposes a `scrollController` you pass in.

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
