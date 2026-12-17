import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../image/my_image.dart';
import '../text/a11y_tappable.dart';
import '../text/my_text.dart';

/// The size preset of a [MyAvatar].
enum MyAvatarSize {
  /// A 64 logical pixel avatar.
  large,

  /// A 48 logical pixel avatar.
  medium,

  /// A 40 logical pixel avatar.
  small,
}

/// What a [MyAvatar] displays.
enum MyAvatarType {
  /// A single icon on a tinted background.
  icon,

  /// A single image.
  normal,

  /// Text initials on a solid background.
  initials,

  /// A stack of overlapping images ending with an info bubble.
  display,

  /// A stack of overlapping images ending with an add button.
  operation,
}

/// The outline of a [MyAvatar].
enum MyAvatarShape {
  /// A circular avatar.
  circle,

  /// A rounded-square avatar.
  square,
}

/// A user avatar that shows an image, an icon, initials or a stack of avatars.
///
/// [type] selects what is shown, [size] and [shape] its dimensions and outline.
/// The [MyAvatarType.display] and [MyAvatarType.operation] types render
/// [avatars]
/// as overlapping circles; the first ends with an info bubble ([infoWidget] or
/// [infoText]), the second with an add button.
///
/// ```dart
/// MyAvatar(
///   type: MyAvatarType.initials,
///   initials: 'AB',
///   size: MyAvatarSize.large,
///   onTap: () {},
/// )
/// ```
class MyAvatar extends StatelessWidget {
  /// Creates an avatar of the given [type].
  const MyAvatar({
    super.key,
    this.size = MyAvatarSize.medium,
    this.type = MyAvatarType.normal,
    this.shape = MyAvatarShape.circle,
    this.direction = Axis.horizontal,
    this.initials,
    this.textColor,
    this.style,
    this.radius,
    this.icon,
    this.avatar,
    this.placeholder,
    this.avatars,
    this.avatarSize,
    this.infoText,
    this.onTap,
    this.infoWidget,
    this.infoBorder = 2,
    this.backgroundColor,
    this.fit,
    this.distance,
    this.semanticLabel,
    this.addSemanticLabel,
  });

  /// The label read by screen readers.
  ///
  /// For a single avatar it names the person or account (for example
  /// "Jane Doe"); [MyAvatarType.initials] falls back to [initials], and an
  /// unlabelled [MyAvatarType.icon] or [MyAvatarType.normal] avatar is
  /// treated as decorative (excluded from semantics) unless it is tappable,
  /// in which case it reads "Avatar".
  ///
  /// For [MyAvatarType.display] and [MyAvatarType.operation] it summarises
  /// the stack, which is read as one node; it defaults to
  /// "3 avatars, +5 more" built from the number of [avatars] and [infoText].
  final String? semanticLabel;

  /// The label of the add button of [MyAvatarType.operation]; defaults to
  /// "Add".
  final String? addSemanticLabel;

  /// The image source (and fallback) of [MyAvatarType.normal].
  ///
  /// The [avatar] is shown when set, otherwise the [placeholder].
  final Object? avatar, placeholder;

  /// The size preset, ignored when [avatarSize] is set.
  final MyAvatarSize size;

  /// What the avatar displays.
  final MyAvatarType type;

  /// The outline of the avatar and of the images inside it.
  final MyAvatarShape shape;

  /// The axis along which stacked avatars overlap.
  ///
  /// Only used by [MyAvatarType.display] and [MyAvatarType.operation].
  final Axis direction;

  /// The text shown by [MyAvatarType.initials].
  final String? initials;

  /// The color of the initials.
  ///
  /// Ignored when [style] is set.
  final Color? textColor;

  /// The text style of the initials and of [infoText].
  ///
  /// When null a title style matching [size] is used.
  final TextStyle? style;

  /// The corner radius of the avatar.
  ///
  /// Defaults to half the avatar's size for [MyAvatarShape.circle] and 8 for
  /// [MyAvatarShape.square].
  final double? radius;

  /// The width and height of one avatar, overriding [size].
  final double? avatarSize;

  /// The icon shown by [MyAvatarType.icon] (a user icon by default) and by the
  /// add button of [MyAvatarType.operation] (a user-plus icon by default).
  final IconData? icon;

  /// The image sources of the stacked avatars.
  ///
  /// Used by [MyAvatarType.display] and [MyAvatarType.operation]; nothing is
  /// shown when empty.
  final List<Object>? avatars;

  /// How far adjacent stacked avatars overlap.
  ///
  /// Defaults to 10, 8 and 6 for the large, medium and small sizes.
  final double? distance;

  /// The width of the border drawn around each stacked avatar.
  final double infoBorder;

  /// The widget shown in the last bubble of [MyAvatarType.display].
  ///
  /// Takes precedence over [infoText].
  final Widget? infoWidget;

  /// The text shown in the last bubble of [MyAvatarType.display].
  final String? infoText;

