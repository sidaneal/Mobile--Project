import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../models/app_user.dart';
import '../utils/constants.dart';

class SessionController
    extends StateNotifier<
        AsyncValue<AppUser?>> {
  SessionController(
      this._db,
      ) : super(
    const AsyncValue.loading(),
  ) {
    _restore();
  }

  final AppDatabase _db;

  Future<void> _restore() async {
    final prefs =
    await SharedPreferences
        .getInstance();

    final id =
    prefs.getString('user_id');

    if (id == null) {
      state =
      const AsyncValue.data(null);
      return;
    }

    final users =
    await _db.users();

    AppUser? restored;

    for (final user in users) {
      if (user.id == id) {
        restored = user;
        break;
      }
    }

    state =
        AsyncValue.data(restored);
  }

  Future<String?> login(
      String email,
      String password,
      ) async {
    final user = await _db.login(
      email.trim(),
      password.trim(),
    );

    if (user == null) {
      return 'Invalid email or password.';
    }

    final prefs =
    await SharedPreferences
        .getInstance();

    await prefs.setString(
      'user_id',
      user.id,
    );

    state = AsyncValue.data(user);

    return null;
  }

  Future<String?> register(
      String name,
      String email,
      String password,
      ) async {
    final existing =
    await _db.users();

    if (existing.any(
          (u) =>
      u.email.toLowerCase() ==
          email.toLowerCase(),
    )) {
      return 'This email is already registered.';
    }

    final user = AppUser(
      id: uuid.v4(),
      name: name.trim(),
      email: email.trim(),
      password: password.trim(),
      role: UserRole.customer,
    );

    await _db.upsertUser(user);

    final prefs =
    await SharedPreferences
        .getInstance();

    await prefs.setString(
      'user_id',
      user.id,
    );

    state = AsyncValue.data(user);

    return null;
  }

  Future<void> logout() async {
    final prefs =
    await SharedPreferences
        .getInstance();

    await prefs.remove('user_id');

    state =
    const AsyncValue.data(null);
  }
}