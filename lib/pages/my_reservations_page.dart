import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reservation_view.dart';
import '../providers/providers.dart';
import '../widgets/reservation_tile.dart';
import '../widgets/shell.dart';

class MyReservationsPage extends ConsumerWidget {
  const MyReservationsPage({
    super.key,
  });

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    final user =
    ref.watch(sessionProvider)
        .valueOrNull!;

    ref.watch(refreshProvider);

    return Shell(
      child: FutureBuilder<
          List<ReservationView>>(
        future: ref
            .watch(databaseProvider)
            .reservations(
          userId: user.id,
        ),
        builder: (
            context,
            snapshot,
            ) {
          if (!snapshot.hasData) {
            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          final items =
          snapshot.data!;

          return ListView(
            padding:
            const EdgeInsets.all(
              16,
            ),
            children: [
              Text(
                'My Reservations',
                style: Theme.of(
                    context)
                    .textTheme
                    .headlineMedium,
              ),

              const SizedBox(
                height: 12,
              ),

              for (final item in items)
                ReservationTile(
                  item: item,
                  adminMode: false,
                ),
            ],
          );
        },
      ),
    );
  }
}
