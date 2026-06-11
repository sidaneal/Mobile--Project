import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import '../models/menu_package.dart';
import '../models/reservation.dart';
import '../models/reservation_view.dart';
import '../utils/constants.dart';

class AppDatabase {
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;

    final path = p.join(
      await getDatabasesPath(),
      'restaurant_package_booking.db',
    );

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: _create,
    );

    return _db!;
  }

  Future<void> _create(
      Database db,
      int version,
      ) async {
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE menu_packages(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price_per_guest REAL NOT NULL,
        image_url TEXT NOT NULL,
        category TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE reservations(
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        package_id TEXT NOT NULL,
        event_datetime TEXT NOT NULL,
        num_guests INTEGER NOT NULL,
        service_charge REAL NOT NULL,
        total_price REAL NOT NULL,
        status TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id),
        FOREIGN KEY(package_id)
        REFERENCES menu_packages(id)
      )
    ''');

    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    await db.insert(
      'users',
      AppUser(
        id: 'admin-001',
        name: 'Restaurant Admin',
        email: 'admin@luxe.test',
        password: 'admin123',
        role: UserRole.admin,
      ).toMap(),
    );

    await db.insert(
      'users',
      AppUser(
        id: 'user-001',
        name: 'Demo Guest',
        email: 'guest@luxe.test',
        password: 'guest123',
        role: UserRole.customer,
      ).toMap(),
    );

    final packages = [
      MenuPackage(
        id: 'pkg-chef',
        name: 'Chef Signature Tasting',
        description:
        'Seven-course seasonal tasting menu with amuse-bouche, petit fours, and dedicated service captain.',
        pricePerGuest: 388,
        imageUrl:
        'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=1200',
        category: 'Fine Dining',
        isActive: true,
      ),
      MenuPackage(
        id: 'pkg-wagyu',
        name: 'Wagyu Celebration',
        description:
        'Premium Japanese wagyu, seafood canapes, plated mains, and tableside dessert service.',
        pricePerGuest: 528,
        imageUrl:
        'https://images.unsplash.com/photo-1559847844-5315695dadae?w=1200',
        category: 'Steakhouse',
        isActive: true,
      ),
      MenuPackage(
        id: 'pkg-garden',
        name: 'Botanical Garden Soiree',
        description:
        'Elegant vegetable-forward menu with sparkling mocktail pairing and floral table styling.',
        pricePerGuest: 298,
        imageUrl:
        'https://images.unsplash.com/photo-1555244162-803834f70033?w=1200',
        category: 'Vegetarian',
        isActive: true,
      ),
      MenuPackage(
        id: 'pkg-sea',
        name: 'Coastal Seafood Banquet',
        description:
        'Oysters, lobster course, market fish, champagne-inspired sauces, and private dining setup.',
        pricePerGuest: 468,
        imageUrl:
        'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=1200',
        category: 'Seafood',
        isActive: true,
      ),
    ];

    for (final item in packages) {
      await db.insert(
        'menu_packages',
        item.toMap(),
      );
    }
  }

  Future<List<AppUser>> users() async {
    final rows = await (await db).query(
      'users',
      orderBy: 'name',
    );

    return rows
        .map(AppUser.fromMap)
        .toList();
  }

  Future<AppUser?> login(
      String email,
      String password,
      ) async {
    final rows = await (await db).query(
      'users',
      where:
      'lower(email) = ? AND password = ?',
      whereArgs: [
        email.toLowerCase(),
        password,
      ],
    );

    if (rows.isEmpty) {
      return null;
    }

    return AppUser.fromMap(rows.first);
  }

  Future<void> upsertUser(
      AppUser user,
      ) async {
    await (await db).insert(
      'users',
      user.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteUser(
      String id,
      ) async {
    await (await db).delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<MenuPackage>> packages({
    String query = '',
    String category = 'All',
    bool includeInactive = false,
  }) async {
    final rows = await (await db).query(
      'menu_packages',
      orderBy: 'price_per_guest',
    );

    return rows
        .map(MenuPackage.fromMap)
        .where((item) {
      final q = query.toLowerCase();

      final matchesSearch =
          item.name
              .toLowerCase()
              .contains(q) ||
              item.description
                  .toLowerCase()
                  .contains(q);

      final matchesCategory =
          category == 'All' ||
              item.category == category;

      return matchesSearch &&
          matchesCategory &&
          (includeInactive ||
              item.isActive);
    }).toList();
  }

  Future<MenuPackage> packageById(
      String id,
      ) async {
    final rows = await (await db).query(
      'menu_packages',
      where: 'id = ?',
      whereArgs: [id],
    );

    return MenuPackage.fromMap(
      rows.first,
    );
  }

  Future<void> upsertPackage(
      MenuPackage package,
      ) async {
    await (await db).insert(
      'menu_packages',
      package.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );
  }

  Future<void> deletePackage(
      String id,
      ) async {
    await (await db).delete(
      'menu_packages',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> upsertReservation(
      Reservation reservation,
      ) async {
    await (await db).insert(
      'reservations',
      reservation.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );
  }

  Future<void> cancelReservation(
      String id,
      ) async {
    await (await db).update(
      'reservations',
      {'status': 'cancelled'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ReservationView>>
  reservations({
    String? userId,
  }) async {
    final rows =
    await (await db).rawQuery(
      '''
      SELECT r.*,
      p.id AS p_id,
      p.name AS p_name,
      p.description AS p_description,
      p.price_per_guest AS p_price_per_guest,
      p.image_url AS p_image_url,
      p.category AS p_category,
      p.is_active AS p_is_active,

      u.id AS u_id,
      u.name AS u_name,
      u.email AS u_email,
      u.password AS u_password,
      u.role AS u_role

      FROM reservations r

      JOIN menu_packages p
      ON p.id = r.package_id

      JOIN users u
      ON u.id = r.user_id

      ${userId == null ? '' : 'WHERE r.user_id = ?'}

      ORDER BY r.event_datetime DESC
      ''',
      userId == null
          ? []
          : [userId],
    );

    return rows.map((row) {
      return ReservationView(
        Reservation.fromMap(row),

        MenuPackage.fromMap({
          'id': row['p_id'],
          'name': row['p_name'],
          'description':
          row['p_description'],
          'price_per_guest':
          row['p_price_per_guest'],
          'image_url':
          row['p_image_url'],
          'category':
          row['p_category'],
          'is_active':
          row['p_is_active'],
        }),

        AppUser.fromMap({
          'id': row['u_id'],
          'name': row['u_name'],
          'email': row['u_email'],
          'password':
          row['u_password'],
          'role': row['u_role'],
        }),
      );
    }).toList();
  }
}
