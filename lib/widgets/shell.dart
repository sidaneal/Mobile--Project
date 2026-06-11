import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../providers/providers.dart';

class Shell extends ConsumerWidget {
  const Shell({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LuxeTable'),
        actions: [
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Packages'),
          ),

          if (user != null &&
              user.role == UserRole.customer)
            TextButton(
              onPressed: () =>
                  context.go('/reservations'),
              child: const Text(
                'My Reservations',
              ),
            ),

          if (user != null &&
              user.role == UserRole.admin)
            TextButton(
              onPressed: () =>
                  context.go('/admin'),
              child: const Text('Admin'),
            ),

          if (user == null)
            TextButton(
              onPressed: () =>
                  context.go('/login'),
              child: const Text('Login'),
            ),

          if (user != null)
            TextButton(
              onPressed: () async {
                await ref
                    .read(sessionProvider.notifier)
                    .logout();

                if (context.mounted) {
                  context.go('/');
                }
              },
              child: const Text('Logout'),
            ),
        ],
      ),
      body: child,
    );
  }
}
