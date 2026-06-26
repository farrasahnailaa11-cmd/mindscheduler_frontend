import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

// ─── WHITE CARD ───
class FCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;

  const FCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color ?? AppColors.cardBg,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6B63D8).withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

// ─── DIFFICULTY BADGE ───
class DiffBadge extends StatelessWidget {
  final TaskDifficulty difficulty;
  const DiffBadge({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: difficultyBgColor(difficulty),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        difficultyLabel(difficulty),
        style: TextStyle(
          color: difficultyColor(difficulty),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── STATUS BADGE ───
class StatusBadge extends StatelessWidget {
  final TaskStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusBgColor(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusLabel(status),
        style: TextStyle(
          color: statusColor(status),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── BOTTOM NAV BAR (matches Figma exactly) ───
class FBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const FBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const _items = [
    _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
    _NavItem(icon: Icons.calendar_month_rounded, label: 'Jadwal'),
    _NavItem(icon: Icons.check_circle_outline_rounded, label: 'Tugas'),
    _NavItem(icon: Icons.trending_up_rounded, label: 'Insight'),
    _NavItem(icon: Icons.favorite_rounded, label: 'Mood & Stress'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x146B63D8),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(_items.length, (i) {
            final selected = i == selectedIndex;
            final item = _items[i];
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Center(
                  child: selected
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(item.icon,
                                  color: AppColors.primary, size: 18),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  item.label,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Icon(item.icon,
                          color: AppColors.textHint, size: 22),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

// ─── SECTION TITLE ───
class SectionTitle extends StatelessWidget {
  final String text;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  const SectionTitle(this.text, {super.key, this.trailing, this.onTrailingTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(
              trailing!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

// ─── TASK CARD (matches Figma) ───
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final daysLeft =
        task.deadline.difference(DateTime.now()).inDays;
    final isUrgent = daysLeft <= 2 && task.status != TaskStatus.selesai;

    return FCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.mataKuliah,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  DiffBadge(difficulty: task.difficulty),
                  const SizedBox(height: 6),
                  StatusBadge(status: task.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Deadline row
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 13,
                color: isUrgent ? AppColors.danger : AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                'Deadline: ${task.deadline.day} ${_monthName(task.deadline.month)} ${task.deadline.year} 23:59',
                style: TextStyle(
                  fontSize: 11,
                  color: isUrgent ? AppColors.danger : AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          // Urgent warning
          if (isUrgent) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.dangerLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      size: 13, color: AppColors.danger),
                  const SizedBox(width: 6),
                  Text(
                    'Deadline dalam $daysLeft hari! Segera kerjakan.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _monthName(int m) {
    const names = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return names[m];
  }
}

// ─── DIFFICULTY DISTRIBUTION BAR ───
class DifficultyBar extends StatelessWidget {
  final List<Task> tasks;
  const DifficultyBar({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    if (total == 0) return const SizedBox.shrink();
    final hard =
        tasks.where((t) => t.difficulty == TaskDifficulty.hard).length;
    final medium =
        tasks.where((t) => t.difficulty == TaskDifficulty.medium).length;
    final easy =
        tasks.where((t) => t.difficulty == TaskDifficulty.easy).length;

    return FCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distribusi Kesulitan Tugas',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                if (hard > 0)
                  Expanded(
                      flex: hard,
                      child: Container(height: 10, color: AppColors.danger)),
                if (medium > 0)
                  Expanded(
                      flex: medium,
                      child: Container(height: 10, color: AppColors.warning)),
                if (easy > 0)
                  Expanded(
                      flex: easy,
                      child: Container(height: 10, color: AppColors.success)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _legend(AppColors.danger,
                  'Hard ${(hard / total * 100).toInt()}%'),
              const SizedBox(width: 16),
              _legend(AppColors.warning,
                  'Medium ${(medium / total * 100).toInt()}%'),
              const SizedBox(width: 16),
              _legend(AppColors.success,
                  'Easy ${(easy / total * 100).toInt()}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color c, String label) => Row(
        children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
        ],
      );
}
