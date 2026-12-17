import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../image/my_image.dart';
import '../link/my_link.dart';

/// The layout of a [MyFooter].
enum MyFooterType {
  /// Shows only [MyFooter.text].
  text,

  /// Shows [MyFooter.links] above [MyFooter.text].
  link,

  /// Shows the [MyFooter.logo].
  brand,
}

/// A small centered page footer showing text, links or a brand logo.
///
/// ```dart
/// const MyFooter(MyFooterType.text, text: 'Copyright 2025')
/// ```
class MyFooter extends StatelessWidget {
  /// Creates a [MyFooter] with the given layout [type].
  const MyFooter(
    this.type, {
    super.key,
    this.logo,
    this.text = '',
    this.links = const [],
    this.width,
    this.height,
    this.logoSemanticLabel,
  });

  /// The screen reader label of [logo], such as the brand name.
  ///
  /// When null the logo is treated as decorative and skipped.
  final String? logoSemanticLabel;

  /// The image source of the logo shown by [MyFooterType.brand].
  ///
  /// The text is shown when there is no logo.
  final String? logo;

  /// The layout of the footer.
  final MyFooterType type;

  /// The small muted text, such as a copyright line.
  final String text;

  /// The width of the logo image.
  final double? width;

  /// The height of the logo image.
  final double? height;

  /// The links shown by [MyFooterType.link], separated by vertical dividers.
  ///
  /// The text is shown instead when the list is empty.
  final List<MyLink> links;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case MyFooterType.text:
        return Container(
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [_renderText(context)],
          ),
        );
      case MyFooterType.link:
        return Container(
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (links.isNotEmpty)
                _renderLinks(context)
              else
                _renderText(context),
            ],
          ),
        );
      case MyFooterType.brand:
        return Container(
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (logo != null) _renderLogo() else _renderText(context),
            ],
          ),
        );
    }
  }

  Widget _renderLogo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: MyImage(
            source: logo,
            type: MyImageType.fitWidth,
            width: width,
            height: height,
            semanticLabel: logoSemanticLabel,
            excludeFromSemantics: logoSemanticLabel == null,
          ),
        ),
      ],
    );
  }

  Widget _renderLinks(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: List.generate(links.length, (index) {
              final link = links[index];
              return Container(
                decoration: index < (links.length - 1)
                    ? BoxDecoration(
                        // The separator trails each link, so it sits on
                        // the left of the link in right-to-left layouts.
                        border: BorderDirectional(
                          end: BorderSide(color: context.colorScheme.border),
                        ),
                      )
                    : null,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                // Footer links navigate, so they are announced as links.
                child: Semantics(link: true, child: link),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Flexible(child: _renderText(context))],
          ),
        ),
      ],
    );
  }

  Widget _renderText(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 12,
        color: context.colorScheme.mutedForeground,
      ),
    );
  }
}
