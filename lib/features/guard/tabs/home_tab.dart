// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'package:campus_guard/widgets/feature_card.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/firestore_service.dart'; 

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  StreamSubscription<Position>? _positionStreamSubscription;

  @override
  void initState() {
    super.initState();
    // تشغيل تتبع الموقع تلقائياً بمجرد دخول الحارس إلى الشاشة الرئيسية
    _initLocationTracking();
  }

  // دالة فحص الصلاحيات وبدء التتبع
  Future<void> _initLocationTracking() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. فحص إذا كانت خدمات الموقع مفعّلة في الهاتف
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('خدمات الموقع معطلة في الجهاز');
      return;
    }

    // 2. فحص صلاحيات التطبيق للوصول للموقع
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('تم رفض صلاحيات الموقع');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('صلاحيات الموقع مرفوضة تماماً من إعدادات الهاتف');
      return;
    }

    // 3. إعدادات التتبع (تحديث الموقع عند التحرك لمسافة 5 أمتار بدقة عالية)
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, 
    );

    // 4. الاستماع للموقع وإرساله تلقائياً للفايربيس (ستنشأ الـ Collection تلقائياً)
    _positionStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) {
      
      FirestoreService.updateGuardLocation(
        guardUid: "guard_identity_123", // استبدله لاحقاً بالـ UID الحقيقي للحارس من الـ Firebase Auth
        guardName: "Laith Ahmad",       // استبدله باسم الحارس الحقيقي عند ربط الحسابات
        latitude: position.latitude,
        longitude: position.longitude,
        status: "active",
      );
    });
  }

  // دالة لتحويل حالة الحارس إلى غير متصل عند الخروج
  void _setGuardOffline() {
    _positionStreamSubscription?.cancel();
    FirestoreService.updateGuardLocation(
      guardUid: "guard_identity_123",
      guardName: "Laith Ahmad",
      latitude: 0.0,
      longitude: 0.0,
      status: "offline",
    );
  }

  @override
  void dispose() {
    // إلغاء تتبع الـ Stream وتحويل الحالة لأوفلاين لتجنب تسريب الذاكرة
    _setGuardOffline();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // ── Header / Logo ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/logo.jpeg',
                  width: 48,
                  height: 48,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.security,
                    color: AppColors.primary,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'CAMPUS\nGUARD',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    color: AppColors.black,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // ── Cards ────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // Face ID Card
                FeatureCard(
                  title: 'FACE ID',
                  imagePath: 'assets/images/face_id_bg.jpeg',
                  fallbackIcon: Icons.face_retouching_natural,
                  onTap: () => Navigator.pushNamed(context, '/faceid'),
                ),
                const SizedBox(height: 16),

                // SOS Card
                FeatureCard(
                  title: 'SOS',
                  subtitle: 'CAMPUS EMERGENCY',
                  imagePath: 'assets/images/sos_bg.jpeg',
                  fallbackIcon: Icons.sos,
                  isSOS: true,
                  onTap: () => _showSOSDialog(context),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSOSDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text(
              'Campus Emergency',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to send an emergency alert to the supervisor?',
          style: TextStyle(color: Colors.black54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/sos');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Send Alert', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}