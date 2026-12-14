import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter_app/core/storage/prefs_storage.dart';
import 'package:flutter_starter_app/core/storage/storage_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Override> createTestPrefsOverride(
  Map<String, Object> initialValues,
) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final prefs = PrefsStorage();
  await prefs.init();
  return prefsStorageProvider.overrideWithValue(prefs);
}

ProviderContainer createTestContainer({List<Override> overrides = const []}) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}
