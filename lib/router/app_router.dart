import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/lab/pages/detail_page.dart';
import '../features/lab/pages/home_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          return const HomePage();
        },
      ),
      GoRoute(
        path: '/detail/:step',
        builder: (BuildContext context, GoRouterState state) {
          final step = int.tryParse(state.pathParameters['step'] ?? '') ?? 1;
          return DetailPage(step: step);
        },
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final uri = state.uri;
      if (uri.scheme == 'myapp' &&
          uri.host == 'detail' &&
          uri.pathSegments.isNotEmpty) {
        final step = int.tryParse(uri.pathSegments.first);
        if (step != null) {
          final query = uri.hasQuery ? '?${uri.query}' : '';
          return '/detail/$step$query';
        }
      }
      return null;
    },
  );
});
