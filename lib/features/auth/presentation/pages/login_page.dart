import 'package:flutter_starter_app/app/host/app_bootstrap_coordinator.dart';
import 'package:flutter_starter_app/header.dart';
import 'package:flutter_starter_app/app/navigation/pending_navigation_coordinator.dart';

import '../viewmodels/auth_viewmodel.dart';

/// 登录页（模板演示）。
class LoginPage extends BasePage {
  const LoginPage({this.redirectLocation, super.key});

  final String? redirectLocation;

  // ── UI ──

  @override
  bool get showAppBar => false;
  @override
  bool? get resizeToAvoidBottomInset => true;

  @override
  PageLogic createPageLogic() => _LoginPageLogic(redirectLocation);

  Widget _createInputWidget(
    PageScope scope, {
    required TextEditingController ctrl,
    required IconData icon,
    bool obscureText = false,
    String? hintText,
    ValueChanged<String?>? onChanged,
    ValueChanged<String?>? onSubmitted,
  }) {
    return InputWidget(
      controller: ctrl,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      icon: Padding(
        padding: EdgeInsets.all(12.w),
        child: Icon(
          icon,
          color: scope.context.appColor.iconSecondary,
          size: 18.w,
        ),
      ),
      decoratedInput: (context, input) {
        return Container(
          height: 46.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(8.w)),
            color: context.appColor.backgroundSecondary,
          ),
          child: input,
        );
      },
      obscureText: obscureText,
      hintText: hintText,
      enabled: scope.ref.watch(authViewModelProvider).isLoading == false,
    );
  }

  Widget _accountInput(PageScope scope) {
    final logic = scope.logic<_LoginPageLogic>();
    Widget child = _createInputWidget(
      scope,
      ctrl: logic.accountCtrl,
      icon: Icons.person_outline,
      hintText: scope.context.l10n.accountHint,
      onChanged: scope.ref.read(authViewModelProvider.notifier).updateAccount,
    );
    return child;
  }

  Widget _passwordInput(PageScope scope) {
    final logic = scope.logic<_LoginPageLogic>();
    Widget child = _createInputWidget(
      scope,
      ctrl: logic.passwordCtrl,
      icon: Icons.lock_outline,
      obscureText: true,
      hintText: scope.context.l10n.passwordHint,
      onChanged: scope.ref.read(authViewModelProvider.notifier).updatePassword,
      onSubmitted: (_) => logic.login(),
    );
    return child;
  }

  @override
  Widget page(PageScope scope) {
    final ref = scope.ref;
    final logic = scope.logic<_LoginPageLogic>();
    final state = ref.watch(authViewModelProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final appColor = context.appColor;
        final appAsset = context.appAsset;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _LogoSection(assetPath: appAsset.logo),
                    const SizedBox(height: 40),
                    _accountInput(scope),
                    const SizedBox(height: 18),
                    _passwordInput(scope),
                    const SizedBox(height: 32),
                    PrimaryRoundButton(
                      context: context,
                      label: state.isLoading
                          ? context.l10n.requesting
                          : context.l10n.login,
                      onPressed: state.isLoading ? null : logic.login,
                      expand: true,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      context.l10n.appTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: appColor.fontTertiary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _LoginPageLogic extends PageLogic {
  _LoginPageLogic(this.redirectLocation);

  final String? redirectLocation;
  final accountCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool _redirecting = false;

  @override
  void onReady() {
    _redirectIfAuthenticated();
  }

  Future<void> login() async {
    final vm = ref.read(authViewModelProvider.notifier);
    await vm.login(accountCtrl.text.trim(), passwordCtrl.text.trim());
    if (!mounted) return;
    _redirectIfAuthenticated();
  }

  void _redirectIfAuthenticated() {
    if (_redirecting) return;
    if (ref.read(authSessionProvider)?.isValid != true) return;
    _redirecting = true;
    if (ref.read(pendingNavigationCoordinatorProvider).dispatchIfReady()) {
      return;
    }
    ref
        .read(appRouterProvider)
        .replaceAll(
          redirectLocation == null
              ? ref.read(authenticatedHomeTargetProvider)
              : AppRouteTargetValue(location: redirectLocation!),
        );
  }

  @override
  void onDispose() {
    accountCtrl.dispose();
    passwordCtrl.dispose();
  }
}

class _LogoSection extends StatelessWidget {
  const _LogoSection({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final appColor = context.appColor;

    return Column(
      children: [
        Container(
          width: 108,
          height: 108,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: appColor.compBackgroundSecondary,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.flutter_dash, size: 54, color: appColor.brand);
            },
          ),
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.login,
          style: TextStyle(
            color: appColor.fontPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
