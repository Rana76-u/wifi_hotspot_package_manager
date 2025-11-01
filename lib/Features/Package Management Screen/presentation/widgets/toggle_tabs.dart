import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_state.dart';

class ToggleTabs extends StatelessWidget {
  final PackageManagementState state;
  const ToggleTabs({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                context.read<PackageManagementBloc>().add(
                  ToggleTabEvent(tab: 'Available'),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: state.selectedTab == 'Available'
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Available (${state.availablePackageCount})',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: state.selectedTab == 'Available'
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                context.read<PackageManagementBloc>().add(
                  ToggleTabEvent(tab: 'Sold'),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: state.selectedTab == 'Sold'
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Sold (${state.soldPackageCount})',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: state.selectedTab == 'Sold'
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
