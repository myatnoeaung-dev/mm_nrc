import 'package:flutter/widgets.dart';

import '../../core/mm_nrc_locale.dart';
import '../../core/mm_nrc_normalizer.dart';
import '../../core/mm_nrc_parser.dart';
import '../../model/state.dart';
import '../../model/township.dart';
import '../../model/type.dart';
import '../theme/mm_nrc_style.dart';
import '../theme/mm_nrc_theme.dart';

/// Labels, messages and data names shown by NRC widgets.
///
/// Built-in: [MmNrcEnglishLocalizations] and [MmNrcMyanmarLocalizations].
///
/// To change some labels, subclass a built-in one and pass it to a widget's
/// `localizations` parameter. To add a language, subclass this class and
/// register a [LocalizationsDelegate] for it in your app; it is used when
/// no [MmNrcLocale] is set explicitly. See [of].
abstract class MmNrcLocalizations {
  /// Const constructor for subclasses.
  const MmNrcLocalizations();

  /// The built-in localizations for [locale].
  static MmNrcLocalizations forLocale(MmNrcLocale locale) => switch (locale) {
    MmNrcLocale.myanmar => const MmNrcMyanmarLocalizations(),
    MmNrcLocale.english => const MmNrcEnglishLocalizations(),
  };

  /// The localizations to use at [context].
  ///
  /// In order of precedence:
  /// 1. Built-in localizations for [locale], if given (a widget's `locale`).
  /// 2. Built-in localizations for the locale set on [MmNrcTheme] or the
  ///    `MmNrcThemeData` theme extension.
  /// 3. Localizations from an app-registered delegate for
  ///    `MmNrcLocalizations`.
  /// 4. Built-in localizations for the app locale (`my` gives Myanmar,
  ///    anything else English).
  static MmNrcLocalizations of(BuildContext context, [MmNrcLocale? locale]) {
    final explicit = locale ?? MmNrcTheme.of(context).locale;
    if (explicit != null) return forLocale(explicit);
    final registered = Localizations.of<MmNrcLocalizations>(
      context,
      MmNrcLocalizations,
    );
    return registered ?? forLocale(MmNrcStyle.of(context).locale);
  }

  /// The script used for digits and data names.
  MmNrcLocale get locale;

  /// Label for the whole NRC field.
  String get nrcLabel;

  /// Label for the state or region selector.
  String get stateLabel;

  /// Label for the township selector.
  String get townshipLabel;

  /// Label for the NRC type selector.
  String get typeLabel;

  /// Label for the registration number input.
  String get numberLabel;

  /// Hint for the registration number input.
  String get numberHint;

  /// Placeholder for search fields.
  String get searchHint;

  /// Shown when a search or list has no items.
  String get noResults;

  /// Shown in the township selector before a state is chosen.
  String get selectStateFirst;

  /// Tooltip for clear buttons.
  String get clearTooltip;

  /// Tooltip for copy buttons.
  String get copyTooltip;

  /// Shown briefly after copying.
  String get copiedMessage;

  /// Title of the NRC picker.
  String get pickerTitle;

  /// Confirm button.
  String get doneLabel;

  /// Cancel button.
  String get cancelLabel;

  /// Message for a validation [error].
  String validationMessage(MmNrcValidationError error);

  /// Converts ASCII digits in [value] to this locale's digits.
  String digits(String value) => locale == MmNrcLocale.myanmar
      ? MmNrcNormalizer.toMyanmarDigits(value)
      : MmNrcNormalizer.toEnglishDigits(value);

  /// NRC number of [state] in this locale's digits, for example `12`.
  String stateNumber(StateDivision state) => digits(state.number.en);

  /// Display name of [state].
  String stateName(StateDivision state);

  /// Township short code as written in an NRC, for example `LAMANA`.
  String townshipShort(Township township);

  /// Display name of [township].
  String townshipName(Township township);

  /// NRC type as written in an NRC, for example `N` or `နိုင်`.
  String typeName(Types type);
}

/// English labels and Latin data names.
class MmNrcEnglishLocalizations extends MmNrcLocalizations {
  /// Creates English localizations.
  const MmNrcEnglishLocalizations();

