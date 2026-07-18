class SharingSession {
  final int id;
  final String? title;
  final String? sessionDate;
  final String? startTime;
  final String? location;
  final String? description;
  final String? evaluationFormLink;
  final String? documentationPhotoUrl;
  final String? speakerName;
  final String? moderatorName;
  final bool evaluationIsOpen;
  final String? materialStatus;
  final bool isSpeaker;
  final bool isModerator;

  SharingSession({
    required this.id,
    this.title,
    this.sessionDate,
    this.startTime,
    this.location,
    this.description,
    this.evaluationFormLink,
    this.documentationPhotoUrl,
    this.speakerName,
    this.moderatorName,
    this.evaluationIsOpen = false,
    this.materialStatus,
    this.isSpeaker = false,
    this.isModerator = false,
  });

  factory SharingSession.fromJson(Map<String, dynamic> json) {
    return SharingSession(
      id: json['id'],
      title: json['title'],
      sessionDate: json['session_date'],
      startTime: json['start_time'],
      location: json['location'],
      description: json['description'],
      evaluationFormLink: json['evaluation_form_link'],
      documentationPhotoUrl: json['documentation_photo_url'],
      speakerName: json['speaker_name'],
      moderatorName: json['moderator_name'],
      evaluationIsOpen: json['evaluation_is_open'] ?? false,
      materialStatus: json['material_status'],
      isSpeaker: json['is_speaker'] ?? false,
      isModerator: json['is_moderator'] ?? false,
    );
  }
}
