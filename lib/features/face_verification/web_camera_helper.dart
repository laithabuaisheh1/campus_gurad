// Conditional export:
// - On web: uses web_camera_web.dart (dart:html, dart:ui_web)
// - On Android/iOS: uses web_camera_stub.dart (no-op)
export 'web_camera_stub.dart'
    if (dart.library.html) 'web_camera_web.dart';