  /// Called when the avatar is tapped.
  ///
  /// For [MyAvatarType.operation] only the add button is tappable; it is not
  /// used by [MyAvatarType.display].
  final VoidCallback? onTap;

  /// The background color of [MyAvatarType.icon], [MyAvatarType.normal] and
  /// [MyAvatarType.initials] avatars.
  final Color? backgroundColor;

  /// How the images of stacked avatars are inscribed; defaults to
  /// [BoxFit.cover].
  final BoxFit? fit;

  double _getAvatarWidth() {
    return avatarSize ??
        switch (size) {
          MyAvatarSize.large => 64,
          MyAvatarSize.medium => 48,
          MyAvatarSize.small => 40,
        };
  }

  TextStyle? _getTextStyle(BuildContext context, {Color? color}) {
    return style ??
        switch (size) {
          MyAvatarSize.large => context.textTheme.titleLarge,
          MyAvatarSize.medium => context.textTheme.titleMedium,
          MyAvatarSize.small => context.textTheme.titleSmall,
        }.copyWith(
          color: color ?? textColor ?? context.colorScheme.primaryForeground,
        );
  }

  double _getIconWidth() {
    return switch (size) {
      MyAvatarSize.large => 32,
      MyAvatarSize.medium => 24,
      MyAvatarSize.small => 20,
    };
  }

  double _getAvatarRadius(BuildContext context) {
    return radius ??
        switch (shape) {
          MyAvatarShape.circle => _getAvatarWidth() / 2,
          MyAvatarShape.square => 8,
        };
  }

  static const Map<MyAvatarShape, MyImageType> _imageTypeMap = {
    MyAvatarShape.square: MyImageType.squircle,
    MyAvatarShape.circle: MyImageType.circle,
  };

  /// The default summary of a stacked avatar, such as "3 avatars, +5 more".
  String _stackLabel() {
    final count = avatars?.length ?? 0;
    final base = '$count ${count == 1 ? 'avatar' : 'avatars'}';
    if (type == MyAvatarType.display &&
        infoWidget == null &&
        (infoText?.isNotEmpty ?? false)) {
      return '$base, $infoText more';
    }
    return base;
  }

  /// Wraps a single avatar: a labelled, focusable button when [onTap] is
  /// set, otherwise a labelled image (or nothing when it has no label).
  Widget _single(BuildContext context, Widget avatar, String? label) {
    if (onTap != null) {
      return A11yTappable(
        onTap: onTap,
        label: label ?? 'Avatar',
        excludeChildSemantics: true,
        borderRadius: BorderRadius.circular(_getAvatarRadius(context)),
        child: avatar,
      );
    }
    if (label == null || label.isEmpty) return ExcludeSemantics(child: avatar);
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: avatar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = context.colorScheme.primary.withValues(alpha: 0.15);
    switch (type) {
      case MyAvatarType.icon:
        return _single(
          context,
          Container(
            width: _getAvatarWidth(),
            height: _getAvatarWidth(),
            decoration: BoxDecoration(
              color: backgroundColor ?? bgColor,
              borderRadius: BorderRadius.circular(_getAvatarRadius(context)),
            ),
            child: Center(
              child: Icon(
                icon ?? LucideIcons.user,
                size: _getIconWidth(),
                color: context.colorScheme.primary,
              ),
            ),
          ),
          semanticLabel,
        );
      case MyAvatarType.normal:
        return _single(
          context,
          Container(
            width: _getAvatarWidth(),
            height: _getAvatarWidth(),
            decoration: BoxDecoration(
              color: backgroundColor ?? bgColor,
              borderRadius: BorderRadius.circular(_getAvatarRadius(context)),
            ),
            child: MyImage(
              source: avatar ?? placeholder,
              type: _imageTypeMap[shape] ?? MyImageType.squircle,
              excludeFromSemantics: true,
            ),
          ),
          semanticLabel,
        );
      case MyAvatarType.initials:
        return _single(
          context,
          Container(
            width: _getAvatarWidth(),
            height: _getAvatarWidth(),
            decoration: BoxDecoration(
              color: backgroundColor ?? context.colorScheme.primary,
              borderRadius: BorderRadius.circular(_getAvatarRadius(context)),
            ),
            child: Center(
              child: MyText(
                initials,
                textAlign: TextAlign.center,
                style: _getTextStyle(context),
              ),
            ),
          ),
          semanticLabel ?? initials,
        );
      case MyAvatarType.display:
        return _buildDisplayAvatar(context);
      case MyAvatarType.operation:
        return _buildOperationAvatar(context);
    }
  }

  double _getDisplayPadding() {
    return distance ??
        switch (size) {
          MyAvatarSize.large => 10,
          MyAvatarSize.medium => 8,
          MyAvatarSize.small => 6,
        };
  }

