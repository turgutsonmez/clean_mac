import 'package:bloc_test/bloc_test.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/l10n/locale_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocaleCubit', () {
    late LocaleCubit cubit;

    setUp(() {
      // Reset to default locale before each test
      AppLocalizations.setLocale(AppLocale.tr);
      cubit = LocaleCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state is AppLocale.tr', () {
      expect(cubit.state, AppLocale.tr);
    });

    blocTest<LocaleCubit, AppLocale>(
      'toggleLocale should switch from tr to en',
      build: () => LocaleCubit(),
      act: (cubit) => cubit.toggleLocale(),
      expect: () => [AppLocale.en],
      verify: (_) {
        expect(AppLocalizations.current, AppLocale.en);
      },
    );

    blocTest<LocaleCubit, AppLocale>(
      'toggleLocale twice should switch back to tr',
      build: () => LocaleCubit(),
      act: (cubit) {
        cubit.toggleLocale();
        cubit.toggleLocale();
      },
      expect: () => [AppLocale.en, AppLocale.tr],
      verify: (_) {
        expect(AppLocalizations.current, AppLocale.tr);
      },
    );

    blocTest<LocaleCubit, AppLocale>(
      'setLocale to en should emit en',
      build: () => LocaleCubit(),
      act: (cubit) => cubit.setLocale(AppLocale.en),
      expect: () => [AppLocale.en],
      verify: (_) {
        expect(AppLocalizations.current, AppLocale.en);
      },
    );

    blocTest<LocaleCubit, AppLocale>(
      'setLocale to tr should emit tr',
      build: () {
        // Start from en so we can observe the tr emission
        AppLocalizations.setLocale(AppLocale.en);
        final c = LocaleCubit();
        c.setLocale(AppLocale.en);
        return c;
      },
      act: (cubit) => cubit.setLocale(AppLocale.tr),
      expect: () => [AppLocale.tr],
      verify: (_) {
        expect(AppLocalizations.current, AppLocale.tr);
      },
    );

    blocTest<LocaleCubit, AppLocale>(
      'setLocale should update AppLocalizations.current',
      build: () => LocaleCubit(),
      act: (cubit) => cubit.setLocale(AppLocale.en),
      verify: (_) {
        expect(AppLocalizations.current, AppLocale.en);
      },
    );

    blocTest<LocaleCubit, AppLocale>(
      'toggleLocale should also update AppLocalizations.current',
      build: () => LocaleCubit(),
      act: (cubit) => cubit.toggleLocale(),
      verify: (_) {
        expect(AppLocalizations.current, AppLocale.en);
      },
    );
  });
}
