import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class PackageManagementState {
  final num availablePackageCount;
  final num soldPackageCount;
  final String selectedTab;
  final List<Package> availablePackages;
  final List<Package> soldPackages;
  final bool isRefreshing;
  final bool isError;
  final bool isLoadingAvailablePackages;
  final bool isLoadingSoldPackages;
  final bool isAddingOrUpdatingPackage;
  final String packageAddingOrUpdatingError;
  final String packageDeletingError;
  final int limit;
  final int offset;
  final bool isLoadingMore;
  final bool hasReachedMax;

  PackageManagementState({
    required this.availablePackageCount,
    required this.soldPackageCount,
    required this.selectedTab,
    required this.availablePackages,
    required this.soldPackages,
    required this.isRefreshing,
    required this.isError,
    required this.isLoadingAvailablePackages,
    required this.isLoadingSoldPackages,
    required this.isAddingOrUpdatingPackage,
    required this.packageAddingOrUpdatingError,
    required this.packageDeletingError,
    required this.limit,
    required this.offset,
    required this.isLoadingMore,
    required this.hasReachedMax,
  });

  PackageManagementState copyWith({
    num? availablePackageCount,
    num? soldPackageCount,
    String? selectedTab,
    List<Package>? availablePackages,
    List<Package>? soldPackages,
    bool? isRefreshing,
    bool? isError,
    bool? isLoadingAvailablePackages,
    bool? isLoadingSoldPackages,
    bool? isAddingOrUpdatingPackage,
    String? packageAddingOrUpdatingError,
    String? packageDeletingError,
    int? limit,
    int? offset,
    bool? isLoadingMore,
    bool? hasReachedMax,
  }) {
    return PackageManagementState(
      availablePackageCount:
          availablePackageCount ?? this.availablePackageCount,
      soldPackageCount: soldPackageCount ?? this.soldPackageCount,
      selectedTab: selectedTab ?? this.selectedTab,
      availablePackages: availablePackages ?? this.availablePackages,
      soldPackages: soldPackages ?? this.soldPackages,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isError: isError ?? this.isError,
      isLoadingAvailablePackages:
          isLoadingAvailablePackages ?? this.isLoadingAvailablePackages,
      isLoadingSoldPackages:
          isLoadingSoldPackages ?? this.isLoadingSoldPackages,
      isAddingOrUpdatingPackage:
          isAddingOrUpdatingPackage ?? this.isAddingOrUpdatingPackage,
      packageAddingOrUpdatingError:
          packageAddingOrUpdatingError ?? this.packageAddingOrUpdatingError,
      packageDeletingError: packageDeletingError ?? this.packageDeletingError,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}
