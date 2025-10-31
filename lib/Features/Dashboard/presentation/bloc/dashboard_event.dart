abstract class DashboardEvent {}

class LoadDashboardInitialData extends DashboardEvent {}

class LoadSaleSummary extends DashboardEvent {
  final String period;
  LoadSaleSummary({required this.period});
}

class UpdateSelectedPeriod extends DashboardEvent {
  final String period;
  UpdateSelectedPeriod({required this.period});
}
