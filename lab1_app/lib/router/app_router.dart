import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../main.dart';
import '../screens/live_screen.dart';
import '../screens/login_screen.dart';
import '../screens/todo_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  refreshListenable: GoRouterRefreshStream(
    FirebaseAuth.instance.authStateChanges(),
  ),
  redirect: (context, state) {
    final signedIn = FirebaseAuth.instance.currentUser != null;
    final atLogin = state.matchedLocation == '/login';

    if (!signedIn && !atLogin) return '/login';
    if (signedIn && atLogin) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const MyHomePage(title: 'Laborator 6 ADMD'),
    ),
    GoRoute(
      path: '/todos',
      builder: (context, state) => const TodoScreen(),
    ),
    GoRoute(
      path: '/live',
      builder: (context, state) => const LiveScreen(),
    ),
  ],
);