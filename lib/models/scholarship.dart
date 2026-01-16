class Scholarship {
  final int id;
  final String title;
  final String description;
  final int quota;
  final int amount;

  Scholarship({
    required this.id,
    required this.title,
    required this.description,
    required this.quota,
    required this.amount,
  });

  factory Scholarship.fromJson(Map<String, dynamic> json) {
    return Scholarship(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      quota: json['quota'],
      amount: json['amount'],
    );
  }
}
