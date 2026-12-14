import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'secure_storage.dart';
import 'storage_service.dart';

/// 非敏感数据存储 Provider。
final prefsStorageProvider = Provider<StorageService>((ref) {
  throw StateError('Override prefsStorageProvider with initialized storage.');
});

/// 敏感数据存储 Provider。
final secureStorageProvider = Provider<SecureStorage>((ref) {
  throw StateError('Override secureStorageProvider with initialized storage.');
});
