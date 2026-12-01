class Application {
  final int id;
  final int jobId;
  final String firstName;
  final String lastName;
  final String email;
  final String cvOriginalName;
  final DateTime createdAt;

  const Application({
    required this.id,
    required this.jobId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.cvOriginalName,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  factory Application.fromJson(Map<String, dynamic> json) => Application(
    id: json['id'] as int,
    jobId: json['job_id'] as int,
    firstName: json['first_name'] as String,
    lastName: json['last_name'] as String,
    email: json['email'] as String,
    cvOriginalName: json['cv_original_name'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}
