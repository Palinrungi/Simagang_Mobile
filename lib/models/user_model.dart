class UserModel {
  final int id;
  final String name;
  final String email;
  final String? role;
  final InternModel? intern;
  final Map<String, dynamic>? stats;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.intern,
    this.stats,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      intern: json['intern'] != null ? InternModel.fromJson(json['intern']) : null,
      stats: json['stats'],
    );
  }
}

class InternModel {
  final int id;
  final String? institution;
  final String? mentor;
  final String? team;
  final String? status;

  InternModel({
    required this.id,
    this.institution,
    this.mentor,
    this.team,
    this.status,
  });

  factory InternModel.fromJson(Map<String, dynamic> json) {
    return InternModel(
      id: json['id'],
      institution: json['institution'],
      mentor: json['mentor'],
      team: json['team'],
      status: json['status'],
    );
  }
}
