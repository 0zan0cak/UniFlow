import 'package:flutter/material.dart';
import 'package:uniflow/models/schedule_item.dart';
import 'package:uniflow/services/db_helper.dart';

class WeeklyScheduleScreen extends StatelessWidget {
  const WeeklyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5, // Pazartesi - Cuma
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Haftalık Ders Programı"),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: "Pzt"),
              Tab(text: "Sal"),
              Tab(text: "Çar"),
              Tab(text: "Per"),
              Tab(text: "Cum"),
            ],
          ),
        ),
        body: TabBarView(
          children: List.generate(
            5,
            (index) => _DayScheduleList(dayIndex: index + 1),
          ),
        ),
      ),
    );
  }
}

class _DayScheduleList extends StatelessWidget {
  final int dayIndex;
  const _DayScheduleList({required this.dayIndex});

  @override
  Widget build(BuildContext context) {
    final dbHelper = DBHelper();
    return FutureBuilder<List<ScheduleItem>>(
      future: dbHelper.getScheduleForDay(dayIndex),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              "Bu gün dersin yok.",
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: snapshot.data!
              .map(
                (item) => Card(
                  color: Color(item.colorValue ?? 0xFF448AFF),
                  child: ListTile(
                    title: Text(
                      item.courseName ?? "",
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      "${item.startTime} - ${item.endTime}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
