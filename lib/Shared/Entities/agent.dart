class Agent {
  final String id;
  final String name;
  final String phone;
  final String password;
  final String role;

  Agent({
    required this.id,
    required this.name,
    required this.phone,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'p_id': id,
      'p_name': name,
      'p_phone': phone,
      'p_password': password,
    };
  }
}
