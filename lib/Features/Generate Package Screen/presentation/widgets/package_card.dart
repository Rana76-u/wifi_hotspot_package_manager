import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/helper%20functions/stats_card_color_getter.dart';
import 'package:wifi_hotspot_package_manager/Core/router/custom_router.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/screens/package_details_screen.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_bloc.dart';

class PackageCard extends StatelessWidget {
  final String title;
  final String price;
  final String available;
  final String packageType;

  const PackageCard({
    super.key,
    required this.title,
    required this.price,
    required this.available,
    required this.packageType,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<PackageGeneratorBloc>().add(
          GeneratePackageEvent(packageType: packageType),
        );
        CustomRouter().goto(context, PackageDetailsScreen());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: StatsCardColorGetter().getBackground(packageType),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            width: 0.6,
            color: StatsCardColorGetter().getIconColor(packageType),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: StatsCardColorGetter().getFontColor(
                            packageType,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 1.5,
                          horizontal: 4.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            width: 0.6,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        child: Text(
                          available,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: StatsCardColorGetter().getFontColor(packageType),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.auto_awesome,
                color: StatsCardColorGetter().getIconColor(packageType),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
