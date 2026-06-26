import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/widgets.dart';

class InsightScreen extends StatefulWidget {
  const InsightScreen({super.key});

  @override
  State<InsightScreen> createState() => _InsightScreenState();
}

class _InsightScreenState extends State<InsightScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadInsight();
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final insight = app.insightData;
    final tasks = app.tasks;

    final summary = insight?['summary'] as Map<String, dynamic>?;
    final chart = insight?['weekly_chart'] as Map<String, dynamic>?;
    final rekomendasi = insight?['rekomendasi_ai'] as Map<String, dynamic>?;
    final fokus = insight?['focus_time'] as Map<String, dynamic>?;

    final prodRate = summary?['productivity_rate'] as int? ?? 72;
    final taskSelesai = summary?['tasks_selesai'] as int? ?? tasks.where((t) => t.status == TaskStatus.selesai).length;
    final taskTotal = summary?['tasks_total'] as int? ?? tasks.length;

    final List<double> stressVals = chart != null
        ? List<double>.from((chart['stress_values'] as List).map((e) => (e as num).toDouble()))
        : [45, 65, 80, 55, 30, 60, 40];
    final List<double> prodVals = chart != null
        ? List<double>.from((chart['productivity_values'] as List).map((e) => (e as num).toDouble()))
        : [65, 70, 45, 80, 90, 55, 72];
    final List<String> days = chart != null
        ? List<String>.from(chart['days'] as List)
        : ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => app.loadInsight(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            children: [
              const Text('Insight & Analytics',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.5)),
              const SizedBox(height: 16),

              // ── SUMMARY CARDS ──
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 18),
                          ),
                          const SizedBox(height: 10),
                          Text('$prodRate%',
                              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1)),
                          const Text('Produktivitas', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                          ),
                          const SizedBox(height: 10),
                          Text('$taskSelesai/$taskTotal',
                              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1)),
                          const Text('Tugas Selesai', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── REKOMENDASI AI ──
              if (rekomendasi != null) ...[
                FCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Rekomendasi AI', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 3),
                            Text(rekomendasi['title'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text(rekomendasi['message'] ?? '', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4), maxLines: 3, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // ── ANALISIS MINGGUAN CHART ──
              const SectionTitle('Analisis Mingguan'),
              const SizedBox(height: 12),
              FCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _legend(AppColors.chartBlue, 'Produktivitas'),
                        const SizedBox(width: 16),
                        _legend(AppColors.chartPink, 'Stres'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildGroupedBarChart(days, prodVals, stressVals),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── WAKTU FOKUS ──
              FCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Waktu Fokus Terbaik', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 14),
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text(fokus?['best_window'] ?? '09.00 - 12.00',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary)),
                                const SizedBox(height: 3),
                                const Text('Fokus Terbaik', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Container(width: 1, color: const Color(0xFFEEEEF5)),
                          Expanded(
                            child: Column(
                              children: [
                                Text(fokus?['avg_duration'] ?? '2 jam 45 menit',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.teal)),
                                const SizedBox(height: 3),
                                const Text('Rata-rata Fokus', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                      child: const Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 15, color: AppColors.primary),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text('Fokus pada 1 tugas besar di pagi hari saat fokus sedang tinggi.',
                                style: TextStyle(fontSize: 12, color: AppColors.primary, height: 1.4)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── PERFORMA TUGAS ──
              const SectionTitle('Performa Tugas'),
              const SizedBox(height: 12),
              ...tasks.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PerformaCard(task: t),
                  )),
              const SizedBox(height: 20),

              // ── AKTIVITAS RELAKSASI ──
              const SectionTitle('Aktivitas Relaksasi'),
              const SizedBox(height: 12),
              Row(
                children: [
                  _aktCard('🧘', 'Meditasi'),
                  const SizedBox(width: 10),
                  _aktCard('🌬️', 'Breathing'),
                  const SizedBox(width: 10),
                  _aktCard('🚶', 'Jalan Santai'),
                  const SizedBox(width: 10),
                  _aktCard('🎵', 'Musik'),
                ],
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(Color c, String label) => Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      );

  Widget _buildGroupedBarChart(List<String> days, List<double> prod, List<double> stress) {
    const chartHeight = 110.0;
    const max = 100.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(days.length, (i) {
        final prodH = chartHeight * ((i < prod.length ? prod[i] : 0) / max);
        final stressH = chartHeight * ((i < stress.length ? stress[i] : 0) / max);
        return Expanded(
          child: Column(
            children: [
              SizedBox(
                height: chartHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 9, height: prodH, decoration: BoxDecoration(color: AppColors.chartBlue, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))),
                    const SizedBox(width: 2),
                    Container(width: 9, height: stressH, decoration: BoxDecoration(color: AppColors.chartPink.withOpacity(0.85), borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(i < days.length ? days[i] : '', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
        );
      }),
    );
  }

  Widget _aktCard(String emoji, String label) => Expanded(
        child: FCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
}

// ─── PERFORMA CARD ───
class _PerformaCard extends StatelessWidget {
  final Task task;
  const _PerformaCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final progress = task.status == TaskStatus.selesai ? 1.0 : task.status == TaskStatus.onProgress ? 0.45 : 0.0;
    final pct = '${(progress * 100).toInt()}%';
    final barColor = task.status == TaskStatus.selesai ? AppColors.success : AppColors.primary;

    return FCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
              DiffBadge(difficulty: task.difficulty),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFEEEDF8),
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(pct, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
