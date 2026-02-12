import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/schedule_item.dart';
import '../services/db_helper.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;
  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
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
    _vizeCtrl.addListener(refresh);
    _finalCtrl.addListener(refresh);
    _quizCtrl.addListener(refresh);
    _hwCtrl.addListener(refresh);
    _targetGradeCtrl.addListener(refresh);
  }

  Future<void> _saveAllData() async {
    widget.course.midtermGrade = double.tryParse(_vizeCtrl.text);
    widget.course.finalGrade = double.tryParse(_finalCtrl.text);
    widget.course.quizGrade = double.tryParse(_quizCtrl.text);
    widget.course.homeworkGrade = double.tryParse(_hwCtrl.text);
    widget.course.targetGrade = double.tryParse(_targetGradeCtrl.text) ?? 50.0;

    await _dbHelper.updateCourse(widget.course);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tüm notlar ve hedef kaydedildi! ✅")),
      );
    }
  }

  void _showAddScheduleDialog() {
    int selectedDay = 1;
    TimeOfDay startTime = const TimeOfDay(hour: 09, minute: 00);
    TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 45);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Ders Saati Aralığı Seç"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                value: selectedDay,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 1, child: Text("Pazartesi")),
                  DropdownMenuItem(value: 2, child: Text("Salı")),
                  DropdownMenuItem(value: 3, child: Text("Çarşamba")),
                  DropdownMenuItem(value: 4, child: Text("Perşembe")),
                  DropdownMenuItem(value: 5, child: Text("Cuma")),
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
                print(
                  "Veritabanına ekleniyor: ${newItem.startTime} - Ders ID: ${newItem.courseId}",
                );

                int result = await _dbHelper.insertSchedule(newItem);
                print("Veritabanı ID: $result");
                Navigator.pop(context);
                setState(() {}); // Bu sayede FutureBuilder tetiklenir
              },
              child: const Text("Programa Ekle"),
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
            _buildGradeInputs(),
            const SizedBox(height: 20),
            _buildCalculatorCard(),
            const SizedBox(height: 20),
            _buildScheduleSection(), // Saatlerin listelendiği yer
            const SizedBox(height: 20),
            _buildAttendanceLogs(), // İŞTE BURASI: Logları ekrana ekledik!
          ],
        ),
      ),
    );
  }

  Widget _buildGradeInputs() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _targetGradeCtrl,
              decoration: const InputDecoration(
                labelText: "Hedef Geçme Notu",
                prefixIcon: Icon(Icons.flag),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _vizeCtrl,
                    decoration: const InputDecoration(labelText: "Vize"),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _quizCtrl,
                    decoration: const InputDecoration(labelText: "Quiz"),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hwCtrl,
                    decoration: const InputDecoration(labelText: "Homework"),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _finalCtrl,
                    decoration: const InputDecoration(labelText: "Final"),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorCard() {
    double target = double.tryParse(_targetGradeCtrl.text) ?? 50.0;
    double vize = double.tryParse(_vizeCtrl.text) ?? 0;
    double quiz = double.tryParse(_quizCtrl.text) ?? 0;
    double hw = double.tryParse(_hwCtrl.text) ?? 0;
    double finalGrade = double.tryParse(_finalCtrl.text) ?? 0;

    double currentScore =
        (vize * widget.course.midtermWeight) +
        (quiz * widget.course.quizWeight) +
        (hw * widget.course.homeworkWeight);

    double needed = (target - currentScore) / widget.course.finalWeight;
    double guncelOrtalama =
        currentScore + (finalGrade * widget.course.finalWeight);

    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade800, Colors.indigo.shade500],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            "Güncel Ortalama: ${guncelOrtalama.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Colors.greenAccent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            needed <= 0
                ? "ŞİMDİDEN GEÇTİN! 🎉"
                : "Finalde Gereken: ${needed.toStringAsFixed(1)}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSection() {
    return FutureBuilder<List<ScheduleItem>>(
      future: _dbHelper.getScheduleForCourse(widget.course.id!),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Column(
            children: [
              const Text("Program henüz eklenmedi."),
              ElevatedButton.icon(
                onPressed: _showAddScheduleDialog,
                icon: const Icon(Icons.add),
                label: const Text("Saat Ekle"),
              ),
            ],
          );
        }
        return Card(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  "Ders Saatleri",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ...snapshot.data!.map(
                (item) => ListTile(
                  leading: const Icon(Icons.access_time, color: Colors.indigo),
                  title: Text(
                    "${_getDayName(item.dayIndex)}: ${item.startTime} - ${item.endTime}",
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await _dbHelper.deleteSchedule(item.id!);
                      setState(() {});
                    },
                  ),
                ),
              ),
              TextButton(
                onPressed: _showAddScheduleDialog,
                child: const Text("+ Başka Saat Ekle"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttendanceLogs() {
    return FutureBuilder<List<String>>(
      future: _dbHelper.getAttendanceLogs(widget.course.id!),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty)
          return const SizedBox();
        return Card(
          child: ExpansionTile(
            leading: const Icon(Icons.history, color: Colors.orange),
            title: const Text("Devamsızlık Geçmişi"),
            subtitle: Text("Toplam ${snapshot.data!.length} kayıt"),
            children: snapshot.data!.reversed
                .map(
                  (tarih) => ListTile(
                    leading: const Icon(
                      Icons.calendar_month,
                      color: Colors.redAccent,
                    ),
                    title: Text(tarih),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  String _getDayName(int index) {
    const days = [
      "",
      "Pazartesi",
      "Salı",
      "Çarşamba",
      "Perşembe",
      "Cuma",
      "Cumartesi",
      "Pazar",
    ];
    return days[index];
  }
}
