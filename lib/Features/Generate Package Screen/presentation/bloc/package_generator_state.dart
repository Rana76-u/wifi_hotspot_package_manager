import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/domain/entities/stats.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

class PackageGeneratorState {
  final bool isLoadingStats;
  final bool isErrorStats;
  final List<Stats> stats;
  final bool isLoadingPackage;
  final bool isErrorPackage;
  final Package? package;

  PackageGeneratorState({
    required this.isLoadingStats,
    required this.isErrorStats,
    required this.stats,
    required this.isLoadingPackage,
    required this.isErrorPackage,
    this.package,
  });

  PackageGeneratorState copyWith({
    bool? isLoadingStats,
    bool? isErrorStats,
    List<Stats>? stats,
    bool? isLoadingPackage,
    bool? isErrorPackage,
    Package? package,
  }) {
    return PackageGeneratorState(
      isLoadingStats: isLoadingStats ?? this.isLoadingStats,
      isErrorStats: isErrorStats ?? this.isErrorStats,
      stats: stats ?? this.stats,
      isLoadingPackage: isLoadingPackage ?? this.isLoadingPackage,
      isErrorPackage: isErrorPackage ?? this.isErrorPackage,
      package: package ?? this.package,
    );
  }
}
