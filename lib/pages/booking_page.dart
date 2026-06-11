import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../database/app_database.dart';
import '../models/menu_package.dart';
import '../models/reservation.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import '../widgets/shell.dart';

class BookingPage extends ConsumerStatefulWidget {
  const BookingPage({
    required this.packageId,
    super.key,
  });

  final String packageId;

  @override
  ConsumerState<BookingPage>
  createState() =>
      _BookingPageState();
}

class _BookingPageState
    extends ConsumerState<
        BookingPage> {
  DateTime date =
  DateTime.now().add(
    const Duration(days: 7),
  );

  TimeOfDay time =
  const TimeOfDay(
    hour: 19,
    minute: 0,
  );

  int guests = 20;

  bool sommelier = false;
  bool floral = false;
  bool confirmed = false;

  double serviceCharge() {
    return (sommelier ? 680 : 0) +
        (floral ? 450 : 0);
  }

  double total(
      MenuPackage package,
      ) {
    return package.pricePerGuest *
        guests +
        serviceCharge();
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    final user =
    ref.watch(sessionProvider)
        .valueOrNull!;

    return FutureBuilder<
        MenuPackage>(
      future: ref
          .watch(databaseProvider)
          .packageById(
        widget.packageId,
      ),
      builder: (
          context,
          snapshot,
          ) {
        if (!snapshot.hasData) {
          return const Shell(
            child: Center(
              child:
              CircularProgressIndicator(),
            ),
          );
        }

        final package =
        snapshot.data!;

        final eventDateTime =
        DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );

        return Shell(
          child: ListView(
            padding:
            const EdgeInsets.all(
              16,
            ),
            children: [
              Text(
                'Customize booking',
                style: Theme.of(
                    context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(
                  fontWeight:
                  FontWeight
                      .w700,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              Card(
                child: Padding(
                  padding:
                  const EdgeInsets
                      .all(16),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [
                      Text(
                        package.name,
                        style: Theme.of(
                            context)
                            .textTheme
                            .titleLarge,
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Row(
                        children: [
                          Expanded(
                            child:
                            OutlinedButton.icon(
                              icon:
                              const Icon(
                                Icons
                                    .calendar_month,
                              ),
                              label:
                              Text(
                                dateFormat
                                    .format(
                                  date,
                                ),
                              ),
                              onPressed:
                                  () async {
                                final picked =
                                await showDatePicker(
                                  context:
                                  context,
                                  firstDate:
                                  DateTime.now(),
                                  lastDate:
                                  DateTime.now().add(
                                    const Duration(
                                      days:
                                      365,
                                    ),
                                  ),
                                  initialDate:
                                  date,
                                );

                                if (picked !=
                                    null) {
                                  setState(
                                        () =>
                                    date =
                                        picked,
                                  );
                                }
                              },
                            ),
                          ),

                          const SizedBox(
                            width: 12,
                          ),

                          Expanded(
                            child:
                            OutlinedButton.icon(
                              icon:
                              const Icon(
                                Icons
                                    .schedule,
                              ),
                              label:
                              Text(
                                time.format(
                                  context,
                                ),
                              ),
                              onPressed:
                                  () async {
                                final picked =
                                await showTimePicker(
                                  context:
                                  context,
                                  initialTime:
                                  time,
                                );

                                if (picked !=
                                    null) {
                                  setState(
                                        () =>
                                    time =
                                        picked,
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Text(
                        'Number of guests: $guests',
                      ),

                      Slider(
                        min: 2,
                        max: 120,
                        divisions:
                        118,
                        value: guests
                            .toDouble(),
                        label:
                        '$guests',
                        onChanged:
                            (v) {
                          setState(
                                () {
                              guests =
                                  v.round();
                            },
                          );
                        },
                      ),

                      CheckboxListTile(
                        value:
                        sommelier,
                        onChanged:
                            (v) {
                          setState(
                                () {
                              sommelier =
                              v!;
                            },
                          );
                        },
                        title:
                        const Text(
                          'Sommelier pairing service',
                        ),
                        subtitle:
                        const Text(
                          'RM 680',
                        ),
                      ),

                      CheckboxListTile(
                        value: floral,
                        onChanged:
                            (v) {
                          setState(
                                () {
                              floral =
                              v!;
                            },
                          );
                        },
                        title:
                        const Text(
                          'Premium floral table styling',
                        ),
                        subtitle:
                        const Text(
                          'RM 450',
                        ),
                      ),

                      const Divider(),

                      Text(
                        'Live price',
                        style: Theme.of(
                            context)
                            .textTheme
                            .titleMedium,
                      ),

                      Text(
                        '${money.format(package.pricePerGuest)} x $guests guests + ${money.format(serviceCharge())}',
                      ),

                      Text(
                        money.format(
                          total(
                            package,
                          ),
                        ),
                        style: Theme.of(
                            context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                          fontWeight:
                          FontWeight
                              .w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              if (confirmed)
                Card(
                  child: Padding(
                    padding:
                    const EdgeInsets
                        .all(16),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                      children: [
                        Text(
                          'Summary & confirmation',
                          style: Theme.of(
                              context)
                              .textTheme
                              .titleLarge,
                        ),

                        Text(
                          'Guest: ${user.name}',
                        ),

                        Text(
                          'Date: ${dateFormat.format(eventDateTime)} at ${timeFormat.format(eventDateTime)}',
                        ),

                        Text(
                          'Package: ${package.name}',
                        ),

                        Text(
                          'Guests: $guests',
                        ),

                        Text(
                          'Total: ${money.format(total(package))}',
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        FilledButton.icon(
                          icon:
                          const Icon(
                            Icons
                                .check_circle,
                          ),
                          label:
                          const Text(
                            'Confirm booking',
                          ),
                          onPressed:
                              () async {
                            await ref
                                .read(
                              databaseProvider,
                            )
                                .upsertReservation(
                              Reservation(
                                id:
                                uuid.v4(),
                                userId:
                                user.id,
                                packageId:
                                package.id,
                                eventDateTime:
                                eventDateTime,
                                numGuests:
                                guests,
                                serviceCharge:
                                serviceCharge(),
                                totalPrice:
                                total(
                                  package,
                                ),
                                status:
                                'confirmed',
                              ),
                            );

                            ref
                                .read(
                              refreshProvider
                                  .notifier,
                            )
                                .state++;

                            if (!context
                                .mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(
                                context)
                                .showSnackBar(
                              const SnackBar(
                                content:
                                Text(
                                  'Booking confirmed successfully.',
                                ),
                              ),
                            );

                            context.go(
                              '/reservations',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                )
              else
                FilledButton.icon(
                  icon:
                  const Icon(
                    Icons
                        .receipt_long,
                  ),
                  label:
                  const Text(
                    'Review summary',
                  ),
                  onPressed: () {
                    setState(
                          () {
                        confirmed =
                        true;
                      },
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}