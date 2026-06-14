import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/colors.dart';
import '../../models/schedule_model.dart' show ScheduleModel;

class SupervisorScheduleScreen extends StatelessWidget {
  const SupervisorScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Duty Schedule',
          style: TextStyle(
            color: AppColors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          // Add button
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _showAddScheduleDialog(context),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('schedules')
            .orderBy('date', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return _buildErrorState();
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return _buildEmptyState(context);
          }

          // Group by day
          final grouped = _groupByDay(docs);

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: grouped.keys.length,
            itemBuilder: (context, i) {
              final day = grouped.keys.elementAt(i);
              final shifts = grouped[day]!;
              return _buildDaySection(context, day, shifts);
            },
          );
        },
      ),
    );
  }

  // ── Group by day ──────────────────────────────────────────
  Map<String, List<ScheduleModel>> _groupByDay(
    List<QueryDocumentSnapshot> docs,
  ) {
    final Map<String, List<ScheduleModel>> grouped = {};

    for (final doc in docs) {
      final schedule = ScheduleModel.fromDoc(doc);

      final day = schedule.day.isNotEmpty ? schedule.day : 'Unknown';

      grouped.putIfAbsent(day, () => []);

      grouped[day]!.add(schedule);
    }

    return grouped;
  }

  // ── Day section ───────────────────────────────────────────
  Widget _buildDaySection(
    BuildContext context,
    String day,
    List<ScheduleModel> shifts,
  ) {
    final bool isToday = day == 'Today';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: isToday ? AppColors.primary : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                day,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isToday ? AppColors.primary : Colors.black54,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${shifts.length} shift${shifts.length > 1 ? 's' : ''}',
                style: const TextStyle(fontSize: 12, color: Colors.black38),
              ),
            ],
          ),
        ),
        ...shifts.map((shift) => _buildShiftCard(context, shift, isToday)),
        const SizedBox(height: 8),
      ],
    );
  }

  // ── Shift card ────────────────────────────────────────────
  Widget _buildShiftCard(
    BuildContext context,
    ScheduleModel data,
    bool isToday,
  ) {
    final docId = data.docId as String;
    final guardName = data.guardName as String? ?? '-';
    final area = data.area as String? ?? '-';
    final shift = data.shift as String? ?? '-';
    // ignore: unnecessary_cast
    final note = data.note as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday
              ? AppColors.primary.withValues(alpha: 0.4)
              : Colors.grey.shade200,
          width: isToday ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isToday
                ? AppColors.primary.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Guard avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isToday
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    color: isToday ? AppColors.primary : Colors.grey,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guardName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: isToday ? AppColors.primary : Colors.black45,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            area,
                            style: TextStyle(
                              fontSize: 12,
                              color: isToday
                                  ? AppColors.primary
                                  : Colors.black45,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.access_time,
                            size: 13,
                            color: isToday ? AppColors.primary : Colors.black45,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            shift,
                            style: TextStyle(
                              fontSize: 12,
                              color: isToday
                                  ? AppColors.primary
                                  : Colors.black45,
                              fontWeight: isToday
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Actions menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.black45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditScheduleDialog(context, docId, data);
                    } else if (value == 'delete') {
                      _showDeleteDialog(context, docId, guardName);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Note
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: Colors.amber.shade700,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        note,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── ADD dialog ────────────────────────────────────────────
  void _showAddScheduleDialog(BuildContext context) {
    _showScheduleDialog(context, title: 'Add Schedule');
  }

  // ── EDIT dialog ───────────────────────────────────────────
  void _showEditScheduleDialog(
    BuildContext context,
    String docId,
    ScheduleModel data,
  ) {
    _showScheduleDialog(
      context,
      title: 'Edit Schedule',
      docId: docId,
      existing: data,
    );
  }

  // ── Shared dialog ─────────────────────────────────────────
  void _showScheduleDialog(
    BuildContext context, {
    required String title,
    String? docId,
    ScheduleModel? existing,
  }) {
    final nationalIdCtrl = TextEditingController(
      text: existing?.nationalId ?? '',
    );
    final areaCtrl = TextEditingController(text: existing?.area ?? '');
    final shiftCtrl = TextEditingController(text: existing?.shift ?? '');
    final dateCtrl = TextEditingController(text: existing?.date ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');

    String selectedDay = existing?.day ?? 'Today';
    final days = [
      'Today',
      'Tomorrow',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final formKey = GlobalKey<FormState>();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                docId == null ? Icons.add_circle_outline : Icons.edit_outlined,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Guard ID
                  _dialogField(
                    controller: nationalIdCtrl,
                    label: 'Guard National ID',
                    icon: Icons.badge_outlined,
                    hint: 'Enter guard national ID',
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  // Area
                  _dialogField(
                    controller: areaCtrl,
                    label: 'Area / Location',
                    icon: Icons.location_on_outlined,
                    hint: 'e.g. Main Gate',
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),

                  // Shift
                  _dialogField(
                    controller: shiftCtrl,
                    label: 'Shift Time',
                    icon: Icons.access_time,
                    hint: 'e.g. 8:00 AM - 4:00 PM',
                    //validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),

                  // Date
                  // Date picker
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: AppColors.primary,
                                onPrimary: Colors.white,
                                onSurface: Colors.black,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        // حفظ التاريخ بصيغة 2026-03-14
                        dateCtrl.text =
                            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

                        // تحديث الـ day label تلقائياً
                        final now = DateTime.now();
                        final today = DateTime(now.year, now.month, now.day);
                        final tomorrow = today.add(const Duration(days: 1));
                        final pickedDay = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                        );

                        const dayNames = [
                          'Monday',
                          'Tuesday',
                          'Wednesday',
                          'Thursday',
                          'Friday',
                          'Saturday',
                          'Sunday',
                        ];

                        if (pickedDay == today) {
                          setDialogState(() => selectedDay = 'Today');
                        } else if (pickedDay == tomorrow) {
                          setDialogState(() => selectedDay = 'Tomorrow');
                        } else {
                          setDialogState(
                            () => selectedDay = dayNames[picked.weekday - 1],
                          );
                        }
                      }
                    },
                    child: AbsorbPointer(
                      child: _dialogField(
                        controller: dateCtrl,
                        label: 'Date',
                        icon: Icons.calendar_today_outlined,
                        hint: 'Select date',
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Day dropdown
                  DropdownButtonFormField<String>(
                    initialValue: selectedDay,
                    decoration: InputDecoration(
                      labelText: 'Day Label',
                      prefixIcon: const Icon(
                        Icons.today_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: days
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => selectedDay = v!),
                  ),
                  const SizedBox(height: 12),

                  // Note (optional)
                  _dialogField(
                    controller: noteCtrl,
                    label: 'Note (optional)',
                    icon: Icons.note_outlined,
                    hint: 'e.g. Check all IDs carefully',
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isLoading = true);

                      final nationalId = nationalIdCtrl.text.trim().replaceAll(
                        ' ',
                        '',
                      );
             
                   

                      final userQuery = await FirebaseFirestore.instance
                          .collection('users')
                          .where('nationalId', isEqualTo: nationalId)
                          .where('role', isEqualTo: 'guard')
                          .limit(1)
                          .get();

                     

                    

                      if (userQuery.docs.isEmpty) {
                        setDialogState(() => isLoading = false);

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('❌ Guard not found'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }

                        return;
                      }
                      print('Searching National ID: $nationalId');

                      final userDoc = userQuery.docs.first;

                      final userData = userDoc.data();

                      final guardUid = userDoc.id;

                      final guardName = userData['name'] ?? 'Unknown';

                      final Map<String, dynamic> scheduleData = {
                        'guardId': guardUid,
                        'nationalId': nationalId,
                        'guardName': guardName,
                        'area': areaCtrl.text.trim(),
                        'shift': shiftCtrl.text.trim(),
                        'date': dateCtrl.text.trim(),
                        'day': selectedDay,
                        'note': noteCtrl.text.trim(),
                        'updatedAt': FieldValue.serverTimestamp(),
                      };

                      try {
                        if (docId == null) {
                          // ADD
                          scheduleData['createdAt'] =
                              FieldValue.serverTimestamp();
                          await FirebaseFirestore.instance
                              .collection('schedules')
                              .add(scheduleData);
                        } else {
                          // EDIT
                          await FirebaseFirestore.instance
                              .collection('schedules')
                              .doc(docId)
                              .update(scheduleData);
                        }

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                docId == null
                                    ? '✅ Schedule added successfully!'
                                    : '✅ Schedule updated successfully!',
                              ),
                              backgroundColor: Colors.green,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => isLoading = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('❌ Failed. Check your connection.'),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(docId == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  // ── DELETE dialog ─────────────────────────────────────────
  void _showDeleteDialog(BuildContext context, String docId, String guardName) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Delete Schedule',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete the schedule for $guardName?',
          style: const TextStyle(color: Colors.black54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('schedules')
                  .doc(docId)
                  .delete();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🗑️ Schedule deleted.'),
                    backgroundColor: Colors.orange,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ── Dialog text field ─────────────────────────────────────
  Widget _dialogField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Colors.black38),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            'No schedules yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black45,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the Add button to assign a schedule.',
            style: TextStyle(fontSize: 13, color: Colors.black38),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddScheduleDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add First Schedule'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ── Error state ───────────────────────────────────────────
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Failed to load schedules',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black45,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Check your internet connection.',
            style: TextStyle(fontSize: 13, color: Colors.black38),
          ),
        ],
      ),
    );
  }
}
