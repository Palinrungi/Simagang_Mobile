class LogbookModel {
  final int id;
  final String date;
  final String activity;
  final List<dynamic>? mentorComments;

  LogbookModel({
    required this.id,
    required this.date,
    required this.activity,
    this.mentorComments,
  });

  factory LogbookModel.fromJson(Map<String, dynamic> json) {
    return LogbookModel(
      id: json['id'],
      date: json['date'],
      activity: json['activity'],
      mentorComments: json['mentor_comments'],
    );
  }
}
