import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:campus_guard/core/constants/colors.dart';
import 'package:campus_guard/core/services/sos_service.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  final SosService _sosService = SosService();
  bool _isSending = false;

  // متغيرات لتخزين بيانات الحارس الحالية للعرض في الواجهة
  final String _currentGuardName = "Main Guard";
  String _currentLocationText = "Fetching GPS...";

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // جلب الموقع المبدئي فور فتح الشاشة لتحديث النص في الواجهة
    _determineInitialLocation();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // دالة لجلب الموقع الجغرافي الحقيقي من الـ GPS
  Future<Position> _getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  void _determineInitialLocation() async {
    try {
      Position position = await _getLocation();
      if (mounted) {
        setState(() {
          _currentLocationText =
              "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentLocationText = "Location Error";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'SOS Emergency',
          style: TextStyle(
            color: AppColors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Top: Alarm icon + SOS text ─────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _pulseAnim,
                    child: CustomPaint(
                      size: const Size(160, 160),
                      painter: _AlarmPainter(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'SOS',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'SOS ALERT!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(thickness: 1, color: Colors.black12),

            // ── Middle: Guard info (عرض البيانات الحية هنا) ─────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Guard Name', _currentGuardName),
                  const SizedBox(height: 14),
                  _buildInfoRow('Time', 'Emergency Active'),
                  const SizedBox(height: 14),
                  _buildInfoRow('Location', _currentLocationText),
                ],
              ),
            ),

            // ── Bottom: Action buttons ─────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: Row(
                children: [
                  // Send Backup Button
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSending
                            ? null
                            : () => _handleSendBackup(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.black,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _isSending
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Send Backup',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Dismiss Alert Button
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _handleDismiss(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Dismiss Alert',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 17,
          color: AppColors.black,
          height: 1.4,
        ),
        children: [
          TextSpan(
            text: '$label:  ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(fontWeight: FontWeight.normal),
          ),
        ],
      ),
    );
  }

  // دالة ذكية لتحديد اسم المبنى داخل الجامعة بناءً على الإحداثيات
  String _getCampusBuildingName(double lat, double lng) {
    // إحداثيات تقريبية لمباني الجامعة (كمثال ويمكنك تعديل الأرقام لتطابق جامعتك)
    // يمكنك إضافة مباني أخرى بنفس الطريقة

    // مثال: مبنى الـ IT
    double itLat = 31.2680;
    double itLng = 35.7280;

    // حساب المسافة التقريبية (إذا كان قريب جداً من المبنى بحدود معينة)
    double distanceToIT = Geolocator.distanceBetween(lat, lng, itLat, itLng);

    if (distanceToIT < 100) {
      // أقل من 100 متر
      return "IT Building";
    } else {
      return "Main Campus (Lat: ${lat.toStringAsFixed(3)}, Lng: ${lng.toStringAsFixed(3)})";
    }
  }

  void _handleSendBackup(BuildContext context) async {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Send SOS Alert',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to send an emergency alert with your current location?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // إغلاق صندوق التأكيد

              setState(() {
                _isSending = true;
              });

              try {
                // أولاً: جلب الإحداثيات الرقمية من الـ GPS
                final position = await _getLocation();

                // ثانياً: استخدام بكج geocoding لتحويل الإحداثيات إلى عنوان نصي مقروء تلقائياً
                String calculatedLocation = "Unknown Location";
                try {
                  List<Placemark> placemarks = await placemarkFromCoordinates(
                    position.latitude,
                    position.longitude,
                  );

                  if (placemarks.isNotEmpty) {
                    Placemark place = placemarks.first;
                    // تركيب العنوان من اسم المبنى/الشارع والمنطقة المكتشفة
                    calculatedLocation =
                        "${place.name ?? ''}, ${place.street ?? ''}, ${place.subLocality ?? ''}"
                            .trim();

                    // تنظيف النص في حال وجود فواصل زائدة
                    if (calculatedLocation.startsWith(',')) {
                      calculatedLocation = calculatedLocation
                          .substring(1)
                          .trim();
                    }
                  }
                } catch (e) {
                  // احتياط في حال لم تتوفر شبكة لتحويل الاسم، يرسل الإحداثيات كبديل لضمان الأمان
                  calculatedLocation =
                      "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}";
                }

                // ثالثاً: جلب اسم الحارس الفعلي من الـ Auth (أو إرسال الـ UID كاسم مؤقتاً)
                String actualGuardName = "Guard";
                final currentUser = FirebaseAuth.instance.currentUser;
                if (currentUser != null) {
                  // يمكنك جلب الاسم من الـ Firestore أو استخدام الـ Email/UID مؤقتاً هنا
                  actualGuardName =
                      currentUser.displayName ??
                      "Guard (${currentUser.uid.substring(0, 5)})";
                }

                // رابعاً: إرسال البيانات كاملة والذكية للفايربيس
                await _sosService.sendSOS(
                  guardName: actualGuardName,
                  latitude: position.latitude,
                  longitude: position.longitude,
                  location:
                      calculatedLocation, // الاسم النصي المقروء المجلوب من الخرائط
                );

                if (mounted) {
                  setState(() {
                    _currentLocationText = calculatedLocation;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🚨 SOS Sent Successfully!'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(' Error: ${e.toString()}'),
                      backgroundColor: Colors.black87,
                    ),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() {
                    _isSending = false;
                  });
                }
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _handleDismiss(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: Colors.grey),
            SizedBox(width: 8),
            Text(
              'Dismiss Alert',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to dismiss this alert?',
          style: TextStyle(color: Colors.black54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Dismiss', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _AlarmPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;

    final bellRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 10), width: 80, height: 60),
      const Radius.circular(30),
    );
    canvas.drawRRect(bellRect, paint);

    final domePath = Path()
      ..addArc(
        Rect.fromCenter(center: Offset(cx, cy + 10), width: 80, height: 80),
        3.14159,
        3.14159,
      );
    canvas.drawPath(domePath, paint);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 44), width: 90, height: 14),
        const Radius.circular(7),
      ),
      paint,
    );

    final rayPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final rays = [
      [cx - 52, cy - 10, cx - 38, cy - 4],
      [cx + 52, cy - 10, cx + 38, cy - 4],
      [cx - 46, cy - 28, cx - 34, cy - 18],
      [cx + 46, cy - 28, cx + 34, cy - 18],
      [cx - 28, cy - 48, cx - 20, cy - 34],
      [cx + 28, cy - 48, cx + 20, cy - 34],
      [cx, cy - 54, cx, cy - 38],
    ];

    for (final r in rays) {
      canvas.drawLine(Offset(r[0], r[1]), Offset(r[2], r[3]), rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
