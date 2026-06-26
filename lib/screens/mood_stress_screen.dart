import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/widgets.dart';

class MoodStressScreen extends StatefulWidget {
  const MoodStressScreen({super.key});

  @override
  State<MoodStressScreen> createState() => _MoodStressScreenState();
}

class _MoodStressScreenState extends State<MoodStressScreen> {
  MoodType? _selectedMood;

  static const _moodOptions = [
    (type: MoodType.veryGood, emoji: '😄', label: 'Sangat Baik'),
    (type: MoodType.good, emoji: '😊', label: 'Baik'),
    (type: MoodType.neutral, emoji: '😐', label: 'Biasa'),
    (type: MoodType.bad, emoji: '😕', label: 'Kurang'),
    (type: MoodType.veryBad, emoji: '😢', label: 'Buruk'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final moodHistory = app.moodHistory;
    final stressHistory = app.stressHistory;
    final wearable = app.wearable;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await app.loadMoodHistory();
            await app.loadStressHistory();
            await app.loadWearable();
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            children: [
              // Title
              const Text('Mood & Stress', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.5)),
              const SizedBox(height: 16),

              // ── INPUT MOOD HARI INI ──
              FCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bagaimana mood kamu hari ini?',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: _moodOptions.map((m) {
                        final sel = _selectedMood == m.type;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedMood = m.type);
                            app.saveMood(m.type);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Mood "${m.label}" tersimpan!'),
                                backgroundColor: AppColors.success,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: sel ? AppColors.primaryLight : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: sel ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5) : null,
                            ),
                            child: Column(
                              children: [
                                Text(m.emoji, style: TextStyle(fontSize: sel ? 30 : 26)),
                                const SizedBox(height: 4),
                                Text(m.label, style: TextStyle(fontSize: 10, color: sel ? AppColors.primary : AppColors.textSecondary, fontWeight: sel ? FontWeight.w700 : FontWeight.w400)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── MOOD HISTORY ──
              if (moodHistory.isNotEmpty) ...[
                FCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Riwayat Mood', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: moodHistory.map((m) {
                          final d = DateTime.parse(m.date);
                          const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
                          return Column(
                            children: [
                              Text(m.displayEmoji, style: const TextStyle(fontSize: 24)),
                              const SizedBox(height: 5),
                              Text(days[d.weekday % 7], style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // ── GRAFIK STRES HARIAN ──
              const SectionTitle('Grafik Stres Harian'),
              const SizedBox(height: 12),
              FCard(child: _buildStressChart(stressHistory)),
              const SizedBox(height: 20),

              // ── DATA WEARABLE ──
              FCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('Data Wearable', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            wearable != null ? 'Terhubung' : 'Tidak Ada Data',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: wearable != null ? AppColors.success : AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _wearableTile(
                          Icons.favorite_rounded,
                          wearable?.heartRateBpm != null ? '${wearable!.heartRateBpm} bpm' : '—',
                          'Heart Rate', AppColors.danger, AppColors.dangerLight,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _wearableTile(
                          Icons.nightlight_rounded,
                          _sleepLabel(wearable?.sleepQuality),
                          'Kualitas Tidur', AppColors.primary, AppColors.primaryLight,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _wearableTile(
                          Icons.directions_walk_rounded,
                          wearable?.steps != null ? '${(wearable!.steps! / 1000).toStringAsFixed(1)}k' : '—',
                          'Aktivitas', AppColors.success, AppColors.successLight,
                        )),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── BURNOUT WARNING (if stress avg > 60) ──
              if (_avgStress(stressHistory) > 60)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8EC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.warning.withOpacity(0.3), width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: AppColors.warningLight, shape: BoxShape.circle),
                        child: const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Peringatan Burnout!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            SizedBox(height: 4),
                            Text(
                              'Stresmu cukup tinggi minggu ini. Tambahkan waktu istirahat atau aktivitas relaksasi',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  double _avgStress(List<StressEntry> entries) {
    if (entries.isEmpty) return 0;
    return entries.map((e) => e.stressValue).reduce((a, b) => a + b) / entries.length;
  }

  String _sleepLabel(String? q) {
    const map = {'baik': 'Baik', 'cukup': 'Cukup', 'buruk': 'Buruk'};
    return q != null ? (map[q] ?? q) : '—';
  }

  Widget _buildStressChart(List<StressEntry> entries) {
    const chartHeight = 120.0;
    const maxVal = 100.0;
    const dayNames = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

    if (entries.isEmpty) {
      return const SizedBox(height: 80, child: Center(child: Text('Belum ada data stres', style: TextStyle(color: AppColors.textSecondary))));
    }

    return SizedBox(
      height: chartHeight + 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: entries.map((e) {
          final val = e.stressValue;
          final barH = chartHeight * (val / maxVal);
          Color barColor;
          if (val >= 75) barColor = AppColors.chartRed;
          else if (val <= 35) barColor = AppColors.chartGreen;
          else barColor = AppColors.chartYellow;
          final d = DateTime.parse(e.date);
          final dayLabel = dayNames[d.weekday % 7];

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${val.toInt()}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: barColor)),
                  const SizedBox(height: 3),
                  Container(height: barH, decoration: BoxDecoration(color: barColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(5)))),
                  const SizedBox(height: 8),
                  Text(dayLabel, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _wearableTile(IconData icon, String value, String label, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 3),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, height: 1.3)),
        ],
      ),
    );
  }
}