  Widget _buildOperationAvatar(BuildContext context) {
    final bgColor = context.colorScheme.primary.withValues(alpha: 0.15);

    if (avatars.isBlank) return const SizedBox.shrink();

    final list = <Widget>[];
    var length = 0;

    if (avatars != null) {
      length = avatars!.length;
      for (var i = 0; i < avatars!.length + 1; i++) {
        final offset = (_getAvatarWidth() - _getDisplayPadding()) * i;
        list.add(
          _buildOperationAvatarItem(
            context,
            bgColor,
            i,
            offset,
            isHorizontal: direction != Axis.vertical,
          ),
        );
      }
    }

    return Semantics(
      container: true,
      label: semanticLabel ?? _stackLabel(),
      child: _stackBox(length, list),
    );
  }

  Widget _stackBox(int length, List<Widget> list) {
    final extent =
        _getAvatarWidth() * (length + 1) - length * _getDisplayPadding();
    return SizedBox(
      width: direction == Axis.vertical ? _getAvatarWidth() : extent,
      height: direction == Axis.vertical ? extent : _getAvatarWidth(),
      child: Stack(children: list),
    );
  }

  Widget _buildOperationAvatarItem(
    BuildContext context,
    Color bgColor,
    int index,
    double offset, {
    required bool isHorizontal,
  }) {
    final isLast = index == avatars!.length;

    Widget buildAvatarContent() {
      if (isLast) {
        // Stays its visual size: growing it would shift it off the stack.
        return A11yTappable(
          onTap: onTap,
          label: addSemanticLabel ?? 'Add',
          excludeChildSemantics: true,
          minTapTarget: false,
          shape: BoxShape.circle,
          child: Container(
            width: _getAvatarWidth(),
            height: _getAvatarWidth(),
            clipBehavior: Clip.hardEdge,
            decoration: ShapeDecoration(
              color: bgColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  _getAvatarWidth() - _getDisplayPadding(),
                ),
                side: BorderSide(
                  color: context.colorScheme.background,
                  width: infoBorder,
                ),
              ),
            ),
            child: Center(
              child: Icon(
                icon ?? LucideIcons.userPlus,
                size: _getIconWidth(),
                color: context.colorScheme.primary,
              ),
            ),
          ),
        );
      }

      return Container(
        width: _getAvatarWidth(),
        height: _getAvatarWidth(),
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              _getAvatarWidth() - _getDisplayPadding(),
            ),
            side: BorderSide(
              color: context.colorScheme.background,
              width: infoBorder,
            ),
          ),
        ),
        child: MyImage(
          source: avatars![index],
          fit: fit ?? BoxFit.cover,
          type: _imageTypeMap[shape] ?? MyImageType.squircle,
          excludeFromSemantics: true,
        ),
      );
    }

    final positioning = isHorizontal
        ? PositionedDirectional(start: offset, child: buildAvatarContent())
        : Positioned(top: offset, child: buildAvatarContent());

    return positioning;
  }

  Widget _buildDisplayAvatar(BuildContext context) {
    final bgColor = context.colorScheme.primary.withValues(alpha: 0.15);

    if (avatars.isBlank) return const SizedBox.shrink();

    final list = <Widget>[];
    var length = 0;

    if (avatars != null) {
      length = avatars!.length;
      for (var i = avatars!.length; i >= 0; i--) {
        final offset = (_getAvatarWidth() - _getDisplayPadding()) * i;
        list.add(
          _buildDisplayAvatarItem(
            context,
            bgColor,
            i,
            offset,
            isHorizontal: direction != Axis.vertical,
          ),
        );
      }
    }

    return Semantics(
      container: true,
      label: semanticLabel ?? _stackLabel(),
      excludeSemantics: true,
      child: _stackBox(length, list),
    );
  }

  Widget _buildDisplayAvatarItem(
    BuildContext context,
    Color bgColor,
    int index,
    double offset, {
    required bool isHorizontal,
  }) {
    final isLast = index == avatars!.length;

    Widget buildContent() {
      if (isLast) {
        return Container(
          width: _getAvatarWidth(),
          height: _getAvatarWidth(),
          clipBehavior: Clip.hardEdge,
          decoration: ShapeDecoration(
            color: bgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                _getAvatarWidth() - _getDisplayPadding(),
              ),
              side: BorderSide(
                color: context.colorScheme.background,
                width: infoBorder,
              ),
            ),
          ),
          child:
              infoWidget ??
              Center(
                child: MyText(
                  infoText,
                  textAlign: TextAlign.center,
                  style: _getTextStyle(
                    context,
                    color: context.colorScheme.primary,
                  ),
                ),
              ),
        );
      }

      return Container(
        width: _getAvatarWidth(),
        height: _getAvatarWidth(),
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              _getAvatarWidth() - _getDisplayPadding(),
            ),
            side: BorderSide(
              color: context.colorScheme.background,
              width: infoBorder,
            ),
          ),
        ),
        child: MyImage(
          source: avatars![index],
          fit: fit ?? BoxFit.cover,
          type: _imageTypeMap[shape] ?? MyImageType.squircle,
        ),
      );
    }

    final positioning = isHorizontal
        ? PositionedDirectional(start: offset, child: buildContent())
        : Positioned(top: offset, child: buildContent());

    return positioning;
  }
}
