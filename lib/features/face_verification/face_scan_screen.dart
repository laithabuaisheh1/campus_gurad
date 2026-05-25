import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen>
    with TickerProviderStateMixin {
  // ── Camera ────────────────────────────────────────────────
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _cameraReady = false;
  bool _isFrontCamera = true;

  // ── Animations ────────────────────────────────────────────
  late AnimationController _pulseController;
  late AnimationController _scanController;
  late AnimationController _dotController;
  late Animation<double> _pulseAnim;
  late Animation<double> _scanAnim;
  late Animation<double> _dotAnim;

  _ScanState _scanState = _ScanState.idle;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initCamera();
  }

  void _initAnimations() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.93, end: 1.07).animate(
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

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      final frontCam = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras.first,
      );
      await _startCamera(frontCam);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  Future<void> _startCamera(CameraDescription camera) async {
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await controller.initialize();
      if (!mounted) return;
      await _cameraController?.dispose();
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
      });
    } catch (e) {
      debugPrint('Camera start error: $e');
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    setState(() {
      _isFrontCamera = !_isFrontCamera;
      _cameraReady = false;
    });
    final cam = _cameras.firstWhere(
      (c) => c.lensDirection == (_isFrontCamera
          ? CameraLensDirection.front
          : CameraLensDirection.back),
      orElse: () => _cameras.first,
    );
    await _startCamera(cam);
  }

  Future<void> _startScan() async {
    setState(() => _scanState = _ScanState.scanning);
    _scanController.repeat();

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    _scanController.stop();
    _scanController.reset();

    // TODO: استبدل هاد بنتيجة الـ model
    // final image = await _cameraController!.takePicture();
    // final result = await FaceController().verifyFace(image.path);
    // final success = result.isVerified;
    final success = DateTime.now().millisecond % 10 < 8;

    setState(() =>
        _scanState = success ? _ScanState.success : _ScanState.failed);

    if (success) {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pop(context);
    }
  }

  void _reset() => setState(() => _scanState = _ScanState.idle);

  @override
  void dispose() {
    _cameraController?.dispose();
    _pulseController.dispose();
    _scanController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        actions: [
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
            onPressed: _flipCamera,
          ),
        ],
      ),
      body: Column(
        children: [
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

          // ── Camera + Overlay ───────────────────────────────
          Expanded(
            child: Center(
              child: ScaleTransition(
                scale: _scanState == _ScanState.idle
                    ? _pulseAnim
                    : Tween<double>(begin: 1.0, end: 1.0)
                        .animate(_pulseController),
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Camera preview دائري
                      ClipOval(
                        child: SizedBox(
                          width: 240,
                          height: 240,
                          child: _cameraReady && _cameraController != null
                              ? CameraPreview(_cameraController!)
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

                      // Outer ring
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _borderColor().withOpacity(0.25),
                            width: 1.5,
                          ),
                        ),
                      ),

                      // Inner ring
                      Container(
                        width: 244,
                        height: 244,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _borderColor().withOpacity(0.6),
                            width: 2.5,
                          ),
                        ),
                      ),

                      // Scan line
                      if (_scanState == _ScanState.scanning)
                        AnimatedBuilder(
                          animation: _scanAnim,
                          builder: (_, __) => Positioned(
                            top: 20 + (_scanAnim.value * 200),
                            left: 20,
                            right: 20,
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withOpacity(0),
                                    AppColors.primary,
                                    AppColors.primary.withOpacity(0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Success / Failed overlay
                      if (_scanState == _ScanState.success ||
                          _scanState == _ScanState.failed)
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_scanState == _ScanState.success
                                    ? Colors.green
                                    : Colors.red)
                                .withOpacity(0.35),
                          ),
                          child: Icon(
                            _scanState == _ScanState.success
                                ? Icons.check_circle_outline
                                : Icons.cancel_outlined,
                            color: _borderColor(),
                            size: 80,
                          ),
                        ),

                      // Corner brackets
                      ..._buildCornerBrackets(_borderColor()),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Status
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: _buildStatusWidget(),
          ),

          // Button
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
                  disabledBackgroundColor: AppColors.primary.withOpacity(0.4),
                  disabledForegroundColor: Colors.white54,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusWidget() {
    switch (_scanState) {
      case _ScanState.idle:
        return const Text('Position your face in the frame',
            style: TextStyle(color: Colors.white54, fontSize: 14, letterSpacing: 0.5));
      case _ScanState.scanning:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Scanning', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(width: 6),
            AnimatedBuilder(
              animation: _dotAnim,
              builder: (_, __) => Row(
                children: List.generate(3, (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Opacity(
                    opacity: i == 0 ? _dotAnim.value : i == 1 ? (1 - _dotAnim.value) * 0.7 + 0.3 : _dotAnim.value * 0.5 + 0.3,
                    child: const CircleAvatar(radius: 3, backgroundColor: AppColors.primary),
                  ),
                )),
              ),
            ),
          ],
        );
      case _ScanState.success:
        return const Text('✓  Identity Verified',
            style: TextStyle(color: Colors.greenAccent, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1));
      case _ScanState.failed:
        return const Text('✗  Face Not Recognized',
            style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1));
    }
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

  IconData _buttonIcon() {
    switch (_scanState) {
      case _ScanState.idle: return Icons.face_retouching_natural;
      case _ScanState.scanning: return Icons.hourglass_top;
      case _ScanState.success: return Icons.check_circle;
      case _ScanState.failed: return Icons.refresh;
    }
  }

  String _buttonLabel() {
    switch (_scanState) {
      case _ScanState.idle: return 'Start Face Scan';
      case _ScanState.scanning: return 'Scanning...';
      case _ScanState.success: return 'Verified!';
      case _ScanState.failed: return 'Try Again';
    }
  }

  List<Widget> _buildCornerBrackets(Color color) {
    const double size = 30;
    const double offset = 10.0;
    return [
      Positioned(top: offset, left: offset, child: _Bracket(color: color, size: size, corner: 'tl')),
      Positioned(top: offset, right: offset, child: _Bracket(color: color, size: size, corner: 'tr')),
      Positioned(bottom: offset, left: offset, child: _Bracket(color: color, size: size, corner: 'bl')),
      Positioned(bottom: offset, right: offset, child: _Bracket(color: color, size: size, corner: 'br')),
    ];
  }
}

enum _ScanState { idle, scanning, success, failed }

class _Bracket extends StatelessWidget {
  final Color color;
  final double size;
  final String corner;
  const _Bracket({required this.color, required this.size, required this.corner});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: _BracketPainter(color, corner)));
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;
  final String corner;
  _BracketPainter(this.color, this.corner);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.square;
    final path = Path();
    switch (corner) {
      case 'tl': path.moveTo(size.width, 0); path.lineTo(0, 0); path.lineTo(0, size.height); break;
      case 'tr': path.moveTo(0, 0); path.lineTo(size.width, 0); path.lineTo(size.width, size.height); break;
      case 'bl': path.moveTo(0, 0); path.lineTo(0, size.height); path.lineTo(size.width, size.height); break;
      case 'br': path.moveTo(size.width, 0); path.lineTo(size.width, size.height); path.lineTo(0, size.height); break;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}