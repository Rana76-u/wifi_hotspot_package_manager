class Package {
  final String? id;
  final String name;
  final String code;
  final int activeTime;
  final int validity;
  final String loginLink;
  final double price;
  final String? soldById;
  final String? soldByName;
  final String? soldAt;

  Package({
    this.id,
    required this.name,
    required this.code,
    required this.activeTime,
    required this.validity,
    required this.loginLink,
    required this.price,
    this.soldById,
    this.soldByName,
    this.soldAt,
  });
}
