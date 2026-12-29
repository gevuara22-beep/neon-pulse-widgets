import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../theme/cyber_theme.dart';

class TasksHabitsScreen extends StatefulWidget {
  final NeonPalette palette;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;
  final String quickNote;
  final ValueChanged<String> onAddTask;
  final ValueChanged<String> onToggleTask;
  final ValueChanged<String> onDeleteTask;
  final ValueChanged<String> onIncrementHabit;
  final ValueChanged<String> onResetHabit;
  final ValueChanged<String> onSaveNote;

  const TasksHabitsScreen({
    super.key,
    required this.palette,
    required this.tasks,
    required this.habits,
    required this.quickNote,
    required this.onAddTask,
    required this.onToggleTask,
    required this.onDeleteTask,
    required this.onIncrementHabit,
    required this.onResetHabit,
    required this.onSaveNote,
  });

  @override
  State<TasksHabitsScreen> createState() => _TasksHabitsScreenState();
}

class _TasksHabitsScreenState extends State<TasksHabitsScreen> {
  final TextEditingController _taskCtrl = TextEditingController();
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(text: widget.quickNote);
  }

  @override
  void didUpdateWidget(covariant TasksHabitsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quickNote != widget.quickNote &&
        _noteCtrl.text != widget.quickNote) {
      _noteCtrl.text = widget.quickNote;
    }
  }

  @override
  void dispose() {
    _taskCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submitTask() {
    final text = _taskCtrl.text.trim();
    if (text.isEmpty) return;
    widget.onAddTask(text);
    _taskCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final doneCount = widget.tasks.where((t) => t.done).length;
    final ratio =
        widget.tasks.isEmpty ? 0.0 : doneCount / widget.tasks.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Quick Note
        CyberFrame(
          palette: p,
          showGlow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ملاحظة سريعة تظهر في الويدجت',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: p.primary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _noteCtrl,
                      decoration: const InputDecoration(
                        hintText: 'مثال: اجتماع 4 عصراً أو شرب ماء',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => widget.onSaveNote(_noteCtrl.text.trim()),
                    style: FilledButton.styleFrom(
                      backgroundColor: p.primary,
                      foregroundColor: const Color(0xFF05080F),
                    ),
                    child: const Text('حفظ'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Tasks
        CyberFrame(
          palette: p,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'المهام اليومية',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: p.primary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$doneCount/${widget.tasks.length} مكتمل',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SegmentedNeonBar(
                progress: ratio,
                color: p.secondary,
                height: 7,
                segments: 20,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskCtrl,
                      onSubmitted: (_) => _submitTask(),
                      decoration: const InputDecoration(
                        hintText: 'أضف مهمة جديدة...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _submitTask,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('إضافة'),
                    style: FilledButton.styleFrom(
                      backgroundColor: p.secondary,
                      foregroundColor: const Color(0xFF05080F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.tasks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'لا توجد مهام حالياً. أضف أول مهمة لتظهر على الشاشة الرئيسية.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: p.textDim),
                  ),
                ),
              ...widget.tasks.map(
                (task) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.34),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: task.done
                          ? p.primary.withValues(alpha: 0.35)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: Checkbox(
                      value: task.done,
                      activeColor: p.primary,
                      checkColor: const Color(0xFF05080F),
                      onChanged: (_) => widget.onToggleTask(task.id),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 13,
                        decoration:
                            task.done ? TextDecoration.lineThrough : null,
                        color: task.done ? p.textDim : p.textPrimary,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      color: p.textDim,
                      onPressed: () => widget.onDeleteTask(task.id),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Habits
        CyberFrame(
          palette: p,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تتبع العادات والسلاسل (Streaks)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: p.primary,
                ),
              ),
              const SizedBox(height: 12),
              ...widget.habits.map((h) {
                final progress = (h.streak / h.target).clamp(0.0, 1.0);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.34),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            '${h.label}  🔥 ${h.streak} يوم',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'تصفير',
                            onPressed: () => widget.onResetHabit(h.id),
                            icon: const Icon(Icons.restart_alt, size: 18),
                            color: p.textDim,
                          ),
                          FilledButton(
                            onPressed: () => widget.onIncrementHabit(h.id),
                            style: FilledButton.styleFrom(
                              backgroundColor: p.primary.withValues(alpha: 0.2),
                              foregroundColor: p.primary,
                              side: BorderSide(color: p.primary),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                            ),
                            child: const Text(
                              '+1 يوم',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SegmentedNeonBar(
                        progress: progress,
                        color: p.primary,
                        height: 6,
                        segments: 15,
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
