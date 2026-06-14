import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:camera/camera.dart';

import '../../core/constants/colors.dart';
import 'web_camera_helper.dart';

const String kApiBase = kIsWeb
    ? 'http://localhost:5000'
    : 'http://10.0.2.2:5000';

class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen>
    with TickerProviderStateMixin {
  // ── Animations ────────────────────────────────────────────
  late final AnimationController _pulseController;
  late final AnimationController _scanController;
  late final AnimationController _dotController;
  late final Animation<double> _pulseAnim;
  late final Animation<double> _scanAnim;
  late final Animation<double> _dotAnim;

  _ScanState _scanState = _ScanState.idle;
  Map<String, dynamic>? _resultInfo;

  // ── Cameras ───────────────────────────────────────────
  final WebCameraHelper _webCamera = WebCameraHelper();
  String? _webViewId;
  CameraController? _androidCameraController;
  bool _cameraReady = false;

  // ── Cached Widgets (لتجنب إعادة الإنشاء في كل Rebuild) ──
  late final List<Widget> _cornerBrackets;
  late final Widget _scanLineChild;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initCachedWidgets();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      if (kIsWeb) {
        _initWebCamera();
      } else {
        _initAndroidCamera();
      }
    });
  }

  void _initCachedWidgets() {
    // 4. تخزين الأقواس الزاوية مرة واحدة لمنع تكرار إنشائها
    const double bracketSize = 30;
    const double bracketOffset = 10.0;

    _cornerBrackets = [
      Positioned(
        top: bracketOffset,
        left: bracketOffset,
        child: _Bracket(
          size: bracketSize,
          corner: 'tl',
          state: () => _scanState,
        ),
      ),
      Positioned(
        top: bracketOffset,
        right: bracketOffset,
        child: _Bracket(
          size: bracketSize,
          corner: 'tr',
          state: () => _scanState,
        ),
      ),
      Positioned(
        bottom: bracketOffset,
        left: bracketOffset,
        child: _Bracket(
          size: bracketSize,
          corner: 'bl',
          state: () => _scanState,
        ),
      ),
      Positioned(
        bottom: bracketOffset,
        right: bracketOffset,
        child: _Bracket(
          size: bracketSize,
          corner: 'br',
          state: () => _scanState,
        ),
      ),
    ];

    // جزء ثابت يمرر كـ child للـ AnimatedBuilder الخاص بخط المسح
    _scanLineChild = Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0),
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }

  void _initAnimations() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _scanAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );

    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _dotAnim = Tween<double>(begin: 0.3, end: 1.0).animate(_dotController);
  }

  void _initWebCamera() {
    _webCamera.init(
      onReady: (viewId) {
        if (!mounted) return;
        setState(() {
          _webViewId = viewId;
          _cameraReady = true;
        });
      },
    );
  }

  Future<void> _initAndroidCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      // 6. استخدام ResolutionPreset.medium لتحسين الجودة على الهواتف الحقيقية
      _androidCameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _androidCameraController!.initialize();
      if (!mounted) return;
      setState(() => _cameraReady = true);
    } catch (e) {
      debugPrint('Android Camera error: $e');
    }
  }

  Future<void> _startScan() async {
    // 1. تصحيح الفحص ليعمل على الويب بدون التحقق من وجود كنترولر أندرويد
    if (!_cameraReady) return;

    setState(() {
      _scanState = _ScanState.scanning;
      _resultInfo = null;
    });
    _scanController.repeat();

    try {
      List<int> bytes;

      if (kIsWeb) {
        bytes = await _webCamera.captureFrame();
      } else {
        if (_androidCameraController == null) return;
        final XFile imageFile = await _androidCameraController!.takePicture();
        bytes = await imageFile.readAsBytes();
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$kApiBase/predict'),
      );
      request.files.add(
        http.MultipartFile.fromBytes('image', bytes, filename: 'face.jpg'),
      );

      final streamed = await request.send().timeout(const Duration(seconds: 8));
      final response = await http.Response.fromStream(streamed);

      if (!mounted) return;
      _stopScanAnimation();

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final faces = data['faces'] as List?;

        if (faces != null &&
            faces.isNotEmpty &&
            faces[0]['name'] != 'Unknown') {
          setState(() {
            _scanState = _ScanState.success;
            _resultInfo = faces[0];
          });
        } else {
          setState(() => _scanState = _ScanState.failed);
        }
      } else {
        setState(() => _scanState = _ScanState.failed);
      }
    } catch (e) {
      if (mounted) {
        _stopScanAnimation();
        setState(() => _scanState = _ScanState.failed);
      }
      debugPrint('Error during scan: $e');
    }
  }

  void _stopScanAnimation() {
    _scanController.stop();
    _scanController.reset();
  }

  void _reset() => setState(() {
    _scanState = _ScanState.idle;
    _resultInfo = null;
  });

  @override
  void dispose() {
    _pulseController.dispose();
    _scanController.dispose();
    _dotController.dispose();
    _androidCameraController?.dispose();
    if (kIsWeb) _webCamera.dispose();
    super.dispose();
  }

  Color _borderColor() {
    switch (_scanState) {
      case _ScanState.idle:
      case _ScanState.scanning:
        return AppColors.primary;
      case _ScanState.success:
        return Colors.greenAccent;
      case _ScanState.failed:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentBorderColor = _borderColor();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'FACE ID',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 5. استخدام const مع كل الوجوه الثابتة لمنع الـ Rebuild
          const SizedBox(height: 12),
          const Text(
            'Facial Recognition',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              letterSpacing: 2,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: Center(
              child: ScaleTransition(
                // 2. استخدام const AlwaysStoppedAnimation(1.0) بدلاً من إنشاء Tween جديد في كل Rebuild
                scale: _scanState == _ScanState.idle
                    ? _pulseAnim
                    : const AlwaysStoppedAnimation<double>(1.0),
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 240,
                          height: 240,
                          child: _cameraReady
                              ? (kIsWeb
                                    ? HtmlElementView(viewType: _webViewId!)
                                    : CameraPreview(_androidCameraController!))
                              : Container(
                                  color: const Color(0xFF1A1A1A),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: currentBorderColor.withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                        ),
                      ),
                      Container(
                        width: 244,
                        height: 244,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: currentBorderColor.withValues(alpha: 0.6),
                            width: 2.5,
                          ),
                        ),
                      ),
                      if (_scanState == _ScanState.scanning)
                        // 3. تحسين الـ AnimatedBuilder عبر تمرير الـ child مسبقاً لمنع إعادة بناء الـ Container داخله
                        AnimatedBuilder(
                          animation: _scanAnim,
                          child: _scanLineChild,
                          builder: (_, child) => Positioned(
                            top: 20 + (_scanAnim.value * 200),
                            left: 20,
                            right: 20,
                            child: child!,
                          ),
                        ),
                      if (_scanState == _ScanState.success ||
                          _scanState == _ScanState.failed)
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                (_scanState == _ScanState.success
                                        ? Colors.green
                                        : Colors.red)
                                    .withValues(alpha: 0.35),
                          ),
                          child: Icon(
                            _scanState == _ScanState.success
                                ? Icons.check_circle_outline
                                : Icons.cancel_outlined,
                            color: currentBorderColor,
                            size: 80,
                          ),
                        ),
                      ..._cornerBrackets,
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_scanState == _ScanState.success && _resultInfo != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.greenAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon: Icons.person,
                      text: _resultInfo!['name'] ?? 'N/A',
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.badge,
                      text: _resultInfo!['student_id'] ?? 'N/A',
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.school,
                      text: _resultInfo!['major'] ?? 'N/A',
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: _StatusWidget(scanState: _scanState, dotAnim: _dotAnim),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 0, 40, 50),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _scanState == _ScanState.scanning
                    ? null
                    : _scanState == _ScanState.failed
                    ? _reset
                    : _startScan,
                icon: Icon(_buttonIcon()),
                label: Text(
                  _buttonLabel(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _scanState == _ScanState.failed
                      ? Colors.grey.shade800
                      : AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
                  disabledForegroundColor: Colors.white54,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _buttonIcon() {
    switch (_scanState) {
      case _ScanState.idle:
        return Icons.face_retouching_natural;
      case _ScanState.scanning:
        return Icons.hourglass_top;
      case _ScanState.success:
        return Icons.check_circle;
      case _ScanState.failed:
        return Icons.refresh;
    }
  }

  String _buttonLabel() {
    switch (_scanState) {
      case _ScanState.idle:
        return 'Start Face Scan';
      case _ScanState.scanning:
        return 'Scanning...';
      case _ScanState.success:
        return 'Verified!';
      case _ScanState.failed:
        return 'Try Again';
    }
  }
}

enum _ScanState { idle, scanning, success, failed }

// ── 7. فصل الـ Widgets لتنظيف ملف الـ build() الرئيسي ──────────────────

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.greenAccent, size: 16),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _StatusWidget extends StatelessWidget {
  final _ScanState scanState;
  final Animation<double> dotAnim;

  const _StatusWidget({required this.scanState, required this.dotAnim});

  @override
  Widget build(BuildContext context) {
    switch (scanState) {
      case _ScanState.idle:
        return const Text(
          'Position your face and press Scan',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        );
      case _ScanState.scanning:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Scanning',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(width: 6),
            AnimatedBuilder(
              animation: dotAnim,
              builder: (_, _) => Row(
                children: List.generate(
                  3,
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Opacity(
                      opacity: i == 0
                          ? dotAnim.value
                          : i == 1
                          ? (1 - dotAnim.value) * 0.7 + 0.3
                          : dotAnim.value * 0.5 + 0.3,
                      child: const CircleAvatar(
                        radius: 3,
                        backgroundColor: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      case _ScanState.success:
        return const Text(
          '✓  Identity Verified',
          style: TextStyle(
            color: Colors.greenAccent,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        );
      case _ScanState.failed:
        return const Text(
          '✗  Face Not Recognized',
          style: TextStyle(
            color: Colors.redAccent,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        );
    }
  }
}

class _Bracket extends StatelessWidget {
  final double size;
  final String corner;
  final ValueGetter<_ScanState> state;

  const _Bracket({
    required this.size,
    required this.corner,
    required this.state,
  });

  Color _borderColor(_ScanState scanState) {
    switch (scanState) {
      case _ScanState.idle:
      case _ScanState.scanning:
        return AppColors.primary;
      case _ScanState.success:
        return Colors.greenAccent;
      case _ScanState.failed:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    // الأقواس تستمع لحالة السيرفر والمسح لتلوين الحواف ديناميكياً
    final currentState = state();
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BracketPainter(_borderColor(currentState), corner),
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;
  final String corner;

  _BracketPainter(this.color, this.corner);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    final path = Path();
    switch (corner) {
      case 'tl':
        path.moveTo(size.width, 0);
        path.lineTo(0, 0);
        path.lineTo(0, size.height);
        break;
      case 'tr':
        path.moveTo(0, 0);
        path.lineTo(size.width, 0);
        path.lineTo(size.width, size.height);
        break;
      case 'bl':
        path.moveTo(0, 0);
        path.lineTo(0, size.height);
        path.lineTo(size.width, size.height);
        break;
      case 'br':
        path.moveTo(size.width, 0);
        path.lineTo(size.width, size.height);
        path.lineTo(0, size.height);
        break;
    }
    canvas.drawPath(path, paint);
  }

  @override
  // نعيد الرسم فقط إذا تغير اللون لتوفير استهلاك المعالج
  bool shouldRepaint(covariant _BracketPainter oldDelegate) =>
      oldDelegate.color != color;
}
