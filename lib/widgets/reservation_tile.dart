import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reservation_view.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import 'reservation_edit_dialog.dart';

class ReservationTile extends ConsumerWidget {
  const ReservationTile({
    required this.item,
    required this.adminMode,
    super.key,
  });

  final ReservationView item;
  final bool adminMode;

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    final r = item.reservation;

    final customerPrefix =
    adminMode ? '${item.user.name} - ' : '';

    final subtitle =
        '$customerPrefix${dateFormat.format(r.eventDateTime)} at ${timeFormat.format(r.eventDateTime)}\n'
        '${r.numGuests} guests - ${money.format(r.totalPrice)} - ${r.status}';

    return Card(
      child: ListTile(
        title: Text(item.package.name),
        subtitle: Text(subtitle),
        isThreeLine: true,
        trailing: r.isUpcoming
            ? Wrap(
          spacing: 8,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) =>
                      ReservationEditDialog(
                        item: item,
                      ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.cancel_outlined,
              ),
              tooltip: 'Cancel',
              onPressed: () async {
                final ok =
                await showDialog<bool>(
                  context: context,
                  builder: (_) =>
                      AlertDialog(
                        title: const Text(
                          'Cancel Reservation?',
                        ),
                        content: const Text(
                          'Are you sure you want to cancel this reservation?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(
                                  context,
                                  false,
                                ),
                            child:
                            const Text('No'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.pop(
                                  context,
                                  true,
                                ),
                            child:
                            const Text('Yes'),
                          ),
                        ],
                      ),
                );

                if (ok == true) {
                  await ref
                      .read(
                    databaseProvider,
                  )
                      .cancelReservation(
                    r.id,
                  );

                  ref
                      .read(
                    refreshProvider
                        .notifier,
                  )
                      .state++;

                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Reservation cancelled successfully',
                        ),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        )
            : null,
      ),
    );
  }
}
