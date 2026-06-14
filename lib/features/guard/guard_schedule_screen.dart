import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/schedule_model.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/colors.dart';

class GuardScheduleScreen extends StatelessWidget {
  const GuardScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final uid = authProvider.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Schedule',
          style: TextStyle(color: AppColors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _todayLabel(),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),

      //  STREAM
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('schedules')
            .where('guardId', isEqualTo: uid) // مهم
            //.orderBy('date')
            .snapshots(),
        builder: (context, snapshot) {
          //  loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          //  error
          if (snapshot.hasError) {
            return _buildErrorState();
          }

          final docs = snapshot.data?.docs ?? [];

          //  empty
          if (docs.isEmpty) {
            return _buildEmptyState();
          }

          // \ group
          final grouped = _groupByDay(docs);

          final sortedKeys = grouped.keys.toList()
            ..sort((a, b) {
              if (a == 'Today') return -1;
              if (b == 'Today') return 1;
              if (a == 'Tomorrow') return -1;
              if (b == 'Tomorrow') return 1;
              return 0;
            });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedKeys.length,
            itemBuilder: (context, i) {
              final day = sortedKeys[i];
              final shifts = grouped[day]!;
              return _buildDaySection(day, shifts);
            },
          );
        },
      ),
    );
  }

  // ───────── GROUP BY DAY ─────────
  Map<String, List<ScheduleModel>> _groupByDay(
    List<QueryDocumentSnapshot> docs,
  ) {
    final Map<String, List<ScheduleModel>> grouped = {};

    final today = DateTime.now();

    for (final doc in docs) {
      final schedule = ScheduleModel.fromDoc(doc);

      DateTime date;

      if (schedule.date.isNotEmpty) {
        date = DateTime.parse(schedule.date);
      } else {
        continue;
      }

      String label;

      if (_isSameDay(date, today)) {
        label = 'Today';
      } else if (_isSameDay(date, today.add(const Duration(days: 1)))) {
        label = 'Tomorrow';
      } else {
        label = DateFormat('EEEE').format(date);
      }

      grouped.putIfAbsent(label, () => []);

      grouped[label]!.add(schedule);
    }

    return grouped;
  }

  // ───────── SAME DAY ─────────
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // ───────── DAY SECTION ─────────
  Widget _buildDaySection(String day, List<ScheduleModel> shifts) {
    final isToday = day == 'Today';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          day,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isToday ? AppColors.primary : Colors.black54,
          ),
        ),
        const SizedBox(height: 10),
        ...shifts.map((e) => _buildCard(e, isToday)),
        const SizedBox(height: 20),
      ],
    );
  }

  // ───────── CARD ─────────
  Widget _buildCard(ScheduleModel data, bool isToday) {
    final area = data.area;
    final shift = data.shift;
    final note = data.note;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday
              ? AppColors.primary.withValues(alpha: 0.4)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            area,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const SizedBox(height: 6),

          Text("⏰ $shift"),

          if (note != null) ...[
            const SizedBox(height: 8),
            Text("ℹ️ $note", style: const TextStyle(color: Colors.orange)),
          ],
        ],
      ),
    );
  }

  // ───────── EMPTY ─────────
  Widget _buildEmptyState() {
    return const Center(child: Text('No schedules yet'));
  }

  // ───────── ERROR ─────────
  Widget _buildErrorState() {
    return const Center(child: Text('Error loading schedule'));
  }

  // ───────── TODAY LABEL ─────────
  String _todayLabel() {
    final now = DateTime.now();
    return DateFormat('EEE, MMM d').format(now);
  }
}
