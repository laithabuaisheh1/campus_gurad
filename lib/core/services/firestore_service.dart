import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  // دالة تحديث موقع الحارس وإنشاء الـ Collection تلقائياً
  static Future<void> updateGuardLocation({
    required String guardUid,
    required String guardName,
    required double latitude,
    required double longitude,
    required String status,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('guard_locations') // اسم المجموعة
          .doc(guardUid) // استخدام الـ UID لعدم تكرار الحارس
          .set({
            'guardName': guardName,
            'lat': latitude,
            'lng': longitude,
            'status': status,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
      
      print("تم تحديث موقع الحارس بنجاح في الفايربيس!");
    } catch (e) {
      print("خطأ أثناء تحديث الموقع: $e");
    }
  }
}