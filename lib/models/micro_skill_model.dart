class MicroSkillModel {
  final int id;
  final String title;
  final String description;
  final String evidence;
  final String status;
  final String createdAt;

  MicroSkillModel({
    required this.id,
    required this.title,
    required this.description,
    required this.evidence,
    required this.status,
    required this.createdAt,
  });

  factory MicroSkillModel.fromJson(Map<String, dynamic> json) {
    return MicroSkillModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      evidence: json['evidence'],
      status: json['status'],
      createdAt: json['created_at'],
    );
  }
}
