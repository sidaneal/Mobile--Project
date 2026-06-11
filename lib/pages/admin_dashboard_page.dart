import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../models/menu_package.dart';
import '../models/reservation_view.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import '../widgets/package_dialog.dart';
import '../widgets/reservation_tile.dart';
import '../widgets/shell.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({
    super.key,
  });

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    ref.watch(refreshProvider);

    return Shell(
      child: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(
                  icon: Icon(
                    Icons.restaurant_menu,
                  ),
                  text: 'Packages',
                ),
                Tab(
                  icon: Icon(
                    Icons.group,
                  ),
                  text: 'Users',
                ),
                Tab(
                  icon: Icon(
                    Icons.event_note,
                  ),
                  text: 'Reservations',
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  const AdminPackagesTab(),
                  const AdminUsersTab(),
                  FutureBuilder<
                      List<ReservationView>>(
                    future: ref
                        .watch(
                      databaseProvider,
                    )
                        .reservations(),
                    builder:
                        (_, snap) {
                      return snap
                          .hasData
                          ? ListView(
                        padding:
                        const EdgeInsets
                            .all(
                          16,
                        ),
                        children: [
                          for (final item
                          in snap
                              .data!)
                            ReservationTile(
                              item:
                              item,
                              adminMode:
                              true,
                            ),
                        ],
                      )
                          : const Center(
                        child:
                        CircularProgressIndicator(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminPackagesTab
    extends ConsumerWidget {
  const AdminPackagesTab({
    super.key,
  });

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    return FutureBuilder<
        List<MenuPackage>>(
      future: ref
          .watch(databaseProvider)
          .packages(
        includeInactive:
        true,
      ),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Center(
            child:
            CircularProgressIndicator(),
          );
        }

        return ListView(
          padding:
          const EdgeInsets.all(
            16,
          ),
          children: [
            Align(
              alignment:
              Alignment.centerRight,
              child:
              FilledButton.icon(
                icon: const Icon(
                  Icons.add,
                ),
                label: const Text(
                  'Add package',
                ),
                onPressed: () {
                  showDialog(
                    context:
                    context,
                    builder:
                        (_) =>
                    const PackageDialog(),
                  );
                },
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            for (final item
            in snap.data!)
              Card(
                child: ListTile(
                  title:
                  Text(item.name),
                  subtitle: Text(
                    '${item.category} - ${money.format(item.pricePerGuest)} per guest',
                  ),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        icon:
                        const Icon(
                          Icons.edit,
                        ),
                        onPressed:
                            () {
                          showDialog(
                            context:
                            context,
                            builder:
                                (_) =>
                                PackageDialog(
                                  package:
                                  item,
                                ),
                          );
                        },
                      ),
                      IconButton(
                        icon:
                        const Icon(
                          Icons
                              .delete_outline,
                        ),
                        onPressed:
                            () async {
                          await ref
                              .read(
                            databaseProvider,
                          )
                              .deletePackage(
                            item.id,
                          );

                          ref
                              .read(
                            refreshProvider
                                .notifier,
                          )
                              .state++;
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class AdminUsersTab
    extends ConsumerWidget {
  const AdminUsersTab({
    super.key,
  });

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    return FutureBuilder<
        List<AppUser>>(
      future: ref
          .watch(databaseProvider)
          .users(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Center(
            child:
            CircularProgressIndicator(),
          );
        }

        return ListView(
          padding:
          const EdgeInsets.all(
            16,
          ),
          children: [
            for (final user
            in snap.data!)
              Card(
                child: ListTile(
                  leading: Icon(
                    user.role ==
                        UserRole.admin
                        ? Icons
                        .admin_panel_settings
                        : Icons.person,
                  ),
                  title:
                  Text(user.name),
                  subtitle: Text(
                    '${user.email} - ${user.role.name}',
                  ),
                  trailing:
                  user.role ==
                      UserRole
                          .admin
                      ? null
                      : IconButton(
                    icon:
                    const Icon(
                      Icons
                          .delete_outline,
                    ),
                    onPressed:
                        () async {
                      await ref
                          .read(
                        databaseProvider,
                      )
                          .deleteUser(
                        user.id,
                      );

                      ref
                          .read(
                        refreshProvider
                            .notifier,
                      )
                          .state++;
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
