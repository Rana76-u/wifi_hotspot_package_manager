class PackageGeneratorEvent {}

class LoadPackageStatsEvent extends PackageGeneratorEvent {}

class GeneratePackageEvent extends PackageGeneratorEvent {
  final String packageType;

  GeneratePackageEvent({required this.packageType});
}
