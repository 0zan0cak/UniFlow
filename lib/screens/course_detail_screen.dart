import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/schedule_item.dart';
import '../services/db_helper.dart';
import '../services/notification_service.dart';
import '../widgets/grade_input_section.dart';
import '../widgets/gpa_calculator_card.dart';
import '../widgets/schedule_section.dart';
import '../widgets/attendance_history_card.dart';
import '../models/task_group.dart';
import '../models/task_item.dart';
import '../widgets/task_manager_section.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;
  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  List<TaskGroup> _taskGroups = [];
  Map<int, List<TaskItem>> _groupItems = {};

  final _dbHelper = DBHelper();
  late TextEditingController _vizeCtrl,
      _finalCtrl,
      _quizCtrl,
      _hwCtrl,
      _targetGradeCtrl;

  @override
  void initState() {
    super.initState();
    _vizeCtrl = TextEditingController(
      text: widget.course.midtermGrade?.toString() ?? "",
    );
    _finalCtrl = TextEditingController(
      text: widget.course.finalGrade?.toString() ?? "",
    );
    _quizCtrl = TextEditingController(
      text: widget.course.quizGrade?.toString() ?? "",
    );
    _hwCtrl = TextEditingController(
      text: widget.course.homeworkGrade?.toString() ?? "",
    );
    _targetGradeCtrl = TextEditingController(
      text: widget.course.targetGrade?.toString() ?? "50",
    );

    void refresh() => setState(() {});
    [
      _vizeCtrl,
      _finalCtrl,
      _quizCtrl,
      _hwCtrl,
      _targetGradeCtrl,
    ].forEach((c) => c.addListener(refresh));

    _loadTaskData();
  }

  Future<void> _loadTaskData() async {
    final groups = await _dbHelper.getTaskGroups(widget.course.id!);
    Map<int, List<TaskItem>> itemsMap = {};

    for (var group in groups) {
      final items = await _dbHelper.getTaskItems(group.id!);
      itemsMap[group.id!] = items;
    }

    setState(() {
      _taskGroups = groups;
      _groupItems = itemsMap;
    });
  }

  void _showAddTaskGroupDialog() {
    final titleCtrl = TextEditingController();
    final countCtrl = TextEditingController(text: "5");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Yeni Takip Grubu",
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: "Başlık (Örn: Quizler)",
              ),
            ),
            TextField(
              controller: countCtrl,
              decoration: const InputDecoration(labelText: "Hedef Sayı"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              int count = int.tryParse(countCtrl.text) ?? 5;
              // 1. Grubu oluştur
              int groupId = await _dbHelper.insertTaskGroup(
                TaskGroup(
                  courseId: widget.course.id!,
                  title: titleCtrl.text,
                  targetCount: count,
                ),
              );

              // 2. Hedef sayı kadar boş madde oluştur (Otomasyon)
              for (int i = 1; i <= count; i++) {
                await _dbHelper.insertTaskItem(
                  TaskItem(
                    groupId: groupId,
                    title: "${titleCtrl.text} $i",
                    taskDate: "",
                  ),
                );
              }

              _loadTaskData();
              Navigator.pop(context);
            },
            child: const Text("Oluştur"),
          ),
        ],
      ),
    );
  }

  void _toggleTask(TaskItem item, bool status) async {
    await _dbHelper.updateTaskStatus(item.id!, status);
    _loadTaskData(); // İlerlemeyi (Progress Bar) güncellemek için veriyi tekrar yükle
  }

  Future<void> _saveAllData() async {
    widget.course.midtermGrade = double.tryParse(_vizeCtrl.text);
    widget.course.finalGrade = double.tryParse(_finalCtrl.text);
    widget.course.quizGrade = double.tryParse(_quizCtrl.text);
    widget.course.homeworkGrade = double.tryParse(_hwCtrl.text);
    widget.course.targetGrade = double.tryParse(_targetGradeCtrl.text) ?? 50.0;
    await _dbHelper.updateCourse(widget.course);
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Kaydedildi! ✅")));
  }

  void _showAddScheduleDialog() {
    int selectedDay = 1;
    TimeOfDay startTime = const TimeOfDay(hour: 09, minute: 00);
    TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 45);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            "Ders Saati Seç",
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                value: selectedDay,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: 1,
                    child: Text(
                      "Pazartesi",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text(
                      "Salı",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 3,
                    child: Text(
                      "Çarşamba",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 4,
                    child: Text(
                      "Perşembe",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 5,
                    child: Text(
                      "Cuma",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
                onChanged: (val) => setDialogState(() => selectedDay = val!),
              ),
              ListTile(
                title: Text("Başlangıç: ${startTime.format(context)}"),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: startTime,
                  );
                  if (picked != null) setDialogState(() => startTime = picked);
                },
              ),
              ListTile(
                title: Text("Bitiş: ${endTime.format(context)}"),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: endTime,
                  );
                  if (picked != null) setDialogState(() => endTime = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () async {
                final newItem = ScheduleItem(
                  courseId: widget.course.id!,
                  dayIndex: selectedDay,
                  startTime:
                      "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}",
                  endTime:
                      "${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}",
                );
                await _dbHelper.insertSchedule(newItem);
                Navigator.pop(context);
                setState(() {});
              },
              child: const Text("Ekle"),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTaskDialog(TaskItem item) {
    final scoreCtrl = TextEditingController(text: item.score?.toString() ?? "");
    final notesCtrl = TextEditingController(text: item.notes ?? "");
    DateTime? selectedDate = item.deadline != null
        ? DateTime.tryParse(item.deadline!)
        : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text("${item.title} Düzenle"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: scoreCtrl,
                  decoration: const InputDecoration(
                    labelText: "Aldığın Not",
                    prefixIcon: Icon(Icons.grade),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 15),
                // TARİH SEÇİCİ BUTON
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.calendar_month,
                    color: Colors.indigo,
                  ),
                  title: Text(
                    selectedDate == null
                        ? "Teslim Tarihi Seç"
                        : "Tarih: ${selectedDate.toString().substring(0, 16)}",
                  ),
                  onTap: () async {
                    DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2027),
                    );
                    if (date != null) {
                      TimeOfDay? time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        setDialogState(() {
                          selectedDate = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                ),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: "Açıklama/Etkinlik Detayı",
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () async {
                item.notes = notesCtrl.text;
                item.score = double.tryParse(scoreCtrl.text) ?? 0;

                item.deadline = selectedDate?.toString();
                await _dbHelper.updateTaskItem(item); // Önce veriyi kaydet

                if (selectedDate != null) {
                  // Bildirim servisini çağır
                  await NotificationService().scheduleNotification(
                    id: item.id!,
                    title: "Yaklaşan Görev: ${widget.course.name}",
                    body: "${item.title} için son 3 saat!",
                    scheduledDate: selectedDate!, // Kullanıcının seçtiği saat
                  );
                }

                _loadTaskData();
                Navigator.pop(context);
              },
              child: const Text("Kaydet"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course.name),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveAllData),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GradeInputSection(
              targetCtrl: _targetGradeCtrl,
              vizeCtrl: _vizeCtrl,
              quizCtrl: _quizCtrl,
              hwCtrl: _hwCtrl,
              finalCtrl: _finalCtrl,
            ),
            const SizedBox(height: 20),
            GPACalculatorCard(
              course: widget.course,
              targetCtrl: _targetGradeCtrl,
              vizeCtrl: _vizeCtrl,
              quizCtrl: _quizCtrl,
              hwCtrl: _hwCtrl,
              finalCtrl: _finalCtrl,
            ),
            const SizedBox(height: 20),
            ScheduleSection(
              courseId: widget.course.id!,
              onRefresh: () => setState(() {}),
              onAdd: _showAddScheduleDialog,
            ),
            const SizedBox(height: 20),
            AttendanceHistoryCard(courseId: widget.course.id!),
            const SizedBox(height: 24),
            TaskManagerSection(
              groups: _taskGroups,
              groupItems: _groupItems,
              courseColor: Color(widget.course.colorValue),
              onTaskToggle: _toggleTask,
              onAddGroup: _showAddTaskGroupDialog,
              onTaskEdit: _showEditTaskDialog,
            ),
          ],
        ),
      ),
    );
  }
}
