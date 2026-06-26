import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';


class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  int _selectedDayOffset = 0; // 0=today
  bool _isHariMode = true;

  static const int _startHour = 6;
  static const int _endHour = 20;

  final List<DateTime> _week = [];

  @override
  void initState() {
    super.initState();
    _buildWeek();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadForSelected();
    });
  }

  void _buildWeek() {
    _week.clear();
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    for (var i = 0; i < 7; i++) { _week.add(monday.add(Duration(days: i))); }
    _selectedDayOffset = today.weekday - 1; // today
  }

  String get _selectedDateStr {
    final d = _week[_selectedDayOffset];
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  void _loadForSelected() {
    context.read<AppProvider>().loadEventsForDate(_selectedDateStr);
  }

  String _dayName(int weekday) {
    const names = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return names[weekday - 1];
  }

  String _monthYear(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(child: _buildTimeline(app)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 16, top: 18, bottom: 4),
            child: Row(
              children: [
                const Text('Jadwal', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.5)),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showAddEventDialog(context),
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 22),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Text(_monthYear(_week[_selectedDayOffset]),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const Spacer(),
                Container(
                  height: 32,
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      _toggle('Hari', _isHariMode, () => setState(() => _isHariMode = true)),
                      _toggle('Minggu', !_isHariMode, () => setState(() => _isHariMode = false)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 62,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 7,
              itemBuilder: (_, i) {
                final sel = i == _selectedDayOffset;
                final d = _week[i];
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedDayOffset = i);
                    context.read<AppProvider>().loadEventsForDate(
                      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_dayName(d.weekday),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                                color: sel ? Colors.white70 : AppColors.textSecondary)),
                        const SizedBox(height: 3),
                        Text('${d.day}', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                            color: sel ? Colors.white : AppColors.textPrimary)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _toggle(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? AppColors.primary : AppColors.textSecondary)),
      ),
    );
  }

  Widget _buildTimeline(AppProvider app) {
    if (app.eventsLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => _loadForSelected(),
      child: ListView.builder(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 20),
        itemCount: _endHour - _startHour + 1,
        itemBuilder: (_, i) {
          final hour = _startHour + i;
          final events = app.events.where((e) => e.startTime.hour == hour).toList();

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 46,
                child: Padding(
                  padding: const EdgeInsets.only(top: 0),
                  child: Text('${hour.toString().padLeft(2, '0')}.00',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                ),
              ),
              Column(
                children: [
                  const SizedBox(height: 6),
                  Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: events.isNotEmpty ? AppColors.primary : const Color(0xFFD0CEEE),
                    ),
                  ),
                  Container(width: 1.5, height: events.isNotEmpty ? 0 : 46, color: const Color(0xFFE8E7F5)),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    if (events.isEmpty) const SizedBox(height: 56),
                    ...events.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _EventCardLive(event: e),
                        )),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddEventDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 0);
    EventType type = EventType.kuliah;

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
                  const Text('Tambah Event', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  const Spacer(),
                  GestureDetector(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close_rounded, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 20),
              _eventField(titleCtrl, 'Nama event', Icons.event_rounded),
              const SizedBox(height: 12),
              _eventField(locationCtrl, 'Lokasi (opsional)', Icons.location_on_outlined),
              const SizedBox(height: 12),

              // Time pickers
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final t = await showTimePicker(context: ctx, initialTime: startTime,
                            builder: (c, child) => Theme(data: Theme.of(c).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)), child: child!));
                        if (t != null) setS(() => startTime = t);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
                        child: Row(children: [
                          const Icon(Icons.access_time_rounded, color: AppColors.textSecondary, size: 18),
                          const SizedBox(width: 8),
                          Text('${startTime.hour.toString().padLeft(2,'0')}:${startTime.minute.toString().padLeft(2,'0')}',
                              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                        ]),
                      ),
                    ),
                  ),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('→', style: TextStyle(color: AppColors.textSecondary))),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final t = await showTimePicker(context: ctx, initialTime: endTime,
                            builder: (c, child) => Theme(data: Theme.of(c).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)), child: child!));
                        if (t != null) setS(() => endTime = t);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
                        child: Row(children: [
                          const Icon(Icons.access_time_rounded, color: AppColors.textSecondary, size: 18),
                          const SizedBox(width: 8),
                          Text('${endTime.hour.toString().padLeft(2,'0')}:${endTime.minute.toString().padLeft(2,'0')}',
                              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                        ]),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Event type selector
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: EventType.values.map((t) {
                    final sel = type == t;
                    final color = eventColor(t);
                    final bg = eventBgColor(t);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setS(() => type = t),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(color: sel ? color : bg, borderRadius: BorderRadius.circular(20)),
                          child: Row(children: [
                            Icon(eventIcon(t), size: 14, color: sel ? Colors.white : color),
                            const SizedBox(width: 4),
                            Text(eventTypeToString(t), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : color)),
                          ]),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (titleCtrl.text.isEmpty) return;
                    await context.read<AppProvider>().createEvent(
                      title: titleCtrl.text.trim(),
                      date: _selectedDateStr,
                      startHour: startTime.hour, startMinute: startTime.minute,
                      endHour: endTime.hour, endMinute: endTime.minute,
                      type: type,
                      location: locationCtrl.text.trim().isEmpty ? null : locationCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Tambah Event', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eventField(TextEditingController ctrl, String hint, IconData icon) {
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

class _EventCardLive extends StatelessWidget {
  final ScheduleEvent event;
  const _EventCardLive({required this.event});

  @override
  Widget build(BuildContext context) {
    final color = eventColor(event.type);
    final bg = eventBgColor(event.type);
    final icon = eventIcon(event.type);

    return Dismissible(
      key: Key(event.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.dangerLight, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
      ),
      onDismissed: (_) => context.read<AppProvider>().deleteEvent(event.id),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border(left: BorderSide(color: color, width: 3.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.2)),
                  const SizedBox(height: 3),
                  Text(event.timeRange, style: TextStyle(fontSize: 11, color: color.withOpacity(0.75))),
                  if (event.location != null) ...[
                    const SizedBox(height: 3),
                    Row(children: [
                      Icon(Icons.location_on_rounded, size: 11, color: color.withOpacity(0.65)),
                      const SizedBox(width: 2),
                      Text(event.location!, style: TextStyle(fontSize: 11, color: color.withOpacity(0.65))),
                    ]),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
