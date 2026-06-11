import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/menu_package.dart';
import '../models/reservation.dart';
import '../models/reservation_view.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';

class ReservationEditDialog
    extends ConsumerStatefulWidget {
  const ReservationEditDialog({
    required this.item,
    super.key,
  });

  final ReservationView item;

  @override
  ConsumerState<ReservationEditDialog>
  createState() =>
      _ReservationEditDialogState();
}

class _ReservationEditDialogState
    extends ConsumerState<
        ReservationEditDialog> {
  late int guests;
  late String packageId;

  late DateTime selectedDate;
  late TimeOfDay selectedTime;

  @override
  void initState() {
    super.initState();

    guests =
        widget.item.reservation.numGuests;

    packageId =
        widget.item.package.id;

    selectedDate =
        widget.item.reservation.eventDateTime;

    selectedTime =
        TimeOfDay.fromDateTime(
          widget.item.reservation.eventDateTime,
        );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<
        List<MenuPackage>>(
      future: ref
          .watch(databaseProvider)
          .packages(),
      builder: (
          context,
          snapshot,
          ) {
        if (!snapshot.hasData) {
          return const AlertDialog(
            content:
            CircularProgressIndicator(),
          );
        }

        final packages =
        snapshot.data!;

        final selected =
        packages.firstWhere(
              (p) => p.id == packageId,
        );

        final total =
            selected.pricePerGuest *
                guests +
                widget.item
                    .reservation
                    .serviceCharge;

        return AlertDialog(
          title: const Text(
            'Update Reservation',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [
                DropdownButtonFormField<
                    String>(
                  value: packageId,
                  decoration:
                  const InputDecoration(
                    labelText:
                    'Menu Package',
                  ),
                  items: [
                    for (final p
                    in packages)
                      DropdownMenuItem(
                        value: p.id,
                        child:
                        Text(p.name),
                      ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      packageId = v!;
                    });
                  },
                ),

                const SizedBox(
                  height: 16,
                ),

                OutlinedButton.icon(
                  icon: const Icon(
                    Icons.calendar_month,
                  ),
                  label: Text(
                    dateFormat.format(
                      selectedDate,
                    ),
                  ),
                  onPressed: () async {
                    final picked =
                    await showDatePicker(
                      context: context,
                      initialDate:
                      selectedDate,
                      firstDate:
                      DateTime.now(),
                      lastDate:
                      DateTime.now()
                          .add(
                        const Duration(
                          days: 365,
                        ),
                      ),
                    );

                    if (picked != null) {
                      setState(() {
                        selectedDate =
                            picked;
                      });
                    }
                  },
                ),

                const SizedBox(
                  height: 12,
                ),

                OutlinedButton.icon(
                  icon:
                  const Icon(Icons.schedule),
                  label: Text(
                    selectedTime.format(
                      context,
                    ),
                  ),
                  onPressed: () async {
                    final picked =
                    await showTimePicker(
                      context: context,
                      initialTime:
                      selectedTime,
                    );

                    if (picked != null) {
                      setState(() {
                        selectedTime =
                            picked;
                      });
                    }
                  },
                ),

                const SizedBox(
                  height: 16,
                ),

                Text(
                  'Guests: $guests',
                ),

                Slider(
                  min: 2,
                  max: 120,
                  divisions: 118,
                  value:
                  guests.toDouble(),
                  label:
                  guests.toString(),
                  onChanged: (v) {
                    setState(() {
                      guests =
                          v.round();
                    });
                  },
                ),

                const SizedBox(
                  height: 16,
                ),

                Text(
                  'New Total',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium,
                ),

                Text(
                  money.format(total),
                  style: Theme.of(
                    context,
                  )
                      .textTheme
                      .headlineSmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                    context,
                  ),
              child:
              const Text('Close'),
            ),
            FilledButton(
              onPressed: () async {
                final eventDateTime =
                DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );

                await ref
                    .read(
                  databaseProvider,
                )
                    .upsertReservation(
                  Reservation(
                    id: widget
                        .item
                        .reservation
                        .id,
                    userId: widget
                        .item
                        .reservation
                        .userId,
                    packageId:
                    packageId,
                    eventDateTime:
                    eventDateTime,
                    numGuests:
                    guests,
                    serviceCharge:
                    widget
                        .item
                        .reservation
                        .serviceCharge,
                    totalPrice:
                    total,
                    status: widget
                        .item
                        .reservation
                        .status,
                  ),
                );

                ref
                    .read(
                  refreshProvider
                      .notifier,
                )
                    .state++;

                if (context
                    .mounted) {
                  Navigator.pop(
                    context,
                  );
                }
              },
              child:
              const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}