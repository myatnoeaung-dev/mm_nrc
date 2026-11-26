/// Adaptive Flutter widgets for Myanmar NRC input and display.
///
/// Re-exports the core library (`package:mm_nrc/mm_nrc.dart`), so one
/// import gives both the widgets and the NRC utilities.
///
/// Widgets render Material 3 or Cupertino according to [MmNrcPlatform],
/// and inherit colors, text styles and shapes from the app theme. Customize
/// them app-wide with [MmNrcTheme] or a `ThemeData` extension
/// ([MmNrcThemeData]), or per widget.
library;

export 'mm_nrc.dart';
export 'src/ui/theme/mm_nrc_label_placement.dart';
export 'src/ui/theme/mm_nrc_platform.dart';
export 'src/ui/theme/mm_nrc_style.dart';
export 'src/ui/theme/mm_nrc_theme.dart';
export 'src/ui/theme/mm_nrc_theme_data.dart';
export 'src/ui/localization/mm_nrc_localizations.dart';
export 'src/ui/widgets/mm_nrc_card.dart';
export 'src/ui/widgets/mm_nrc_controller.dart';
export 'src/ui/widgets/mm_nrc_decoration.dart';
export 'src/ui/widgets/mm_nrc_display.dart';
export 'src/ui/widgets/mm_nrc_dropdown.dart';
export 'src/ui/widgets/mm_nrc_form_field.dart';
export 'src/ui/widgets/mm_nrc_input.dart';
export 'src/ui/widgets/mm_nrc_picker.dart';
