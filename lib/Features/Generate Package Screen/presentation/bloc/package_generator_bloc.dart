import 'package:bloc/bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/data/package_generator_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_state.dart';

class PackageGeneratorBloc
    extends Bloc<PackageGeneratorEvent, PackageGeneratorState> {
  PackageGeneratorBloc()
    : super(
        PackageGeneratorState(
          isLoadingStats: false,
          isErrorStats: false,
          stats: [],
          isLoadingPackage: false,
          isErrorPackage: false,
          package: null,
        ),
      ) {
    on<LoadPackageStatsEvent>(onLoadPackageStatsEvent);
    on<GeneratePackageEvent>(onGeneratePackageEvent);
  }

  void onLoadPackageStatsEvent(LoadPackageStatsEvent event, emit) async {
    // Reset both loading and error states
    emit(state.copyWith(isLoadingStats: true, isErrorStats: false));

    try {
      final stats = await PackageGeneratorDatasource().packageStats();
      emit(state.copyWith(isLoadingStats: false, stats: stats));
    } catch (e) {
      emit(state.copyWith(isLoadingStats: false, isErrorStats: true));
    }
  }

  void onGeneratePackageEvent(GeneratePackageEvent event, emit) async {
    emit(state.copyWith(isLoadingPackage: true, isErrorPackage: false));

    try {
      final package = await PackageGeneratorDatasource().generate(
        event.packageType,
      );
      emit(state.copyWith(isLoadingPackage: false, package: package));
    } catch (e) {
      emit(state.copyWith(isLoadingPackage: false, isErrorPackage: true));
    }
  }
}
