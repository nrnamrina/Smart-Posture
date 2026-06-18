import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_colors.dart';
import '../services/posture_service.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onNavigate;

  const DashboardScreen({super.key, this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PostureService _postureService = PostureService();
  int _lastBlinkRate = 0;
  int _lastDistance = 0;

  @override
  void initState() {
    super.initState();
    _loadEyeData();
    _postureService.addListener(_onPostureChange);
  }

  @override
  void dispose() {
    _postureService.removeListener(_onPostureChange);
    super.dispose();
  }

  void _onPostureChange() {
    if (mounted) setState(() {});
  }

  Future<void> _loadEyeData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _lastBlinkRate = prefs.getInt('last_blink_rate') ?? 0;
        _lastDistance = prefs.getInt('last_distance') ?? 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hasEyeData = _lastBlinkRate != 0 || _lastDistance != 0;
    bool isEyeGood = (_lastBlinkRate >= 12 && _lastBlinkRate <= 20) && (_lastDistance >= 30);
    String eyeStatus = !hasEyeData ? 'Belum Ada Data' : (isEyeGood ? 'Aman' : 'Lelah');
    String eyeSubtitle = !hasEyeData ? 'Mulai sesi kamera untuk scan' : 'Blink $_lastBlinkRate kali/menit • Jarak $_lastDistance cm';

    double pitch = _postureService.currentPitch;
    bool isPostureBad = pitch > 35.0;
    String postureStatus = isPostureBad ? 'Buruk' : 'Baik';
    String postureSubtitle = 'Sudut ${pitch.toStringAsFixed(0)}° • Real-time';

    double healthScore = 1.0;
    if (hasEyeData && !isEyeGood) healthScore -= 0.2;
    if (isPostureBad) healthScore -= 0.3;
    int displayScore = (healthScore * 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Good Morning! 👋',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Real-time Monitoring',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: AppColors.textPrimary),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Health Score Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Health Score', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    const Icon(Icons.chevron_right, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80, height: 80,
                          child: CircularProgressIndicator(
                            value: healthScore,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            color: Colors.white,
                            strokeWidth: 8,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$displayScore', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                            const Text('/100', style: TextStyle(fontSize: 12, color: Colors.white70)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Text(
                        displayScore > 80 ? 'Hebat! Terus jaga kesehatanmu hari ini!' : 'Ayo perbaiki postur dan istirahatkan mata!',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          _buildMetricTile(
            icon: Icons.remove_red_eye,
            iconColor: Colors.blue,
            title: 'Mata',
            status: eyeStatus,
            subtitle: eyeSubtitle,
            isWarning: hasEyeData && !isEyeGood,
            onTap: () => widget.onNavigate?.call(1),
          ),
          const SizedBox(height: 16),
          _buildMetricTile(
            icon: Icons.accessibility_new,
            iconColor: AppColors.primary,
            title: 'Postur',
            status: postureStatus,
            subtitle: postureSubtitle,
            isWarning: isPostureBad,
            onTap: () => widget.onNavigate?.call(2),
          ),
          const SizedBox(height: 16),
          _buildMetricTile(
            icon: Icons.directions_walk,
            iconColor: Colors.blue,
            title: 'Aktivitas',
            status: '1.245 langkah',
            subtitle: 'Target 5.000 langkah',
            isWarning: false, 
            onTap: () => widget.onNavigate?.call(4), // Or some other action
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String status,
    required String subtitle,
    bool isWarning = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary)),
                    const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isWarning ? AppColors.error : AppColors.primary),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}
