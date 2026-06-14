import 'dart:async'; // 1. أضفنا هذا المكتبة للتحكم بالـ Stream
import 'package:campus_guard/core/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  static const LatLng _universityCenter = LatLng(31.2721, 35.6922);

  Set<Marker> _markers = {};
  Set<Circle> _circles = {};
  
  // 2. تعريف متغير لحفظ البث وإغلاقه لاحقاً لعدم تسريب الذاكرة
  StreamSubscription<QuerySnapshot>? _guardLocationSubscription;

  @override
  void initState() {
    super.initState();
    _initCircles();
    _listenToGuardLocations();
  }

  void _initCircles() {
    _circles = {
      Circle(
        circleId: const CircleId('university'),
        center: _universityCenter,
        radius: 300,
        fillColor: AppColors.primary.withValues(alpha: 0.08),
        strokeColor: AppColors.primary.withValues(alpha: 0.4),
        strokeWidth: 2,
      ),
    };
  }

  void _listenToGuardLocations() {
    // حفظ البث في المتغير
    _guardLocationSubscription = FirebaseFirestore.instance
        .collection('guard_locations')
        .snapshots()
        .listen(
      (snapshot) {
        final Set<Marker> markers = {
          Marker(
            markerId: const MarkerId('university'),
            position: _universityCenter,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: const InfoWindow(
              title: 'University',
              snippet: 'Campus Center',
            ),
          ),
        };

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final latRaw = data['lat'];
          final lngRaw = data['lng'];
         if (latRaw == null || lngRaw == null) continue; // ← هاد مفيد فعلاً حماية ضد البيانات الفارغة

          // 3. طريقة آمنة جداً لتحويل الأرقام دون حدوث كراش (تستقبل int أو double)
          final lat = (data['lat'] ?? _universityCenter.latitude).toDouble();
          final lng = (data['lng'] ?? _universityCenter.longitude).toDouble();
          
          final name = data['guardName'] as String? ?? 'Guard';
          final active = data['status'] == 'active';

          markers.add(
            Marker(
              markerId: MarkerId(doc.id),
              position: LatLng(lat, lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                active ? BitmapDescriptor.hueRed : BitmapDescriptor.hueAzure,
              ),
              infoWindow: InfoWindow(
                title: name,
                snippet: active ? '🟢 Active' : '⚫ Offline',
              ),
              onTap: () => _showGuardInfo(data, doc.id),
            ),
          );
        }

        if (mounted) {
          setState(() => _markers = markers);
        }
      },
      onError: (error) {
        debugPrint("Firestore Error in Map: $error"); // حماية في حال انقطع النت
      },
    );
  }

  @override
  void dispose() {
    // 4. إغلاق البث فوراً عند الخروج لحل مشكلة "Lost connection to device"
    _guardLocationSubscription?.cancel();
    _mapController?.dispose();
    super.dispose();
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
          'Live Campus Map',
          style: TextStyle(
            color: AppColors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.location_on, color: AppColors.primary, size: 14),
                SizedBox(width: 4),
                Text(
                  'Live',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: GoogleMap(
                  onMapCreated: (controller) => _mapController = controller,
                  initialCameraPosition: const CameraPosition(
                    target: _universityCenter,
                    zoom: 16.0,
                  ),
                  markers: _markers,
                  circles: _circles,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  compassEnabled: true,
                  mapType: MapType.normal,
                ),
              ),
            ),
          ),

// قائمة الحراس السفلية (المعدلة والآمنة)
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('guard_locations')
                .snapshots(),
            builder: (context, snapshot) {
              // 1. فحص إذا كان هناك خطأ في الاتصال
              if (snapshot.hasError) {
                return const SizedBox(
                  height: 90,
                  child: Center(child: Text('Error loading guards')),
                );
              }

              // 2. فحص إذا كانت البيانات لا تزال تحت التحميل لأول مرة
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 90,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final docs = snapshot.data?.docs ?? [];
              
              // 3. إذا كانت الـ Collection فارغة أو غير موجودة في الـ Firestore
              if (docs.isEmpty) {
                return const SizedBox(
                  height: 90,
                  child: Center(
                    child: Text(
                      'No guards available online', 
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                );
              }

              // 4. إذا وُجدت البيانات، يتم رسم القائمة كالمعتاد
              return SizedBox(
                height: 90,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: docs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final active = data['status'] == 'active';
                    
                    // تحويل آمن هنا أيضاً للمواقع السفلية
                    final lat = (data['lat'] ?? _universityCenter.latitude).toDouble();
                    final lng = (data['lng'] ?? _universityCenter.longitude).toDouble();
                    
                    return GestureDetector(
                      onTap: () {
                        _mapController?.animateCamera(
                          CameraUpdate.newLatLngZoom(LatLng(lat, lng), 18.0),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active
                                ? AppColors.primary.withValues(alpha: 0.3)
                                : Colors.grey.shade200,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primary.withValues(alpha: 0.1)
                                    : Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.person,
                                color: active ? AppColors.primary : Colors.grey,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  (data['guardName'] as String? ?? 'Guard')
                                      .split(' ')
                                      .first,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 4,
                                      backgroundColor: active
                                          ? Colors.green
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      active ? 'Active' : 'Offline',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: active
                                            ? Colors.green
                                            : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(_universityCenter, 16.0),
        ),
        child: const Icon(Icons.my_location, color: Colors.white),
      ),
    );
  }

  // دالة عرض بيانات الحارس السفلية (بقيت كما هي ولكن مع تحويل تو دبل آمن)
  void _showGuardInfo(Map<String, dynamic> data, String docId) {
    final active = data['status'] == 'active';
    final name = data['guardName'] as String? ?? 'Guard';
    final lat = (data['lat'] ?? _universityCenter.latitude).toDouble();
    final lng = (data['lng'] ?? _universityCenter.longitude).toDouble();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    color: active ? AppColors.primary : Colors.grey,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.green.shade50
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        active ? '🟢 Active' : '⚫ Offline',
                        style: TextStyle(
                          color: active ? Colors.green : Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Colors.black45,
                ),
                const SizedBox(width: 6),
                Text(
                  'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}',
                  style: const TextStyle(fontSize: 13, color: Colors.black45),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(LatLng(lat, lng), 18.0),
                  );
                },
                icon: const Icon(Icons.my_location),
                label: const Text('Focus on Map'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}