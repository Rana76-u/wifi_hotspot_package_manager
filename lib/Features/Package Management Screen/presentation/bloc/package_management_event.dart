abstract class PackageManagementEvent {}

class LoadPackageManagementInitialData extends PackageManagementEvent {}

class FetchAvailablePackagesEvent extends PackageManagementEvent {}

class FetchSoldPackagesEvent extends PackageManagementEvent {}

class ToggleTabEvent extends PackageManagementEvent {
  final String tab;

  ToggleTabEvent({required this.tab});
}
