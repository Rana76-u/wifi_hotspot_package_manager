import 'package:flutter/cupertino.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

abstract class PackageManagementEvent {}

class LoadPackageManagementInitialData extends PackageManagementEvent {}

class FetchPackagesEvent extends PackageManagementEvent {
  final String tab;
  final int limit;
  final int offset;

  FetchPackagesEvent({
    required this.tab,
    required this.limit,
    required this.offset,
  });
}

class LoadMorePackagesEvent extends PackageManagementEvent {
  final String tab;

  LoadMorePackagesEvent({required this.tab});
}

class ToggleTabEvent extends PackageManagementEvent {
  final String tab;

  ToggleTabEvent({required this.tab});
}

class AddPackageEvent extends PackageManagementEvent {
  final Package package;

  AddPackageEvent({required this.package});
}

class UpdatePackageEvent extends PackageManagementEvent {
  final Package package;

  UpdatePackageEvent({required this.package});
}

class DeletePackageEvent extends PackageManagementEvent {
  final String id;

  DeletePackageEvent({required this.id});
}

class RestorePackageEvent extends PackageManagementEvent {
  final BuildContext context;
  final String id;

  RestorePackageEvent({required this.context, required this.id});
}
