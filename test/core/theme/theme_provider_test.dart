import 'package:flutter/material.dart';
import 'package:flutter_starter_app/core/storage/storage_provider.dart';
import 'package:flutter_starter_app/app/preferences/theme_preference.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/provider_container.dart';

void main() {
  group('AppThemeModeNotifier', () {
    test('restores stored theme mode from prefs storage', () async {
      final container = createTestContainer(
        overrides: [
          await createTestPrefsOverride({'app_theme_mode': 1}),
        ],
      );

      expect(container.read(appThemeModeProvider), AppThemeMode.dark);
      expect(container.read(materialThemeModeProvider), ThemeMode.dark);
    });

    test('persists theme mode changes', () async {
      final container = createTestContainer(
        overrides: [await createTestPrefsOverride({})],
      );

      container
          .read(appThemeModeProvider.notifier)
          .setThemeMode(AppThemeMode.light);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(appThemeModeProvider), AppThemeMode.light);
      expect(container.read(prefsStorageProvider).getInt('app_theme_mode'), 0);
    });
  });
}