  @override
  MmNrcLocale get locale => MmNrcLocale.english;
  @override
  String get nrcLabel => 'NRC';
  @override
  String get stateLabel => 'State/Region';
  @override
  String get townshipLabel => 'Township';
  @override
  String get typeLabel => 'Type';
  @override
  String get numberLabel => 'Number';
  @override
  String get numberHint => '123456';
  @override
  String get searchHint => 'Search';
  @override
  String get noResults => 'No results';
  @override
  String get selectStateFirst => 'Select a state/region first';
  @override
  String get clearTooltip => 'Clear';
  @override
  String get copyTooltip => 'Copy';
  @override
  String get copiedMessage => 'Copied';
  @override
  String get pickerTitle => 'Select NRC';
  @override
  String get doneLabel => 'Done';
  @override
  String get cancelLabel => 'Cancel';

  @override
  String validationMessage(MmNrcValidationError error) => switch (error) {
    MmNrcValidationError.empty => 'Please enter an NRC',
    MmNrcValidationError.invalidFormat => 'Invalid NRC format',
    MmNrcValidationError.unknownState => 'Select a state/region',
    MmNrcValidationError.unknownTownship => 'Select a township',
    MmNrcValidationError.unknownType => 'Select an NRC type',
    MmNrcValidationError.invalidNumber =>
      'NRC number must be ${MmNrcParser.numberLength} digits',
  };

  @override
  String stateName(StateDivision state) => _titleCase(state.name.en);
  @override
  String townshipShort(Township township) => township.short.en;
  @override
  String townshipName(Township township) => _titleCase(township.name.en);
  @override
  String typeName(Types type) => type.name.en;

  static String _titleCase(String value) => value
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

/// Myanmar labels and data names.
class MmNrcMyanmarLocalizations extends MmNrcLocalizations {
  /// Creates Myanmar localizations.
  const MmNrcMyanmarLocalizations();

  @override
  MmNrcLocale get locale => MmNrcLocale.myanmar;
  @override
  String get nrcLabel => 'မှတ်ပုံတင်အမှတ်';
  @override
  String get stateLabel => 'ပြည်နယ်/တိုင်း';
  @override
  String get townshipLabel => 'မြို့နယ်';
  @override
  String get typeLabel => 'အမျိုးအစား';
  @override
  String get numberLabel => 'နံပါတ်';
  @override
  String get numberHint => '၁၂၃၄၅၆';
  @override
  String get searchHint => 'ရှာရန်';
  @override
  String get noResults => 'ရလဒ် မရှိပါ';
  @override
  String get selectStateFirst => 'ပြည်နယ်/တိုင်း အရင်ရွေးပါ';
  @override
  String get clearTooltip => 'ဖျက်ရန်';
  @override
  String get copyTooltip => 'ကူးယူရန်';
  @override
  String get copiedMessage => 'ကူးယူပြီးပါပြီ';
  @override
  String get pickerTitle => 'မှတ်ပုံတင်အမှတ် ရွေးချယ်ပါ';
  @override
  String get doneLabel => 'ပြီးပါပြီ';
  @override
  String get cancelLabel => 'မလုပ်တော့ပါ';

  @override
  String validationMessage(MmNrcValidationError error) => switch (error) {
    MmNrcValidationError.empty => 'မှတ်ပုံတင်အမှတ် ထည့်ပါ',
    MmNrcValidationError.invalidFormat => 'မှတ်ပုံတင်အမှတ် ပုံစံ မှားနေပါသည်',
    MmNrcValidationError.unknownState => 'ပြည်နယ်/တိုင်း ရွေးပါ',
    MmNrcValidationError.unknownTownship => 'မြို့နယ် ရွေးပါ',
    MmNrcValidationError.unknownType => 'အမျိုးအစား ရွေးပါ',
    MmNrcValidationError.invalidNumber =>
      'နံပါတ်သည် ဂဏန်း ${digits('${MmNrcParser.numberLength}')} လုံး ဖြစ်ရပါမည်',
  };

  @override
  String stateName(StateDivision state) => state.name.mm;
  @override
  String townshipShort(Township township) => township.short.mm;
  @override
  String townshipName(Township township) => township.name.mm;
  @override
  String typeName(Types type) => type.name.mm;
}
