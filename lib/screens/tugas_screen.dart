import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/widgets.dart';

class TugasScreen extends StatefulWidget {
  const TugasScreen({super.key});

  @override
  State<TugasScreen> createState() => _TugasScreenState();
}

class _TugasScreenState extends State<TugasScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _diffFilter = 0;
  static const _filterLabels = ['Semua', 'Easy', 'Medium', 'Hard'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Task> _filtered(List<Task> tasks) {
    if (_diffFilter == 0) return tasks;
    final d = [null, TaskDifficulty.easy, TaskDifficulty.medium, TaskDifficulty.hard][_diffFilter]!;
    return tasks.where((t) => t.difficulty == d).toList();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final allTasks = app.tasks;
    final belumTasks = allTasks.where((t) => t.status != TaskStatus.selesai).toList();
    final selesaiTasks = allTasks.where((t) => t.status == TaskStatus.selesai).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildFilterRow(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildList(_filtered(allTasks), allTasks, app),
                  _buildList(_filtered(belumTasks), allTasks, app),
                  _buildList(_filtered(selesaiTasks), allTasks, app),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 16, 0),
            child: Row(
              children: [
                const Text('Tugas',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.5)),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showAddTaskDialog(context),
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 22),
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorWeight: 2.5,
            tabs: const [Tab(text: 'Semua'), Tab(text: 'Belum Selesai'), Tab(text: 'Selesai')],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: List.generate(4, (i) {
          final sel = _diffFilter == i;
          Color bg = sel ? AppColors.primary : AppColors.background;
          Color fg = sel ? Colors.white : AppColors.textSecondary;
          if (!sel && i > 0) {
            final d = [null, TaskDifficulty.easy, TaskDifficulty.medium, TaskDifficulty.hard][i]!;
            bg = difficultyBgColor(d);
            fg = difficultyColor(d);
          }
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _diffFilter = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
                child: Text(_filterLabels[i], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildList(List<Task> tasks, List<Task> allTasks, AppProvider app) {
    if (app.tasksLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => app.loadTasks(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          DifficultyBar(tasks: allTasks),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text('Tidak ada tugas', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              ),
            )
          else
            ...tasks.map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TaskCardLive(task: t),
                )),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final mataCtrl = TextEditingController();
    DateTime deadline = DateTime.now().add(const Duration(days: 3));
    TaskDifficulty diff = TaskDifficulty.medium;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Container(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Tambah Tugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  const Spacer(),
                  GestureDetector(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close_rounded, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 20),
              _dialogField(titleCtrl, 'Judul tugas', Icons.title_rounded),
              const SizedBox(height: 12),
              _dialogField(mataCtrl, 'Mata kuliah', Icons.school_outlined),
              const SizedBox(height: 12),

              // Deadline picker
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: deadline,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (c, child) => Theme(
                      data: Theme.of(c).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
                      child: child!,
                    ),
                  );
                  if (d != null) setS(() => deadline = d);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, color: AppColors.textSecondary, size: 18),
                      const SizedBox(width: 10),
                      Text('Deadline: ${deadline.day}/${deadline.month}/${deadline.year}',
                          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Difficulty selector
              Row(
                children: [TaskDifficulty.easy, TaskDifficulty.medium, TaskDifficulty.hard].map((d) {
                  final sel = diff == d;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setS(() => diff = d),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? difficultyColor(d) : difficultyBgColor(d),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(difficultyLabel(d),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? Colors.white : difficultyColor(d))),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (titleCtrl.text.isEmpty || mataCtrl.text.isEmpty) return;
                    await context.read<AppProvider>().createTask(
                      title: titleCtrl.text.trim(),
                      mataKuliah: mataCtrl.text.trim(),
                      deadline: deadline,
                      difficulty: diff,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Tambah Tugas', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogField(TextEditingController ctrl, String hint, IconData icon) {
    return Container(
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textHint),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

// ─── Task Card with live status toggle ───
class _TaskCardLive extends StatelessWidget {
  final Task task;
  const _TaskCardLive({required this.task});

  @override
  Widget build(BuildContext context) {
    final daysLeft = task.deadline.difference(DateTime.now()).inDays;
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.dangerLight, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 24),
      ),
      onDismissed: (_) => context.read<AppProvider>().deleteTask(task.id),
      child: FCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 3, height: 50,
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
                  const SizedBox(height: 6),
                  Row(children: [
                    DiffBadge(difficulty: task.difficulty),
                    const SizedBox(width: 8),
                    _StatusBadge(status: task.status),
                  ]),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$daysLeft hari lagi',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: daysLeft <= 2 ? AppColors.danger : AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                _StatusCycleButton(task: task),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TaskStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: statusBgColor(status), borderRadius: BorderRadius.circular(8)),
      child: Text(statusLabel(status), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: statusColor(status))),
    );
  }
}

class _StatusCycleButton extends StatelessWidget {
  final Task task;
  const _StatusCycleButton({required this.task});

  @override
  Widget build(BuildContext context) {
    final nextStatus = _next(task.status);
    return GestureDetector(
      onTap: () => context.read<AppProvider>().updateTaskStatus(task.id, nextStatus),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: statusBgColor(nextStatus), borderRadius: BorderRadius.circular(8)),
        child: Icon(_icon(task.status), color: statusColor(nextStatus), size: 16),
      ),
    );
  }

  TaskStatus _next(TaskStatus s) {
    switch (s) {
      case TaskStatus.belum: return TaskStatus.onProgress;
      case TaskStatus.onProgress: return TaskStatus.selesai;
      case TaskStatus.selesai: return TaskStatus.belum;
    }
  }

  IconData _icon(TaskStatus s) {
    switch (s) {
      case TaskStatus.belum: return Icons.play_arrow_rounded;
      case TaskStatus.onProgress: return Icons.check_rounded;
      case TaskStatus.selesai: return Icons.refresh_rounded;
    }
  }
}
