import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../models/app_user.dart';
import '../models/menu_package.dart';
import 'session_controller.dart';

final databaseProvider = Provider<AppDatabase>(
      (ref) => AppDatabase(),
);

final searchProvider =
StateProvider<String>(
      (ref) => '',
);

final categoryProvider =
StateProvider<String>(
      (ref) => 'All',
);

final refreshProvider =
StateProvider<int>(
      (ref) => 0,
);

final packagesProvider =
FutureProvider<List<MenuPackage>>(
      (ref) {
    ref.watch(refreshProvider);

    return ref
        .watch(databaseProvider)
        .packages(
      query: ref.watch(
        searchProvider,
      ),
      category: ref.watch(
        categoryProvider,
      ),
    );
  },
);

final sessionProvider =
StateNotifierProvider<
    SessionController,
    AsyncValue<AppUser?>>(
      (ref) {
    return SessionController(
      ref.watch(databaseProvider),
    );
  },
);