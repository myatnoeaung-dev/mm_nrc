import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mm_nrc/mm_nrc_ui.dart';

/// A third language supplied by the app through a delegate.
class _Shan extends MmNrcEnglishLocalizations {
  const _Shan();
  @override
  String get townshipLabel => 'Township (Shan)';
}

class _ShanDelegate extends LocalizationsDelegate<MmNrcLocalizations> {
  const _ShanDelegate();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'shn';
  @override
  Future<MmNrcLocalizations> load(Locale locale) =>
      SynchronousFuture(const _Shan());
  @override
  bool shouldReload(_ShanDelegate old) => false;
}

void main() {
  test('every validation error has a message in both languages', () {
    for (final l10n in [
      MmNrcLocalizations.forLocale(MmNrcLocale.english),
      MmNrcLocalizations.forLocale(MmNrcLocale.myanmar),
    ]) {
      final messages = MmNrcValidationError.values.map(l10n.validationMessage);
      expect(messages.toSet(), hasLength(MmNrcValidationError.values.length));
    }
  });

  test('names and digits follow the locale', () {
    final nrc = MmNrcValue.parse('12/LAMANA(N)123456');
    const en = MmNrcEnglishLocalizations();
    const mm = MmNrcMyanmarLocalizations();
    expect(en.stateName(nrc.state), 'Yangon');
    expect(en.townshipName(nrc.township), 'Hlaing');
    expect(mm.townshipName(nrc.township), 'လှိုင်');
    expect(en.digits('12'), '12');
    expect(mm.digits('12'), '၁၂');
    expect(
      mm.validationMessage(MmNrcValidationError.invalidNumber),
      contains('၆'),
    );
  });

  Future<MmNrcLocalizations> resolve(
    WidgetTester tester, {
    MmNrcLocale? widgetLocale,
    MmNrcLocale? themeLocale,
  }) async {
    late MmNrcLocalizations result;
    // A bare Localizations widget: MaterialApp would require Material and
    // Cupertino localizations for the made-up `shn` locale.
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Localizations(
          locale: const Locale('shn'),
          delegates: const [
            _ShanDelegate(),
            DefaultWidgetsLocalizations.delegate,
          ],
          child: MmNrcTheme(
            locale: themeLocale,
            child: Builder(
              builder: (context) {
                result = MmNrcLocalizations.of(context, widgetLocale);
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    return result;
  }

  testWidgets('app delegate is used when no locale is set', (tester) async {
    expect(await resolve(tester), isA<_Shan>());
  });

  testWidgets('MmNrcTheme locale wins over the delegate', (tester) async {
    expect(
      await resolve(tester, themeLocale: MmNrcLocale.myanmar),
      isA<MmNrcMyanmarLocalizations>(),
    );
  });

  testWidgets('widget locale wins over everything', (tester) async {
    final l10n = await resolve(
      tester,
      themeLocale: MmNrcLocale.myanmar,
      widgetLocale: MmNrcLocale.english,
    );
    expect(l10n, isA<MmNrcEnglishLocalizations>());
    expect(l10n, isNot(isA<_Shan>()));
  });
}
