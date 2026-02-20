import 'package:flutter/material.dart';
import '../services/db_helper.dart';

class EventsScreen extends StatelessWidget {
  final bool onlyPending;
  const EventsScreen({super.key, this.onlyPending = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(onlyPending ? "Bekleyen Görevler" : "Tüm Etkinlikler"),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DBHelper().getAllTasksWithCourseNames(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();

          // Filtreleme: Eğer onlyPending true ise sadece is_completed == 0 olanları al
          var tasks = snapshot.data!;
          if (onlyPending) {
            tasks = tasks.where((t) => t['is_completed'] == 0).toList();
          }

          return _buildGroupedTaskList(tasks);
        },
      ),
    );
  }

  Widget _buildGroupedTaskList(List<Map<String, dynamic>> tasks) {
    // Veriyi ders adına göre gruplayalım
    Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var task in tasks) {
      String courseName = task['course_name'] ?? "Diğer";
      if (!grouped.containsKey(courseName)) grouped[courseName] = [];
      grouped[courseName]!.add(task);
    }

    return ListView(
      children: grouped.keys.map((courseName) {
        final courseTasks = grouped[courseName]!;
        final courseColor = Color(
          courseTasks.first['color_value'] ?? 0xFF448AFF,
        );

        return ExpansionTile(
          initiallyExpanded: true,
          title: Text(
            courseName,
            style: TextStyle(color: courseColor, fontWeight: FontWeight.bold),
          ),
          children: courseTasks.map((task) {
            return ListTile(
              title: Text(task['title']),
              // BUG FİX: Score ve Deadline burada gösteriliyor
              subtitle: Text(
                "${(task['deadline'] != null && task['deadline'].toString().length >= 16) ? task['deadline'].toString().substring(0, 16) : (task['deadline'] ?? 'Tarih yok')} | Not: ${task['score'] ?? '-'}\n${task['notes'] ?? ''}",
              ),
              trailing: Icon(
                task['is_completed'] == 1
                    ? Icons.check_circle
                    : Icons.pending_actions,
                color: task['is_completed'] == 1 ? Colors.green : Colors.orange,
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
