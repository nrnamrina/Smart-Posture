import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/posture_service.dart';
import '../theme/app_colors.dart';
import 'posture_history_screen.dart'; 
import 'posture_camera_monitoring_screen.dart'; // Import layar kamera postur Anda

class PostureMonitorTab extends StatefulWidget {
  const PostureMonitorTab({super.key});

  @override
  State<PostureMonitorTab> createState() => _PostureMonitorTabState();
}

class _PostureMonitorTabState extends State<PostureMonitorTab> {
  final PostureService _postureService = PostureService();

  @override
  void initState() {
    super.initState();
    _postureService.onSlouchAlert = _handleSlouchAlert;
    _postureService.addListener(_updateState);
    _postureService.startMonitoring();
  }

  void _handleSlouchAlert() {
    if (!mounted) return;

    HapticFeedback.vibrate();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Peringatan: Postur menunduk terdeteksi!'),
        backgroundColor: AppColors.error,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _postureService.removeListener(_updateState);
    _postureService.stopMonitoring(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double pitch = _postureService.currentPitch;
    final bool isBad = pitch > 35.0;

    final String goodPostureDuration = '80 %';
    final String postureScore = '90 / 100';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          // Graphic Area
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isBad ? AppColors.error.withOpacity(0.05) : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  isBad ? Icons.accessibility_new_rounded : Icons.airline_seat_recline_normal,
                  size: 150,
                  color: isBad ? AppColors.error : AppColors.primary,
                ),
                Positioned(
                  top: 20,
                  right: 20,
                  child: Text(
                    '${pitch.toStringAsFixed(0)}°',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isBad ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Status Header
          Text(
            isBad ? 'Buruk' : 'Baik',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isBad ? AppColors.error : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isBad 
                ? 'Tegakkan leher Anda untuk menghindari cedera' 
                : 'Pertahankan postur tubuh Anda',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 32),

          // Stats
          Row(
            children: [
              Expanded(
                child: _buildStatItem('Durasi Postur Baik', goodPostureDuration),
              ),
              Container(width: 1, height: 40, color: Colors.grey.shade300),
              Expanded(
                child: _buildStatItem('Posture Score', postureScore),
              ),
            ],
          ),

          const SizedBox(height: 40),

          // --- TOMBOL BARU: CEK POSTUR VIA KAMERA ---
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PostureCameraMonitoringScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text(
                'Cek Postur via Kamera',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark, // Warna sedikit beda agar menonjol
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
          
          const SizedBox(height: 16), // Jarak antar tombol

          // Button Lihat Riwayat
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton( // Diubah jadi Outlined agar membedakan hierarki tombol
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PostureHistoryScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Lihat Riwayat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label, 
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          value, 
          style: const TextStyle(
            color: AppColors.textPrimary, 
            fontSize: 24, 
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}