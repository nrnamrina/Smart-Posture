import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../main.dart'; // To navigate to MainNavigation
import '../theme/app_colors.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _cameraGranted = false;
  bool _activityGranted = false;

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.activityRecognition,
      Permission.notification,
    ].request();

    setState(() {
      _cameraGranted = statuses[Permission.camera]?.isGranted ?? false;
      _activityGranted = statuses[Permission.activityRecognition]?.isGranted ?? false;
    });

    if (mounted) {
      // Proceed even if not fully granted for demo purposes, or require it
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainNavigation()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Text(
                'Izin Diperlukan',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              const Text(
                'Aplikasi membutuhkan akses berikut agar dapat bekerja secara optimal.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 48),
              
              _buildPermissionItem(
                icon: Icons.camera_alt_outlined,
                title: 'Kamera',
                desc: 'Untuk mendeteksi kedipan mata dan jarak ke layar.',
                isGranted: _cameraGranted,
              ),
              const SizedBox(height: 16),
              _buildPermissionItem(
                icon: Icons.directions_run,
                title: 'Sensor Gerak',
                desc: 'Untuk mendeteksi postur dan langkah Anda.',
                isGranted: _activityGranted,
              ),
              const SizedBox(height: 16),
              _buildPermissionItem(
                icon: Icons.directions_walk,
                title: 'Aktivitas Fisik',
                desc: 'Untuk menghitung langkah dan waktu aktivitas.',
                isGranted: _activityGranted,
              ),
              
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _requestPermissions,
                  child: const Text('Izinkan Semua'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainNavigation()));
                },
                child: const Text('Nanti Saja', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionItem({required IconData icon, required String title, required String desc, required bool isGranted}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          if (isGranted) const Icon(Icons.check_circle, color: AppColors.success),
        ],
      ),
    );
  }
}
