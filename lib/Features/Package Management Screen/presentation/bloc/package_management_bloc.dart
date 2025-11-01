import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/data/package_management_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_state.dart';

class PackageManagementBloc
    extends Bloc<PackageManagementEvent, PackageManagementState> {
  PackageManagementBloc()
    : super(
        PackageManagementState(
          availablePackageCount: 0,
          soldPackageCount: 0,
          selectedTab: 'Available',
          availablePackages: [],
          soldPackages: [],
          isLoading: false,
          isError: false,
        ),
      ) {
    on<LoadPackageManagementInitialData>(_loadPackageManagementInitialData);
    on<ToggleTabEvent>(_toggleTab);
  }

  Future<void> _loadPackageManagementInitialData(
    LoadPackageManagementInitialData event,
    Emitter<PackageManagementState> emit,
  ) async {
    await _fetchPackageCounts(event, emit);
    await _fetchPackages(event, emit);
  }

  Future<void> _fetchPackageCounts(
    PackageManagementEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final availableCount = await PackageManagementDataSource()
          .fetchPackageCounts('Available');
      final soldCount = await PackageManagementDataSource().fetchPackageCounts(
        'Sold',
      );
      emit(
        state.copyWith(
          isLoading: false,
          availablePackageCount: availableCount,
          soldPackageCount: soldCount,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, isError: true));
    }
  }

  Future<void> _fetchPackages(
    PackageManagementEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final availablePackages = await PackageManagementDataSource()
          .fetchPackages('Available');
      final soldPackages = await PackageManagementDataSource().fetchPackages(
        'Sold',
      );
      emit(
        state.copyWith(
          isLoading: false,
          availablePackages: availablePackages,
          soldPackages: soldPackages,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, isError: true));
    }
  }

  Future<void> _toggleTab(
    ToggleTabEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    emit(state.copyWith(selectedTab: event.tab));
  }
}
