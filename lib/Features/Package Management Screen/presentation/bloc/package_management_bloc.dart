import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/data/package_management_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_state.dart';
import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';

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
          isRefreshing: false,
          isError: false,
          isLoadingAvailablePackages: false,
          isLoadingSoldPackages: false,
          isAddingOrUpdatingPackage: false,
          packageAddingOrUpdatingError: '',
          packageDeletingError: '',
          //TODO: Change the limit here
          limit: 5,
          offset: 0,
          isLoadingMore: false,
          hasReachedMax: false,
        ),
      ) {
    on<LoadPackageManagementInitialData>(_loadPackageManagementInitialData);
    on<ToggleTabEvent>(_toggleTab);
    on<FetchPackagesEvent>(_fetchPackages);
    on<AddPackageEvent>(_addPackage);
    on<UpdatePackageEvent>(_updatePackage);
    on<DeletePackageEvent>(_deletePackage);
    on<RestorePackageEvent>(_restorePackage);
    on<LoadMorePackagesEvent>(_loadMorePackages);
  }

  Future<void> _loadPackageManagementInitialData(
    LoadPackageManagementInitialData event,
    Emitter<PackageManagementState> emit,
  ) async {
    await _fetchPackageCounts(event, emit);
    // TODO: Change the limit here
    await _fetchPackages(
      FetchPackagesEvent(tab: 'Available', limit: 5, offset: 0),
      emit,
    );
    emit(state.copyWith(selectedTab: 'Available', limit: 5, offset: 0));
  }

  Future<void> _loadMorePackages(
    LoadMorePackagesEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    // Don't load if already loading or reached max
    if (state.isLoadingMore || state.hasReachedMax) return;

    emit(state.copyWith(isLoadingMore: true));

    //TODO: remove this delay
    await Future.delayed(const Duration(seconds: 3));

    try {
      final newOffset = state.offset + state.limit;
      final packages = await PackageManagementDataSource().fetchPackages(
        event.tab,
        state.limit,
        newOffset,
      );

      // If we got less packages than limit, we've reached the end
      final hasReachedMax = packages.length < state.limit;

      if (event.tab == 'Available') {
        emit(
          state.copyWith(
            isLoadingMore: false,
            availablePackages: [...state.availablePackages, ...packages],
            offset: newOffset,
            hasReachedMax: hasReachedMax,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoadingMore: false,
            soldPackages: [...state.soldPackages, ...packages],
            offset: newOffset,
            hasReachedMax: hasReachedMax,
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _fetchPackageCounts(
    PackageManagementEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    emit(state.copyWith(isRefreshing: true));
    try {
      final availableCount = await PackageManagementDataSource()
          .fetchPackageCounts('Available');
      final soldCount = await PackageManagementDataSource().fetchPackageCounts(
        'Sold',
      );
      emit(
        state.copyWith(
          isRefreshing: false,
          availablePackageCount: availableCount,
          soldPackageCount: soldCount,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isRefreshing: false, isError: true));
    }
  }

  Future<void> _fetchPackages(
    FetchPackagesEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    if (event.tab == 'Available') {
      emit(state.copyWith(isLoadingAvailablePackages: true));
    } else {
      emit(state.copyWith(isLoadingSoldPackages: true));
    }
    try {
      final packages = await PackageManagementDataSource().fetchPackages(
        event.tab,
        event.limit,
        event.offset,
      );
      emit(
        state.copyWith(
          isLoadingAvailablePackages: false,
          isLoadingSoldPackages: false,
          availablePackages: event.tab == 'Available' ? packages : [],
          soldPackages: event.tab == 'Sold' ? packages : [],
          limit: event.limit,
          offset: event.offset,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingAvailablePackages: false,
          isLoadingSoldPackages: false,
          isError: true,
        ),
      );
    }
  }

  Future<void> _toggleTab(
    ToggleTabEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedTab: event.tab,
        limit: 20,
        offset: 0,
        isLoadingMore: false,
        hasReachedMax: false,
      ),
    );
    await _fetchPackages(
      FetchPackagesEvent(tab: event.tab, limit: state.limit, offset: 0),
      emit,
    );
  }

  Future<void> _addPackage(
    AddPackageEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isAddingOrUpdatingPackage: true,
          packageAddingOrUpdatingError: '',
        ),
      );
      final response = await PackageManagementDataSource().addPackage(
        event.package,
      );
      if (response[0]['success'] == true) {
        final package = Package(
          id: response[0]['package_id'],
          name: event.package.name,
          code: event.package.code,
          activeTime: event.package.activeTime,
          validity: event.package.validity,
          loginLink: event.package.loginLink,
          price: event.package.price,
        );
        emit(
          state.copyWith(
            isAddingOrUpdatingPackage: false,
            packageAddingOrUpdatingError: '',
            availablePackages: [package, ...state.availablePackages],
            availablePackageCount: state.availablePackageCount + 1,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isAddingOrUpdatingPackage: false,
            packageAddingOrUpdatingError: response[0]['message'],
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      emit(
        state.copyWith(
          isAddingOrUpdatingPackage: false,
          packageAddingOrUpdatingError: 'An internal error occurred',
        ),
      );
    }
  }

  Future<void> _updatePackage(
    UpdatePackageEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isAddingOrUpdatingPackage: true,
          packageAddingOrUpdatingError: '',
        ),
      );
      final response = await PackageManagementDataSource().updatePackage(
        event.package,
      );
      if (response[0]['success'] == true) {
        emit(
          state.copyWith(
            isAddingOrUpdatingPackage: false,
            packageAddingOrUpdatingError: '',
            availablePackages: state.availablePackages
                .map(
                  (package) =>
                      package.id == event.package.id ? event.package : package,
                )
                .toList(),
          ),
        );
      } else {
        emit(
          state.copyWith(
            isAddingOrUpdatingPackage: false,
            packageAddingOrUpdatingError: response[0]['message'],
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      emit(
        state.copyWith(
          isAddingOrUpdatingPackage: false,
          packageAddingOrUpdatingError: 'An internal error occurred',
        ),
      );
    }
  }

  Future<void> _deletePackage(
    DeletePackageEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isLoadingAvailablePackages: true,
          packageDeletingError: '',
        ),
      );
      final response = await PackageManagementDataSource().deletePackage(
        event.id,
      );
      if (response[0]['success'] == true) {
        emit(
          state.copyWith(
            isLoadingAvailablePackages: false,
            packageDeletingError: '',
            availablePackages: state.availablePackages
                .where((package) => package.id != event.id)
                .toList(),
            availablePackageCount: state.availablePackageCount - 1,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoadingAvailablePackages: false,
            packageDeletingError: response[0]['message'],
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingAvailablePackages: false,
          packageDeletingError: 'Failed to delete package. Please try again.',
        ),
      );
    }
  }

  Future<void> _restorePackage(
    RestorePackageEvent event,
    Emitter<PackageManagementState> emit,
  ) async {
    try {
      emit(state.copyWith(isLoadingSoldPackages: true));
      final response = await PackageManagementDataSource().restorePackage(
        event.id,
      );
      if (response[0]['success'] == true) {
        emit(
          state.copyWith(
            isLoadingSoldPackages: false,
            soldPackages: state.soldPackages
                .where((package) => package.id != event.id)
                .toList(),
            soldPackageCount: state.soldPackageCount - 1,
            availablePackageCount: state.availablePackageCount + 1,
          ),
        );

        if (event.context.mounted) {
          CustomSnackBar.show(
            context: event.context,
            message: 'Package restored successfully',
            type: SnackBarType.success,
          );
        }
      } else {
        emit(state.copyWith(isLoadingSoldPackages: false));

        if (event.context.mounted) {
          CustomSnackBar.show(
            context: event.context,
            message: response[0]['message'],
            type: SnackBarType.failure,
          );
        }
      }
    } catch (e) {
      emit(state.copyWith(isLoadingSoldPackages: false));

      if (event.context.mounted) {
        CustomSnackBar.show(
          context: event.context,
          message: 'Failed to restore package. Please try again.',
          type: SnackBarType.failure,
        );
      }
    }
  }
}
