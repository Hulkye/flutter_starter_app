import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_store.dart';
import 'auth_session.dart';

final authStoreProvider = Provider<AuthStore>((ref) {
  throw StateError('Override authStoreProvider with an initialized AuthStore.');
});

/// 认证会话 Provider（响应式）。
///
/// Widget 中通过 `ref.watch(authSessionProvider)` 监听登录状态。
final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthSession?>(
  AuthSessionNotifier.new,
);

class AuthSessionNotifier extends Notifier<AuthSession?> {
  @override
  AuthSession? build() => ref.watch(authStoreProvider).current;

  /// 登录成功后保存会话。
  Future<void> setSession(AuthSession session) async {
    await ref.read(authStoreProvider).setSession(session);
    state = session;
  }

  /// 登出。
  Future<void> clear() async {
    await ref.read(authStoreProvider).clear();
    state = null;
  }

  /// 更新 payload 中的字段。
  Future<void> updatePayload(Map<String, dynamic> updates) async {
    final c = state;
    if (c == null) return;
    final updated = AuthSession(
      token: c.token,
      refreshToken: c.refreshToken,
      payload: {...c.payload, ...updates},
    );
    await setSession(updated);
  }
}
