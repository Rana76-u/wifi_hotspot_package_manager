import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class PackageManagementState {
  final num availablePackageCount;
  final num soldPackageCount;
  final String selectedTab;
  final List<Package> availablePackages;
  final List<Package> soldPackages;
  final bool isLoading;
  final bool isError;

  PackageManagementState({
    required this.availablePackageCount,
    required this.soldPackageCount,
    required this.selectedTab,
    required this.availablePackages,
    required this.soldPackages,
    required this.isLoading,
    required this.isError,
  });

  PackageManagementState copyWith({
    num? availablePackageCount,
    num? soldPackageCount,
    String? selectedTab,
    List<Package>? availablePackages,
    List<Package>? soldPackages,
    bool? isLoading,
    bool? isError,
  }) {
    return PackageManagementState(
      availablePackageCount:
          availablePackageCount ?? this.availablePackageCount,
      soldPackageCount: soldPackageCount ?? this.soldPackageCount,
      selectedTab: selectedTab ?? this.selectedTab,
      availablePackages: availablePackages ?? this.availablePackages,
      soldPackages: soldPackages ?? this.soldPackages,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
    );
  }
}
