import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduleModel {
  final String? docId;
  final String nationalId;
  final String guardName;
  final String area;
  final String shift;
  final String date;
  final String day;
  final String? note;
  final DateTime? createdAt;

  ScheduleModel({
    this.docId,
    required this.nationalId,
    required this.guardName,
    required this.area,
    required this.shift,
    required this.date,
    required this.day,
    this.note,
    this.createdAt,
  });

  factory ScheduleModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return ScheduleModel(
      docId:      doc.id,
      nationalId: map['nationalId'] as String? ?? '',
      guardName:  map['guardName'] as String? ?? '',
      area:       map['area'] as String? ?? '',
      shift:      map['shift'] as String? ?? '',
      date:       map['date'] as String? ?? '',
      day:        map['day'] as String? ?? '',
      note:       map['note'] as String?,
      createdAt:  (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'nationalId': nationalId,
    'guardName':  guardName,
    'area':       area,
    'shift':      shift,
    'date':       date,
    'day':        day,
    'note':       note ?? '',
  };

  bool get isToday => day == 'Today';
}