class AttendanceModel {
  final String date;
  final String? checkInTime;
  final String? checkOutTime;
  final String status;

  AttendanceModel({
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      date: json['date'] ?? '',
      checkInTime: json['check_in_time'],
      checkOutTime: json['check_out_time'],
      status: json['status'] ?? 'belum_absen',
    );
  }
}
