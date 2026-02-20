import 'package:flutter/material.dart';
import '../models/schedule_item.dart';
import '../services/db_helper.dart';

class ScheduleSection extends StatelessWidget {
  final int courseId;
  final VoidCallback onRefresh;
  final VoidCallback onAdd;

  const ScheduleSection({
    super.key,
    required this.courseId,
    required this.onRefresh,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final dbHelper = DBHelper();
    return FutureBuilder<List<ScheduleItem>>(
      future: dbHelper.getScheduleForCourse(courseId),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Column(
            children: [
              Text(
                "Program yok.",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              ElevatedButton(onPressed: onAdd, child: const Text("Saat Ekle")),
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
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await dbHelper.deleteSchedule(item.id!);
                      onRefresh();
                    },
                  ),
                ),
              ),
              TextButton(onPressed: onAdd, child: const Text("+ Saat Ekle")),
            ],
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
