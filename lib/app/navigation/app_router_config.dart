import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feature/app_feature_registry.dart';
import '../../core/router/export.dart';
import '../../features/auth/presentation/auth_routes.dart';
import '../../shared/services/auth/auth.dart';
import '../../shared/webview/webview.dart';
import '../../shared/widgets/toast/toast_util.dart';
import '../host/app_bootstrap_coordinator.dart';
import 'shell/root_shell_route.dart';
import 'splash/splash_route.dart';

/// 构建框架无关的 App 路由定义，不绑定具体 Router runtime。
///
/// 应用层负责组合 Splash、Root Shell 和业务 Feature 路由；
/// core/router runtime 接收该定义，不直接依赖具体 Feature。
AppRouterDefinition createAppRouterConfig(AppFeatureRegistry featureRegistry) {
  return AppRouterDefinition(
    routeNodes: <AppRouteNode>[
      const SplashRoute(),
      ...buildRootRouteNodes(tabs: featureRegistry.tabs),
      ...featureRegistry.routes,
      const WebPageRoute(),
      const AuthWebPageRoute(),
    ],
    initialLocation: const SplashTarget().location,
    publicRoutePatterns: <String>[
      ...featureRegistry.publicRoutePatterns,
      const SplashRoute().path,
      WebPageRoute.pathValue,
    ],
    observers: <NavigatorObserver>[ToastUtil.navigatorObserver],
  );
}

AppRouteTarget _resolveAuthenticatedHome(AppFeatureRegistry registry) {
  if (registry.tabs.isNotEmpty) return const RootTarget();

  final homes = {
    for (final feature in registry.features)
      feature: ?feature.authenticatedHomeTarget,
  };
  if (homes.isEmpty && registry.routesByPath.containsKey(RootRoute.pathValue)) {
    return const RootTarget();
  }
  if (homes.length != 1) {
    throw StateError(
      'Without tabs, register a / page or specify one authenticatedHomeTarget. '
      'Found ${homes.length} in ${registry.environment.name}.',
    );
  }

  final home = homes.entries.single;
  final location = readInternalRedirect(home.value.location);
  final path = location == null ? null : Uri.parse(location).path;
  if (path == null ||
      path == LoginRoute.pathValue ||
      path == const SplashRoute().path ||
      path.contains('/:') ||
      !home.key.routes.any((route) => route.path == path)) {
    throw StateError(
      'Feature "${home.key.key}" must register a static home page for '
      'authenticatedHomeTarget "${home.value.location}".',
    );
  }
  return home.value;
}

/// App 路由配置的 Provider 覆盖项。
List<Override> createAppRouterOverrides(AppFeatureRegistry featureRegistry) {
  final home = _resolveAuthenticatedHome(featureRegistry);
  return <Override>[
    authenticatedHomeTargetProvider.overrideWithValue(home),
    ...createRouterRuntimeOverrides(),
    appRouterDefinitionProvider.overrideWith(
      (ref) => createAppRouterConfig(featureRegistry),
    ),
    routeAccessDecisionProvider.overrideWith((ref) {
      if (!ref.watch(appBootstrapCompletedProvider)) {
        return (AppRouteRequest request) => RedirectRoute(
          target: const SplashTarget(),
          appliesToPublicRoutes: true,
        );
      }

      final authenticated = ref.watch(authSessionProvider)?.isValid == true;
      final guardChain = AppRouteGuardChain([
        _AuthenticationRouteGuard(
          authenticated: authenticated,
          authenticatedHomeTarget: ref.watch(authenticatedHomeTargetProvider),
        ),
        ...featureRegistry.guards,
      ]);
      return guardChain.evaluate;
    }),
  ];
}

final class _AuthenticationRouteGuard implements AppRouteGuard {
  const _AuthenticationRouteGuard({
    required this.authenticated,
    required this.authenticatedHomeTarget,
  });

  final bool authenticated;
  final AppRouteTarget authenticatedHomeTarget;

  @override
  RouteAccessDecision evaluate(AppRouteRequest request) {
    if (authenticated) {
      return AllowRoute(
        redirects: <String, AppRouteTarget>{
          const LoginTarget().location: authenticatedHomeTarget,
        },
      );
    }
    return const RedirectRoute(target: LoginTarget(), preserveTarget: true);
  }
}
