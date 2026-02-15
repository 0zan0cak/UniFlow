import 'package:flutter/material.dart';
import '../services/db_helper.dart';

class AttendanceHistoryCard extends StatelessWidget {
  final int courseId;
  const AttendanceHistoryCard({super.key, required this.courseId});

  @override
  Widget build(BuildContext context) {
    final dbHelper = DBHelper();
    return FutureBuilder<List<String>>(
      future: dbHelper.getAttendanceLogs(courseId),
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
}
