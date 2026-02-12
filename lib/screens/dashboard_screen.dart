import 'package:flutter/material.dart';
import 'package:uniflow/models/schedule_item.dart';
import '../models/course.dart';
import '../services/db_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DBHelper _dbHelper = DBHelper();
  List<Course> _criticalCourses = [];
  int _totalCourses = 0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // Verileri çekip filtreliyoruz
  Future<void> _refreshData() async {
    final allCourses = await _dbHelper.getAllCourses();
    setState(() {
      _totalCourses = allCourses.length;
      // Sınırın %70'ine gelmiş dersleri "kritik" kabul et
      _criticalCourses = allCourses
          .where((c) => (c.currentAttendance / c.attendanceLimit) >= 0.7)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("UniFlow Özet")),
      body: RefreshIndicator(
        // Aşağı çekince sayfayı yeniler
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 25),
                const Text(
                  "Kritik Devamsızlıklar",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildCriticalList(),
                const SizedBox(height: 10),
                _buildTodaysSchedule(),
                const SizedBox(height: 25),
                _buildQuickActionCard(
                  "Etkinlik Durumu",
                  "GTU 110: 2/6 tamamlandı",
                  Icons.event_available,
                  Colors.orange,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Üstteki Hoşgeldin/Genel Durum Kartı
  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo, Colors.indigo.shade300],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Selam!",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          const Text(
            "Bugün verimli bir gün mü?",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            "Takip edilen ders sayısı: $_totalCourses",
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // Kritik Dersler Listesi (Horizontal Scroll)
  Widget _buildCriticalList() {
    if (_criticalCourses.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.check_circle, color: Colors.green),
          title: Text("Her şey yolunda!"),
          subtitle: Text("Kritik düzeyde devamsızlığın yok."),
        ),
      );
    }

    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _criticalCourses.length,
        itemBuilder: (context, index) {
          final course = _criticalCourses[index];
          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  course.name,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${course.currentAttendance}/${course.attendanceLimit}",
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text("Hakkın kaldı!", style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Yardımcı Kart Widget'ı
  Widget _buildQuickActionCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  Widget _buildTodaysSchedule() {
    // DateTime.now().weekday: Pazartesi için 1, Cuma için 5 döndürür.
    int todayIndex = DateTime.now().weekday;

    return FutureBuilder<List<ScheduleItem>>(
      future: _dbHelper.getScheduleForDay(
        todayIndex,
      ), // DBHelper'daki JOIN'li metod
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Card(
            child: ListTile(
              leading: Icon(Icons.celebration, color: Colors.green),
              title: Text("Bugün dersin yok!"),
              subtitle: Text("Dinlenmek için harika bir gün."),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Bugünkü Programın",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true, // Column içinde düzgün çalışması için
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final item = snapshot.data![index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.school, color: Colors.indigo),
                    ),
                    title: Text(
                      item.courseName ?? "Bilinmeyen Ders",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("${item.startTime} - ${item.endTime}"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
