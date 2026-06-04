import 'package:campus_guard/features/auth/login_screen.dart';
import 'package:campus_guard/features/face_verification/face_scan_screen.dart';
import 'package:campus_guard/features/guard/guard_home_screen.dart';
import 'package:campus_guard/features/sos/sos_alerts_screen.dart';
import 'package:campus_guard/features/splash/splash_screan.dart';
import 'package:campus_guard/features/supervisor/map/map_screen.dart';
import 'package:campus_guard/features/supervisor/supervisor_dashboard.dart';
import 'package:campus_guard/providers/auth_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/sos/sos_screen.dart' show SosScreen;
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CampusGuardApp());
}

class CampusGuardApp extends StatelessWidget {
  const CampusGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      //
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: MaterialApp(
        title: 'Campus Guard',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFCC0000),
            primary: const Color(0xFFCC0000),
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/guard': (context) => const GuardHomeScreen(),
          '/supervisor': (context) => const SupervisorDashboard(),
          '/sos': (context) => const SosScreen(),
          '/faceid': (context) => const FaceScanScreen(),
          '/map': (context) => const MapScreen(),
          '/sos_alerts': (context) => const SosAlertsScreen(),
          // ignore: equal_keys_in_map
          // Placeholder for SupervisorHomeScreen
        },
      ),
    );
  }
}
