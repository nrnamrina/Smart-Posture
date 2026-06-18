import 'dart:async';
import 'package:flutter/material.dart';
import '../services/step_tracker_service.dart';
import '../theme/app_colors.dart';

class BreakTrackerTab extends StatefulWidget {
  const BreakTrackerTab({super.key});

  @override
  State<BreakTrackerTab> createState() => _BreakTrackerTabState();
}

class _BreakTrackerTabState extends State<BreakTrackerTab> {
  final StepTrackerService _stepService = StepTrackerService();
  Timer? _timer;
  int _secondsSitting = 0;

  @override
  void initState() {
    super.initState();
    _stepService.startTracking();
    _stepService.addListener(() {
      if (mounted) setState(() {});
    });
    
    // Simulate sitting time (we'll start with a random high value for demo)
    _secondsSitting = 1 * 3600 + 45 * 60; // 1 hour 45 mins
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsSitting++;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stepService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int targetSeconds = 2 * 3600; // 2 hours
    bool isAlert = _secondsSitting >= targetSeconds;
    
    if (isAlert) {
      return _buildAlertState();
    }

    return _buildNormalState(targetSeconds);
  }

  Widget _buildNormalState(int targetSeconds) {
    int hours = _secondsSitting ~/ 3600;
    int minutes = (_secondsSitting % 3600) ~/ 60;
    double progress = _secondsSitting / targetSeconds;
    
    int stepsToday = _stepService.stepsToday + 1245; // Dummy start value
    int targetSteps = 5000;
    double stepsProgress = stepsToday / targetSteps;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          // Waktu Duduk Card
          _buildInfoCard(
            title: 'Waktu Duduk',
            icon: Icons.timer_outlined,
            valueRich: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$hours', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const TextSpan(text: ' jam ', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                  TextSpan(text: '$minutes', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const TextSpan(text: ' menit', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                ],
              ),
            ),
            progress: progress,
            progressColor: AppColors.primary,
            targetText: 'Target : 2 jam',
          ),
          const SizedBox(height: 24),
          
          // Langkah Card
          _buildInfoCard(
            title: 'Langkah Hari Ini',
            icon: Icons.directions_walk,
            valueRich: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$stepsToday', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const TextSpan(text: ' langkah', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                ],
              ),
            ),
            progress: stepsProgress,
            progressColor: AppColors.primary,
            targetText: 'Target : 5.000 langkah',
          ),
          
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: AppColors.primary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Terus bergerak!', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                      SizedBox(height: 4),
                      Text('Berjalanlah secara rutin untuk menjaga tubuh tetap sehat.', style: TextStyle(fontSize: 13, color: AppColors.primaryDark)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertState() {
    int targetMicroBreakSteps = 50;
    int progressSteps = _stepService.stepsSinceLastBreak + 12; // Dummy progress
    double progress = progressSteps / targetMicroBreakSteps;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.error.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.directions_walk, size: 60, color: AppColors.error),
                ),
                const SizedBox(height: 24),
                const Text('Saatnya Bergerak!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.error)),
                const SizedBox(height: 12),
                const Text(
                  'Anda sudah diam selama 2 jam. Berjalanlah minimal 50 langkah untuk melanjutkan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                ),
                
                const SizedBox(height: 40),
                
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Progress Langkah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text('$progressSteps', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.error)),
                          const Text(' / 50 langkah', style: TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        backgroundColor: AppColors.error.withOpacity(0.2),
                        color: AppColors.error,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                    onPressed: () {
                      // Reset timer to dismiss alert
                      setState(() {
                        _secondsSitting = 0;
                        _stepService.resetBreakTracker();
                      });
                    },
                    child: const Text('Saya Mengerti'),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoCard({required String title, required IconData icon, required Widget valueRich, required double progress, required Color progressColor, required String targetText}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Icon(icon, color: progressColor),
            ],
          ),
          const SizedBox(height: 16),
          valueRich,
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: progressColor.withOpacity(0.2),
            color: progressColor,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(targetText, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
