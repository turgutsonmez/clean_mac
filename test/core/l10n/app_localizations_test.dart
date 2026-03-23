import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLocalizations', () {
    setUp(() {
      // Reset to default locale before each test
      AppLocalizations.setLocale(AppLocale.tr);
    });

    group('setLocale and current', () {
      test('default locale should be tr', () {
        expect(AppLocalizations.current, AppLocale.tr);
      });

      test('setLocale to en should update current', () {
        AppLocalizations.setLocale(AppLocale.en);
        expect(AppLocalizations.current, AppLocale.en);
      });

      test('setLocale to tr should update current', () {
        AppLocalizations.setLocale(AppLocale.en);
        AppLocalizations.setLocale(AppLocale.tr);
        expect(AppLocalizations.current, AppLocale.tr);
      });
    });

    group('get() with Turkish locale', () {
      setUp(() {
        AppLocalizations.setLocale(AppLocale.tr);
      });

      test('should return Turkish string for app_title', () {
        expect(AppLocalizations.get('app_title'), 'CleanMac');
      });

      test('should return Turkish string for nav_overview', () {
        expect(AppLocalizations.get('nav_overview'), 'Genel Bakış');
      });

      test('should return Turkish string for nav_smart_clean', () {
        expect(AppLocalizations.get('nav_smart_clean'), 'Akıllı Temizlik');
      });

      test('should return Turkish string for disk_usage', () {
        expect(AppLocalizations.get('disk_usage'), 'Disk Kullanımı');
      });

      test('should return Turkish string for cancel', () {
        expect(AppLocalizations.get('cancel'), 'İptal');
      });

      test('should return Turkish string for language', () {
        expect(AppLocalizations.get('language'), 'Dil');
      });

      test('should return Turkish string for risk_safe', () {
        expect(AppLocalizations.get('risk_safe'), 'Güvenli');
      });

      test('should return Turkish string for large_files', () {
        expect(AppLocalizations.get('large_files'), 'Büyük Dosyalar');
      });

      test('should return key itself for unknown key', () {
        expect(AppLocalizations.get('nonexistent_key'), 'nonexistent_key');
      });
    });

    group('get() with English locale', () {
      setUp(() {
        AppLocalizations.setLocale(AppLocale.en);
      });

      test('should return English string for app_title', () {
        expect(AppLocalizations.get('app_title'), 'CleanMac');
      });

      test('should return English string for nav_overview', () {
        expect(AppLocalizations.get('nav_overview'), 'Overview');
      });

      test('should return English string for nav_smart_clean', () {
        expect(AppLocalizations.get('nav_smart_clean'), 'Smart Clean');
      });

      test('should return English string for disk_usage', () {
        expect(AppLocalizations.get('disk_usage'), 'Disk Usage');
      });

      test('should return English string for cancel', () {
        expect(AppLocalizations.get('cancel'), 'Cancel');
      });

      test('should return English string for language', () {
        expect(AppLocalizations.get('language'), 'Language');
      });

      test('should return English string for risk_safe', () {
        expect(AppLocalizations.get('risk_safe'), 'Safe');
      });

      test('should return English string for large_files', () {
        expect(AppLocalizations.get('large_files'), 'Large Files');
      });

      test('should return key itself for unknown key', () {
        expect(AppLocalizations.get('nonexistent_key'), 'nonexistent_key');
      });
    });

    group('tr() shorthand function', () {
      test('should return Turkish string when locale is tr', () {
        AppLocalizations.setLocale(AppLocale.tr);
        expect(tr('overview'), 'Genel Bakış');
      });

      test('should return English string when locale is en', () {
        AppLocalizations.setLocale(AppLocale.en);
        expect(tr('overview'), 'Overview');
      });

      test('should return key for unknown key', () {
        expect(tr('missing_key'), 'missing_key');
      });
    });

    group('locale switching consistency', () {
      test('switching locales should change returned strings', () {
        AppLocalizations.setLocale(AppLocale.tr);
        expect(AppLocalizations.get('free_space'), 'Boş Alan');

        AppLocalizations.setLocale(AppLocale.en);
        expect(AppLocalizations.get('free_space'), 'Free Space');
      });

      test('all TR keys should exist in EN map', () {
        // Verify both maps have the same keys by checking a selection
        const keysToCheck = [
          'app_title',
          'nav_overview',
          'disk_usage',
          'smart_clean',
          'large_files',
          'cancel',
          'language',
        ];

        for (final key in keysToCheck) {
          AppLocalizations.setLocale(AppLocale.tr);
          final trValue = AppLocalizations.get(key);
          expect(trValue, isNot(equals(key)),
              reason: 'TR map should contain key: $key');

          AppLocalizations.setLocale(AppLocale.en);
          final enValue = AppLocalizations.get(key);
          expect(enValue, isNot(equals(key)),
              reason: 'EN map should contain key: $key');
        }
      });
    });
  });
}
