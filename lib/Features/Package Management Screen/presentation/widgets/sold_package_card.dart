import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/copy_func.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/datetime_formatter.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/stats_card_color_getter.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class SoldPackageCard extends StatelessWidget {
  final dynamic userType;
  final Package package;
  final VoidCallback onRestore;
  const SoldPackageCard({
    super.key,
    required this.userType,
    required this.package,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name, Active Time, Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    package.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: StatsCardColorGetter().getBackground(
                        package.activeTime.toString(),
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${package.activeTime.toString()} Days',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '${package.price.toString()} SAR',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Code
          Text('Code: ${package.code}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          // Validity
          Text(
            'Validity: ${package.validity}',
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 6),
          // Login Link
          Text(
            'Login: ${package.loginLink}',
            style: const TextStyle(fontSize: 13),
          ),
          const Divider(thickness: 0.75, color: Color(0xFFE0E0E0), height: 12),
          // Sold At
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.black54),
              const SizedBox(width: 6),
              Text(
                'Sold At: ${DatetimeFormatter().format(package.soldAt!)}',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Sold By
          package.soldByName != null
              ? Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 16,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Sold by: ${package.soldByName}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                )
              : const SizedBox(),
          const Divider(thickness: 0.75, color: Color(0xFFE0E0E0), height: 12),
          // Actions - Copy All, Open in Browser, Share, Delete
          Row(
            children: [
              // Copy All
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Copy().copyAllOfPackage(
                      context,
                      package.name,
                      package.code,
                      package.activeTime.toString(),
                      package.validity.toString(),
                      package.loginLink,
                      package.price.toString(),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy All'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Color(0xFFE0E0E0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),
              // Restore
              userType == "admin"
                  ? OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Restore Package'),
                              content: const Text(
                                'Are you sure you want to restore this package?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(); // Close dialog
                                  },
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    onRestore();
                                    Navigator.of(context).pop(); // Close dialog
                                  },
                                  child: const Text(
                                    'Restore',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Restore'),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFE0E0E0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
            ],
          ),
        ],
      ),
    );
  }
}
