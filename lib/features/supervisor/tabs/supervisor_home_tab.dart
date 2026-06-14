// ignore_for_file: deprecated_member_use
import 'package:campus_guard/widgets/supervisor_widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class SupervisorHomeTab extends StatelessWidget {
  const SupervisorHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 16),

          // ── Logo ──────────────────────────────────────────
          Center(
            child: Column(
              children: [
                Image.asset(
                  'assets/images/logo.jpeg',
                  width: 52,
                  height: 52,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.security,
                    color: AppColors.primary,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 4),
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
          const SizedBox(height: 24),

          // ── كروت الإحصائيات بجانب بعضها ────────────────────────
          Row(
            children: [
              // Active Guards Card
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('guard_locations')
                      .where('status', isEqualTo: 'active')
                      .snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;
                    return StatCard(
                      value: count.toString(),
                      label: 'Active Guards',
                      icon: Icons.person,
                    );
                  },
                ),
              ),
              
              const SizedBox(width: 12),

              // Active Alerts Card
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('sos_alerts')
                      .where('status', isEqualTo: 'active')
                      .snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;
                    return StatCard(
                      value: count.toString(),
                      label: 'Active Alerts', // تم تعديلها للجمع للتناسق
                      icon: Icons.warning_amber_rounded,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20), // مسافة مريحة بعد الـ Row

          // ── MAP Card ──────────────────────────────────────
          DarkFeatureCard(
            child: const MapFallback(),
            onTap: () => Navigator.pushNamed(context, '/map'),
          ),
          const SizedBox(height: 16),

          // ── SOS Card ──────────────────────────────────────
          DarkFeatureCard(
            child: const SOSFallback(),
            onTap: () => Navigator.pushNamed(context, '/sos_alerts'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}