import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';

class PackageFilters
    extends ConsumerWidget {
  const PackageFilters({
    super.key,
  });

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    final category =
    ref.watch(
      categoryProvider,
    );

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        SizedBox(
          width: 320,
          child: TextField(
            decoration:
            const InputDecoration(
              prefixIcon:
              Icon(Icons.search),
              labelText:
              'Search menu packages',
            ),
            onChanged: (value) {
              ref
                  .read(
                searchProvider
                    .notifier,
              )
                  .state = value;
            },
          ),
        ),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'All',
              label: Text('All'),
            ),
            ButtonSegment(
              value: 'Fine Dining',
              label: Text('Fine'),
            ),
            ButtonSegment(
              value: 'Steakhouse',
              label: Text('Wagyu'),
            ),
            ButtonSegment(
              value: 'Seafood',
              label: Text('Seafood'),
            ),
            ButtonSegment(
              value: 'Vegetarian',
              label: Text('Garden'),
            ),
          ],
          selected: {category},
          onSelectionChanged:
              (value) {
            ref
                .read(
              categoryProvider
                  .notifier,
            )
                .state = value.first;
          },
        ),
      ],
    );
  }
}
