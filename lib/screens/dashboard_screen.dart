import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final app = context.watch<AppProvider>();
    final dash = app.dashboardData;
    final tasks = app.tasks;

    final pending = tasks.where((t) => t.status != TaskStatus.selesai).take(3).toList();
    final selesai = tasks.where((t) => t.status == TaskStatus.selesai).length;
    final total = tasks.length;
    final rate = total > 0 ? (selesai / total) : 0.0;

    final todayMood = dash?['mood'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => app.loadAll(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── TOP BAR ──
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('MindScheduler AI',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.3)),
                          Text(
                            _greeting(auth.userName),
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => context.read<AuthProvider>().logout(),
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                          child: Center(
                            child: Text(
                              auth.userName.isNotEmpty ? auth.userName[0].toUpperCase() : 'U',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── STATUS ROW ──
                      Row(
                        children: [
                          Expanded(child: _StatusCard(
                            emoji: todayMood != null ? (todayMood['emoji'] ?? '😊') : '😊',
                            label: 'Mood',
                            value: todayMood != null ? _moodLabel(todayMood['mood_type'] ?? 'good') : 'Belum',
                          )),
                          const SizedBox(width: 10),
                          Expanded(child: _StatusCard(
                            iconWidget: const Icon(Icons.nightlight_rounded, size: 20, color: Color(0xFFFFC107)),
                            label: 'Tidur',
                            value: _sleepLabel(app.wearable?.sleepQuality),
                          )),
                          const SizedBox(width: 10),
                          Expanded(child: _StatusCard(
                            iconWidget: const Icon(Icons.bolt_rounded, size: 20, color: Color(0xFFF5A623)),
                            label: 'Stres',
                            value: _stressLabel(app.stressHistory.isNotEmpty ? app.stressHistory.last.stressValue : null),
                          )),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ── WEEKLY PROGRESS ──
                      _buildProgressCard(rate, selesai, total, app),
                      const SizedBox(height: 20),

                      // ── TUGAS MENDATANG ──
                      SectionTitle('Tugas Mendatang',
                          trailing: 'Lihat semua', onTrailingTap: () {}),
                      const SizedBox(height: 12),
                      if (app.tasksLoading)
                        const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2))
                      else if (pending.isEmpty)
                        FCard(
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 22),
                              SizedBox(width: 12),
                              Text('Semua tugas selesai! 🎉',
                                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                            ],
                          ),
                        )
                      else
                        ...pending.map((task) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _DashTaskCard(task: task),
                            )),
                      const SizedBox(height: 20),

                      // ── REKOMENDASI AI ──
                      const SectionTitle('Rekomendasi AI'),
                      const SizedBox(height: 12),
                      _buildRekomendasi(app),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting(String name) {
    final h = DateTime.now().hour;
    final g = h < 12 ? 'pagi' : h < 15 ? 'siang' : h < 18 ? 'sore' : 'malam';
    return 'Selamat $g, $name 🌤';
  }

  String _moodLabel(String moodType) {
    const map = {'veryGood': 'Sangat Baik', 'good': 'Baik', 'neutral': 'Biasa', 'bad': 'Kurang', 'veryBad': 'Buruk'};
    return map[moodType] ?? 'Baik';
  }

  String _sleepLabel(String? quality) {
    if (quality == null) return '—';
    const map = {'baik': 'Baik', 'cukup': 'Cukup', 'buruk': 'Buruk'};
    return map[quality] ?? quality;
  }

  String _stressLabel(double? val) {
    if (val == null) return '—';
    if (val >= 75) return 'Tinggi';
    if (val >= 45) return 'Sedang';
    return 'Rendah';
  }

  Widget _buildProgressCard(double rate, int selesai, int total, AppProvider app) {
    final wearable = app.wearable;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B74E8), Color(0xFF6B63D8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 80, height: 80, alignment: Alignment.center,
            child: SizedBox(
              width: 64, height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: rate,
                      strokeWidth: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Text(
                    '${(rate * 100).round()}%',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Progress Mingguan', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(height: 3),
                Text(
                  rate >= 0.75 ? 'Produktivitas luar biasa!' : rate >= 0.4 ? 'Produktivitas baik!' : 'Ayo semangat!',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                ),
                const SizedBox(height: 2),
                const Text('Pertahankan ritme belajarmu.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Flexible(child: _miniStat(Icons.check_circle_outline_rounded, '$selesai/$total', 'Tugas')),
                    const SizedBox(width: 14),
                    Flexible(child: _miniStat(Icons.directions_walk_rounded, wearable?.steps != null ? '${(wearable!.steps! / 1000).toStringAsFixed(1)}k' : '—', 'Steps')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String val, String label) => Row(
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 4),
          Text('$val ', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      );

  Widget _buildRekomendasi(AppProvider app) {
    final insight = app.insightData;
    final rekom = insight?['rekomendasi_ai'];

    return FCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.center_focus_strong_rounded, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 11, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text('Rekomendasi AI', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  rekom?['title'] ?? '💡 Fokus Tinggi Pagi Ini',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  rekom?['message'] ?? 'Manfaatkan pagi hari untuk menyelesaikan tugas prioritas.',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── STATUS CARD ───
class _StatusCard extends StatelessWidget {
  final String? emoji;
  final Widget? iconWidget;
  final String label;
  final String value;

  const _StatusCard({this.emoji, this.iconWidget, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (emoji != null) Text(emoji!, style: const TextStyle(fontSize: 18)) else iconWidget!,
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 6),
          Text(value,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.2)),
        ],
      ),
    );
  }
}

// ─── DASHBOARD TASK CARD ───
class _DashTaskCard extends StatelessWidget {
  final Task task;
  const _DashTaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final daysLeft = task.deadline.difference(DateTime.now()).inDays;
    return FCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 3, height: 40,
            decoration: BoxDecoration(color: difficultyColor(task.difficulty), borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(task.mataKuliah, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DiffBadge(difficulty: task.difficulty),
              const SizedBox(height: 4),
              Text(
                '$daysLeft hari lagi',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: daysLeft <= 2 ? AppColors.danger : AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
