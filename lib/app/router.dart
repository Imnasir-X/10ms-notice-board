import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/notices_screen.dart';

part 'router.g.dart';

/// The app has one screen; go_router keeps the door open for deep links
/// such as `/notices/:id` later without touching the widgets.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      name: NoticesScreen.routeName,
      builder: (context, state) => const NoticesScreen(),
    ),
  ],
);
