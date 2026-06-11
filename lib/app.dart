import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'models/app_user.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/booking_page.dart';
import 'pages/login_page.dart';
import 'pages/my_reservations_page.dart';
import 'pages/package_browse_page.dart';
import 'pages/register_page.dart';
import 'providers/providers.dart';

class LuxeTableApp extends ConsumerWidget {
  const LuxeTableApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session =
        ref.watch(sessionProvider).valueOrNull;

    final router = GoRouter(
      redirect: (context, state) {
        final path = state.uri.path;

        final isAuth =
            path == '/login' ||
                path == '/register';

        final adminOnly =
        path.startsWith('/admin');

        final customerOnly =
            path.startsWith('/book') ||
                path.startsWith('/reservations');

        if (session == null &&
            (adminOnly || customerOnly)) {
          return '/login';
        }

        if (session?.role != UserRole.admin &&
            adminOnly) {
          return '/';
        }

        if (session?.role == UserRole.admin &&
            customerOnly) {
          return '/admin';
        }

        if (session != null && isAuth) {
          return session.role == UserRole.admin
              ? '/admin'
              : '/';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) =>
          const PackageBrowsePage(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, __) =>
          const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          builder: (_, __) =>
          const RegisterPage(),
        ),
        GoRoute(
          path: '/book/:id',
          builder: (_, state) =>
              BookingPage(
                packageId:
                state.pathParameters['id']!,
              ),
        ),
        GoRoute(
          path: '/reservations',
          builder: (_, __) =>
          const MyReservationsPage(),
        ),
        GoRoute(
          path: '/admin',
          builder: (_, __) =>
          const AdminDashboardPage(),
        ),
      ],
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'LuxeTable',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor:
          const Color(0xff8b6f47),
        ),
      ),
      routerConfig: router,
    );
  }
}
