import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EyeMonitorSummaryScreen extends StatelessWidget {
  final int blinkRate;
  final int distance;

  const EyeMonitorSummaryScreen({super.key, required this.blinkRate, required this.distance});

  @override
  Widget build(BuildContext context) {
    bool isBlinkNormal = blinkRate >= 12 && blinkRate <= 20;
    bool isDistanceNormal = distance >= 30;
    bool isAllNormal = isBlinkNormal && isDistanceNormal;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Hasil Analisis Mata'),
        actions: [
          IconButton(icon: const Icon(Icons.info_outline), onPressed: (){})
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Big Circle Status
            Center(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAllNormal ? AppColors.primaryLight : AppColors.error.withOpacity(0.1),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.remove_red_eye, size: 50, color: isAllNormal ? AppColors.primary : AppColors.error),
                    const SizedBox(height: 8),
                    Text(
                      isAllNormal ? 'Aman' : 'Lelah',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isAllNormal ? AppColors.primaryDark : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isAllNormal ? 'Mata Anda dalam kondisi baik' : 'Mata Anda mulai lelah, istirahat!',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            
            const SizedBox(height: 40),
            
            // Blink Rate Card
            _buildStatCard(
              title: 'Blink Rate Rata-rata',
              value: '$blinkRate',
              unit: 'kali/menit',
              status: isBlinkNormal ? 'Normal' : 'Rendah',
              isGood: isBlinkNormal,
            ),
            
            const SizedBox(height: 16),
            
            // Distance Card
            _buildStatCard(
              title: 'Jarak Rata-rata',
              value: '$distance',
              unit: 'cm',
              status: isDistanceNormal ? 'Aman' : 'Terlalu Dekat',
              isGood: isDistanceNormal,
            ),
            
            const SizedBox(height: 24),
            
            // Tips Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: AppColors.warning, size: 30),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tips', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 4),
                        Text(
                          'Jangan lupa istirahatkan mata secara berkala ya!',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String unit,
    required String status,
    required bool isGood,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isGood ? AppColors.primaryDark : AppColors.error)),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: Text(unit, style: const TextStyle(color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isGood ? AppColors.primaryLight : AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(color: isGood ? AppColors.primary : AppColors.error, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
