class Application {
  final int id;
  final String userId;
  final int scholarshipId;
  final String scholarshipTitle;
  final String createdAt;
  final double gpa;
  final String status;

  Application({
    required this.id,
    required this.userId,
    required this.scholarshipId,
    required this.scholarshipTitle,
    required this.createdAt,
    required this.gpa,
    required this.status,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'],
      userId: json['user_id'],
      scholarshipId: json['scholarship_id'],
      scholarshipTitle:
          json['scholarship_title'] ?? "Beasiswa (No Name)", 
      createdAt: json['created_at'] ?? DateTime.now().toString(),
      gpa: (json['gpa'] as num).toDouble(),
      status: json['status'] ?? 'Pending',
    );
  }
}
