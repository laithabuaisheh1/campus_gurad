// Stub implementation - used on Android/iOS where dart:html is unavailable
// This file provides empty/dummy implementations so the code compiles.

class WebCameraHelper {
  String? viewId;

  void init({required Function(String viewId) onReady}) {
    // No-op on non-web platforms
  }

  Future<List<int>> captureFrame() async {
    throw UnsupportedError('Web camera not available on this platform');
  }

  void dispose() {
    // No-op
  }
}