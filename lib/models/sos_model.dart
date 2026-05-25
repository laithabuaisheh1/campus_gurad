import 'package:cloud_firestore/cloud_firestore.dart';

class SosModel {
  final String? docId;
  final String guardId;
  final String guardName;
  final String nationalId;
  final String location;
  final String status; // "active" | "resolved"
  final DateTime? createdAt;
  final DateTime? resolvedAt;

  SosModel({
    this.docId,
    required this.guardId,
    required this.guardName,
    required this.nationalId,
    required this.location,
    required this.status,
    this.createdAt,
    this.resolvedAt,
  });

  factory SosModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return SosModel(
      docId:      doc.id,
      guardId:    map['guardId'] as String? ?? '',
      guardName:  map['guardName'] as String? ?? '',
      nationalId: map['nationalId'] as String? ?? '',
      location:   map['location'] as String? ?? '',
      status:     map['status'] as String? ?? 'active',
      createdAt:  (map['createdAt'] as Timestamp?)?.toDate(),
      resolvedAt: (map['resolvedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'guardId':    guardId,
    'guardName':  guardName,
    'nationalId': nationalId,
    'location':   location,
    'status':     status,
  };

  bool get isActive   => status == 'active';
  bool get isResolved => status == 'resolved';

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!);
    if (diff.inMinutes < 1)  return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24)   return '${diff.inHours} hr ago';
    return '${diff.inDays} days ago';
  }
}