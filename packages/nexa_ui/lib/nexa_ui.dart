/// Sixty-plus production Flutter components (forms, pickers, dialogs,
/// navigation, data display) and app-root overlays for the nexa design
/// system.
///
/// Wrap your app in [MyUILayer] to install the theme, overlays and, through
/// its `platform` argument, the [MyPlatformDelegate] that link and upload
/// components use. Import a narrower library, such as
/// `package:nexa_ui/components/forms.dart`, when you only need one area.
///
/// Part of the [nexa](https://github.com/Lucifer1091/nexa) package family.
library;

import 'src/themes/my_ui_layer.dart';
import 'src/widgets/common/my_platform_scope.dart';

export 'components.dart';
export 'components/actions.dart';
export 'components/data_display.dart';
export 'components/feedback.dart';
export 'components/forms.dart';
export 'components/media.dart';
export 'components/navigation.dart';
export 'extensions/context.dart';
export 'extensions/date.dart';
export 'extensions/iterable.dart';
export 'extensions/widget.dart';
export 'files.dart';
export 'layout.dart';
export 'theme.dart';
export 'utilities.dart';
