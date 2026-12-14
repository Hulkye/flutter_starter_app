import 'package:flutter_starter_app/app/preferences/locale_preference.dart';
import 'package:flutter_starter_app/core/storage/storage_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/provider_container.dart';

void main() {
  group('AppLocaleNotifier', () {
    test('restores stored locale from prefs storage', () async {
      final container = createTestContainer(
        overrides: [
          await createTestPrefsOverride({'app_locale_code': 'zh'}),
        ],
      );

      expect(container.read(appLocaleProvider), AppLocale.zh);
      expect(container.read(appLocaleValueProvider)?.languageCode, 'zh');
    });

    test('persists locale changes', () async {
      final container = createTestContainer(
        overrides: [await createTestPrefsOverride({})],
      );

      container.read(appLocaleProvider.notifier).setLocale(AppLocale.en);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(appLocaleProvider), AppLocale.en);
      expect(
        container.read(prefsStorageProvider).getString('app_locale_code'),
        'en',
      );
    });
  });
}
