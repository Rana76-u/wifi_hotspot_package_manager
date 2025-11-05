abstract class SalesDataProvider {
  num getTodaySaleCount();
  num getThisWeekSaleCount();
  num getThisMonthSaleCount();

  num getTodaySaleTotalAmount();
  num getThisWeekSaleTotalAmount();
  num getThisMonthSaleTotalAmount();

  String getSelectedPeriod();

  Future<void> onPeriodChanged(String period);
}
