import 'package:flutter/material.dart';
import 'package:uniflow/screens/course_detail_screen.dart';
import '../models/course.dart';
import '../services/db_helper.dart';

class AcademicScreen extends StatefulWidget {
  const AcademicScreen({super.key});

  @override
  State<AcademicScreen> createState() => _AcademicScreenState();
}

class _AcademicScreenState extends State<AcademicScreen> {
  final DBHelper _dbHelper = DBHelper();
  List<Course> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final data = await _dbHelper.getAllCourses();
    setState(() {
      _courses = data;
    });
  }

  // YENİ EKLENEN: Saat seçme pop-up'ı (Dialog)
  Future<int> _showAbsenceDialog(BuildContext context) async {
    int selectedHours = 2; // Varsayılan 2 saat

    return await showDialog<int>(
          context: context,
          builder: (context) {
            return StatefulBuilder(
              builder: (context, setDialogState) {
                return AlertDialog(
                  title: const Text("Devamsızlık Ekle"),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Bugün bu dersten kaç saat yok yazıldın?"),
                      const SizedBox(height: 20),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment<int>(value: 1, label: Text('1 Saat')),
                          ButtonSegment<int>(value: 2, label: Text('2 Saat')),
                          ButtonSegment<int>(value: 3, label: Text('3 Saat')),
                        ],
                        selected: {selectedHours},
                        onSelectionChanged: (Set<int> newSelection) {
                          setDialogState(() {
                            selectedHours = newSelection.first;
                          });
                        },
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, 0), // İptal ise 0 dön
                      child: const Text("İptal"),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(
                        context,
                        selectedHours,
                      ), // Kaydet ise seçilen saati dön
                      child: const Text("Kaydet"),
                    ),
                  ],
                );
              },
            );
          },
        ) ??
        0; // Boşluğa basıp kapatırsa 0 dönsün
  }

  void _showAddCourseDialog() {
    final nameController = TextEditingController();
    final limitController = TextEditingController();
    final vizeWeightController = TextEditingController(text: "40");
    final finalWeightController = TextEditingController(text: "50");
    final quizWeightController = TextEditingController(text: "10");
    final hwWeightController = TextEditingController(text: "0");

    final List<int> colorPalette = [
      0xFFF44336,
      0xFFE91E63,
      0xFF9C27B0,
      0xFF673AB7,
      0xFF3F51B5,
      0xFF2196F3,
      0xFF03A9F4,
      0xFF00BCD4,
      0xFF009688,
      0xFF4CAF50,
      0xFF8BC34A,
      0xFFCDDC39,
      0xFFFFEB3B,
      0xFFFFC107,
      0xFFFF9800,
      0xFFFF5722,
    ];

    int selectedColor = colorPalette[(_courses.length) % colorPalette.length];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                "Yeni Ders Ekle",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Ders Adı"),
                    ),
                    TextField(
                      controller: limitController,
                      decoration: const InputDecoration(
                        labelText:
                            "Devamsızlık Limiti (Saat)", // Saat olduğunu belirttik
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const Divider(height: 30),
                    Text(
                      "Not Ağırlıkları (%)",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: vizeWeightController,
                            decoration: const InputDecoration(
                              labelText: "Vize",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: finalWeightController,
                            decoration: const InputDecoration(
                              labelText: "Final",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: quizWeightController,
                            decoration: const InputDecoration(
                              labelText: "Quiz",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: hwWeightController,
                            decoration: const InputDecoration(
                              labelText: "Ödev",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Ders Rengi Seç:",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: colorPalette.map((colorValue) {
                        return GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedColor = colorValue),
                          child: CircleAvatar(
                            backgroundColor: Color(colorValue),
                            radius: 18,
                            child: selectedColor == colorValue
                                ? const Icon(
                                    Icons.check,
                                    size: 20,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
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
                    if (nameController.text.isNotEmpty &&
                        limitController.text.isNotEmpty) {
                      final newCourse = Course(
                        name: nameController.text,
                        attendanceLimit: int.parse(limitController.text),
                        colorValue: selectedColor,
                        midtermWeight:
                            double.parse(vizeWeightController.text) / 100,
                        finalWeight:
                            double.parse(finalWeightController.text) / 100,
                        quizWeight:
                            double.parse(quizWeightController.text) / 100,
                        homeworkWeight:
                            double.parse(hwWeightController.text) / 100,
                      );
                      await _dbHelper.insertCourse(newCourse);
                      _loadCourses();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Kaydet"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Derslerim")),
      body: _courses.isEmpty
          ? const Center(child: Text("Henüz ders eklemedin."))
          : ListView.builder(
              itemCount: _courses.length,
              itemBuilder: (context, index) {
                final course = _courses[index];
                double progress =
                    course.currentAttendance / course.attendanceLimit;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  elevation: 3,
                  child: ListTile(
                    leading: Container(
                      width: 6,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(course.colorValue),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    title: Text(
                      course.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Devamsızlık: ${course.currentAttendance} Saat / ${course.attendanceLimit} Saat",
                        ), // Artık saat yazıyor
                        const SizedBox(height: 5),
                        LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          backgroundColor: Colors.grey[200],
                          color: progress >= 0.8
                              ? Colors.red
                              : (progress >= 0.5
                                    ? Colors.orange
                                    : Colors.green),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: Colors.indigo,
                      ),
                      onPressed: () async {
                        // 1. Önce Takvimi açıyoruz
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2025),
                          lastDate: DateTime.now(),
                          helpText: "Devamsızlık Tarihi Seç",
                        );

                        if (pickedDate != null) {
                          // 2. Takvimden sonra SAAT sorusunu soruyoruz
                          int missedHours = await _showAbsenceDialog(context);

                          // 3. Eğer iptale basmadıysa verileri güncelliyoruz
                          if (missedHours > 0) {
                            String formattedDate = pickedDate.toString().split(
                              ' ',
                            )[0];

                            setState(() {
                              // Artık +1 değil, kullanıcının seçtiği SAAT kadar ekliyoruz
                              course.currentAttendance += missedHours;
                            });

                            await _dbHelper.updateCourse(course);

                            // Loga ekleme (Şimdilik mevcut logu çağırıyoruz)
                            await _dbHelper.addAttendanceLog(
                              course.id!,
                              missedHours,
                              customDate: formattedDate,
                            );
                          }
                        }
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CourseDetailScreen(course: course),
                        ),
                      ).then((_) => _loadCourses());
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCourseDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
