import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/stats_card_color_getter.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class AvailablePackageCard extends StatelessWidget {
  final Package package;
  const AvailablePackageCard({super.key, required this.package});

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
                      borderRadius: BorderRadius.circular(8),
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
          // Actions - Copy All, Open in Browser, Share, Delete
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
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

              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.edit),
                style: IconButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE0E0E0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.delete_outline),
                style: IconButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE0E0E0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
