import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SosService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// إرسال SOS
  Future<void> sendSOS({
    required String guardName,
    required double latitude,
    required double longitude,
    required String location,
  }) async {
    final uid = _auth.currentUser?.uid ?? '';

    await _firestore.collection('sos_alerts').add({
      'guardId': uid,
      'guardName': guardName,
      'latitude': latitude,
      'longitude': longitude,
      'location': location,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// إنهاء الـ alert
  Future<void> resolveAlert(String docId) async {
    await _firestore.collection('sos_alerts').doc(docId).update({
      'status': 'resolved',
      'resolvedAt': FieldValue.serverTimestamp(),
    });
  }

  /// جلب الـ alerts
  Stream<QuerySnapshot> getActiveAlerts() {
    return _firestore
        .collection('sos_alerts')
        .where('status', isEqualTo: 'active')
        .snapshots();
  }
}
