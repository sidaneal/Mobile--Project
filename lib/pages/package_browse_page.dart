import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/providers.dart';
import '../widgets/package_card.dart';
import '../widgets/package_filters.dart';
import '../widgets/shell.dart';

class PackageBrowsePage extends ConsumerWidget {
  const PackageBrowsePage({
    super.key,
  });

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    final packages =
    ref.watch(packagesProvider);

    final user =
        ref.watch(sessionProvider)
            .valueOrNull;

    return Shell(
      child: ListView(
        padding:
        const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          32,
        ),
        children: [
          Text(
            'Private event menus',
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(
              fontWeight:
              FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Curated per-guest packages for birthdays, executive dinners, proposals, and intimate celebrations.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge,
          ),
          const SizedBox(height: 16),

          const PackageFilters(),

          const SizedBox(height: 16),

          packages.when(
            loading: () =>
            const Center(
              child:
              CircularProgressIndicator(),
            ),

            error: (error, _) =>
                Text(
                  'Unable to load packages: $error',
                ),

            data: (items) =>
                LayoutBuilder(
                  builder: (
                      context,
                      constraints,
                      ) {
                    final wide =
                        constraints
                            .maxWidth >
                            720;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics:
                      const NeverScrollableScrollPhysics(),
                      gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                        wide ? 2 : 1,
                        childAspectRatio:
                        wide
                            ? 1.45
                            : 1.06,
                        crossAxisSpacing:
                        16,
                        mainAxisSpacing:
                        16,
                      ),
                      itemCount:
                      items.length,
                      itemBuilder:
                          (_, i) =>
                          PackageCard(
                            package:
                            items[i],
                            actionLabel:
                            user == null
                                ? 'Login to book'
                                : 'Reserve package',
                            onPressed: () =>
                            user == null
                                ? context.go(
                                '/login')
                                : context.go(
                              '/book/${items[i].id}',
                            ),
                          ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}
