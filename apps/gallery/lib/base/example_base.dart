import 'package:material_ui/material_ui.dart';
import 'package:nexa_gallery/nexa_catalog.dart';

typedef PageBuilder = Widget Function(
  BuildContext context,
  ExamplePageModel model,
);

class ExamplePageModel {
  ExamplePageModel({
    required this.text,
    required this.name,
    this.apiVisible = false,
    this.showAction = false,
    this.isTodo = false,
    this.pageName,
    required this.pageBuilder,
  });

  final String text;
  final String name;
  String? codePath;
  String? spline;
  bool apiVisible;
  bool showAction;
  String? pageName;
  bool isTodo;
  final PageBuilder pageBuilder;

  ExamplePageModel copyWith({
    String? text,
    String? name,
    String? codePath,
    String? spline,
    bool? apiVisible,
    bool? showAction,
    bool? isTodo,
    String? pageName,
    PageBuilder? pageBuilder,
  }) {
    return ExamplePageModel(
        text: text ?? this.text,
        name: name ?? this.name,
        apiVisible: apiVisible ?? this.apiVisible,
        showAction: showAction ?? this.showAction,
        isTodo: isTodo ?? this.isTodo,
        pageName: pageName ?? this.pageName,
        pageBuilder: pageBuilder ?? this.pageBuilder,
      )
      ..codePath = codePath ?? this.codePath
      ..spline = spline ?? this.spline;
  }
}

class ExamplePageInheritedTheme extends InheritedWidget {
  final ExamplePageModel model;

  const ExamplePageInheritedTheme({
    required this.model,
    super.key,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant ExamplePageInheritedTheme oldWidget) {
    return model != oldWidget.model;
  }
}

class ScreenUtil {
  static bool isLargeScreen(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return width > height;
  }

  static bool isWebLargeScreen(BuildContext context) {
    return MyPlatform.isWeb && isLargeScreen(context);
  }
}
