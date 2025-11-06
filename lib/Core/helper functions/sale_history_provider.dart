import 'package:wifi_hotspot_package_manager/Shared/Entities/package.dart';

abstract class SaleHistoryDataProvider {
  bool isLoading();
  String getSelectedPeriod();
  int packageCount();
  List<Package> getSoldPackages();
  Future<void> onPeriodChanged(String period);
}
