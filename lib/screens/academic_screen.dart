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

  void _showAddCourseDialog() {
    final nameController = TextEditingController();
    final limitController = TextEditingController();

    final vizeWeightController = TextEditingController(text: "30");
    final finalWeightController = TextEditingController(text: "40");
    final quizWeightController = TextEditingController(text: "30");
    final hwWeightController = TextEditingController(text: "0");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Yeni Ders Ekle"),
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
                  labelText: "Devamsızlık Limiti",
                ),
                keyboardType: TextInputType.number,
              ),
              const Divider(height: 30),
              const Text(
                "Not Ağırlıkları (%)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: vizeWeightController,
                      decoration: const InputDecoration(labelText: "Vize"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: finalWeightController,
                      decoration: const InputDecoration(labelText: "Final"),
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
                      decoration: const InputDecoration(labelText: "Quiz"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: hwWeightController,
                      decoration: const InputDecoration(labelText: "Ödev"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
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
                  midtermWeight: double.parse(vizeWeightController.text) / 100,
                  finalWeight: double.parse(finalWeightController.text) / 100,
                  quizWeight: double.parse(quizWeightController.text) / 100,
                  homeworkWeight: double.parse(hwWeightController.text) / 100,
                );
                await _dbHelper.insertCourse(newCourse);
                _loadCourses(); // Listeyi tazele
                Navigator.pop(context);
              }
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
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
                  child: ListTile(
                    title: Text(
                      course.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Devamsızlık: ${course.currentAttendance} / ${course.attendanceLimit}",
                        ),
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
                        // 1. Önce kod içindeki değeri 1 artırıyoruz
                        setState(() {
                          course.currentAttendance++;
                        });

                        // 2. Sonra bu yeni değeri veritabanına kaydediyoruz
                        await _dbHelper.updateCourse(course);
                        await _dbHelper.addAttendanceLog(course.id!);
                        // 3. (Opsiyonel) Her şeyin güncel olduğundan emin olmak için listeyi tekrar çekebiliriz
                        _loadCourses();
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CourseDetailScreen(course: course),
                        ),
                      ).then(
                        (_) => _loadCourses(),
                      ); // Geri dönünce listeyi tazele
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
