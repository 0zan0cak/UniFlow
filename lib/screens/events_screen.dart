import 'package:flutter/material.dart';
import '../services/db_helper.dart';
import '../models/task_item.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbHelper = DBHelper();

    return Scaffold(
      appBar: AppBar(title: const Text("Tüm Etkinlikler ve Görevler")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // Bu sorguyu DBHelper'a ekleyeceğiz (tüm taskları ders adıyla çeken JOIN)
        future: dbHelper.getAllTasksWithCourseNames(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final tasks = snapshot.data!;
          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(task['color_value'] ?? 0xFF448AFF),
                    child: const Icon(Icons.event, color: Colors.white),
                  ),
                  title: Text(task['title']),
                  subtitle: Text(
                    "${task['course_name']} - ${task['notes'] ?? 'Not yok'}",
                  ),
                  trailing: task['is_completed'] == 1
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.pending, color: Colors.grey),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
