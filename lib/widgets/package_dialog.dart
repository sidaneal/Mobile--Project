import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/menu_package.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';

class PackageDialog
    extends ConsumerStatefulWidget {
  const PackageDialog({
    this.package,
    super.key,
  });

  final MenuPackage? package;

  @override
  ConsumerState<PackageDialog>
  createState() =>
      _PackageDialogState();
}

class _PackageDialogState
    extends ConsumerState<
        PackageDialog> {
  late final name =
  TextEditingController(
    text:
    widget.package?.name ?? '',
  );

  late final description =
  TextEditingController(
    text: widget.package
        ?.description ??
        '',
  );

  late final price =
  TextEditingController(
    text: widget.package
        ?.pricePerGuest
        .toStringAsFixed(
      0,
    ) ??
        '300',
  );

  late final image =
  TextEditingController(
    text: widget
        .package?.imageUrl ??
        'https://images.unsplash.com/photo-1551218808-94e220e084d2?w=1200',
  );

  late final category =
  TextEditingController(
    text: widget
        .package?.category ??
        'Fine Dining',
  );

  @override
  Widget build(
      BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.package == null
            ? 'Add package'
            : 'Edit package',
      ),
      content:
      SingleChildScrollView(
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration:
              const InputDecoration(
                labelText: 'Name',
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            TextField(
              controller:
              description,
              decoration:
              const InputDecoration(
                labelText:
                'Description',
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            TextField(
              controller: price,
              keyboardType:
              TextInputType
                  .number,
              decoration:
              const InputDecoration(
                labelText:
                'Per-guest price',
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            TextField(
              controller: image,
              decoration:
              const InputDecoration(
                labelText:
                'Image URL',
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            TextField(
              controller:
              category,
              decoration:
              const InputDecoration(
                labelText:
                'Category',
              ),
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
            await ref
                .read(
                databaseProvider)
                .upsertPackage(
              MenuPackage(
                id: widget
                    .package
                    ?.id ??
                    uuid.v4(),
                name: name.text
                    .trim(),
                description:
                description
                    .text
                    .trim(),
                pricePerGuest:
                double.tryParse(
                  price
                      .text,
                ) ??
                    0,
                imageUrl:
                image.text
                    .trim(),
                category:
                category.text
                    .trim(),
                isActive: true,
              ),
            );

            ref
                .read(
              refreshProvider
                  .notifier,
            )
                .state++;

            if (context.mounted) {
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
  }
}
