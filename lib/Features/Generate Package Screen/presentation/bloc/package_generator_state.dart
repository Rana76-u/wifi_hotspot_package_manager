import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/domain/entities/stats.dart';

class PackageGeneratorState {
  final bool isLoadingStats;
  final bool isErrorStats;
  final List<Stats> stats;

  PackageGeneratorState({
    required this.isLoadingStats,
    required this.isErrorStats,
    required this.stats,
  });

  PackageGeneratorState copyWith({
    bool? isLoadingStats,
    bool? isErrorStats,
    List<Stats>? stats,
  }) {
    return PackageGeneratorState(
      isLoadingStats: isLoadingStats ?? this.isLoadingStats,
      isErrorStats: isErrorStats ?? this.isErrorStats,
      stats: stats ?? this.stats,
    );
  }
}
