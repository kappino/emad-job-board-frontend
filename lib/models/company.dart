class Company {
  final int id;
  final String name;
  final String email;
  final DateTime createdAt;

  const Company({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}
