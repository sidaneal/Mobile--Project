import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/menu_package.dart';
import '../utils/constants.dart';

class PackageCard
    extends StatelessWidget {
  const PackageCard({
    required this.package,
    required this.actionLabel,
    required this.onPressed,
    super.key,
  });

  final MenuPackage package;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(
      BuildContext context,
      ) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Expanded(
            child:
            CachedNetworkImage(
              imageUrl:
              package.imageUrl,
              width:
              double.infinity,
              fit: BoxFit.cover,
              placeholder:
                  (_, __) =>
              const Center(
                child:
                CircularProgressIndicator(),
              ),
              errorWidget:
                  (_, __, ___) =>
              const ColoredBox(
                color:
                Color(0xffddd5c8),
                child: Center(
                  child: Icon(
                    Icons
                        .restaurant,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding:
            const EdgeInsets.all(
              14,
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        package.name,
                        style: Theme.of(
                            context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                          fontWeight:
                          FontWeight
                              .w700,
                        ),
                      ),
                    ),
                    Text(
                      money.format(
                        package
                            .pricePerGuest,
                      ),
                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight
                            .w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                    height: 6),
                Text(
                  package.description,
                  maxLines: 2,
                  overflow:
                  TextOverflow
                      .ellipsis,
                ),
                const SizedBox(
                    height: 12),
                Row(
                  children: [
                    Chip(
                      label: Text(
                        package
                            .category,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed:
                      onPressed,
                      icon:
                      const Icon(
                        Icons
                            .event_available,
                      ),
                      label: Text(
                        actionLabel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
