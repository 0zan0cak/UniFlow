import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/schedule_item.dart';
import '../screens/events_screen.dart';
import '../models/course.dart';
import '../services/db_helper.dart';
import '../screens/weekly_schedule_screen.dart';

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

  List<ScheduleItem> _groupBlocks(List<ScheduleItem> items) {
    if (items.isEmpty) return [];

    // 1. Önce saatlere göre sıralama
    items.sort((a, b) => a.startTime.compareTo(b.startTime));

    List<ScheduleItem> grouped = [];
    ScheduleItem currentBlock = items[0];

    for (int i = 1; i < items.length; i++) {
      ScheduleItem nextItem = items[i];

      // 2. Eğer aynı ders ise ve aralarında çok az fark varsa (Blok ders)
      // Burada basitlik için aynı ders olanları o gün için tek aralıkta birleştiriyoruz
      if (nextItem.courseId == currentBlock.courseId) {
        currentBlock.endTime = nextItem.endTime;
      } else {
        grouped.add(currentBlock);
        currentBlock = nextItem;
      }
    }
    grouped.add(currentBlock);
    return grouped;
  }

  DateTime? currentBackPressTime;
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final now = DateTime.now();
        // Eğer son 2 saniyede basılmadıysa uyarı ver
        if (currentBackPressTime == null ||
            now.difference(currentBackPressTime!) >
                const Duration(seconds: 2)) {
          currentBackPressTime = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Çıkmak için tekrar basın"),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          // 2 saniye içinde tekrar basıldıysa uygulamayı kapat
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("UniFlow Dashboard"),
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_view_week),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WeeklyScheduleScreen(),
                ),
              ),
            ),
          ],
        ),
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
                  Text(
                    "Kritik Devamsızlıklar",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildCriticalList(),
                  const SizedBox(height: 10),
                  _buildTodaysSchedule(),
                  const SizedBox(height: 25),
                  _buildTaskSummaryCard(),
                ],
              ),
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

  Widget _buildTaskSummaryCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: ListTile(
        leading: const Icon(Icons.notification_important, color: Colors.orange),
        title: const Text("Bekleyen Görevleri Gör"),
        subtitle: const Text("Teslim tarihi yaklaşan quiz ve ödevler"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EventsScreen(onlyPending: true),
            ),
          );
        },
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
              color: const Color.fromARGB(255, 74, 26, 33),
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
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${course.currentAttendance}/${course.attendanceLimit}",
                      style: const TextStyle(
                        color: Color.fromARGB(255, 255, 255, 255),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Hakkın kaldı!",
                      style: TextStyle(fontSize: 12, color: Colors.amber),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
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
          return _buildEmptyState();
        }

        final groupedItems = _groupBlocks(snapshot.data!);

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: groupedItems.length,
          itemBuilder: (context, index) {
            final item = groupedItems[index];
            return Card(
              color: Color(
                item.colorValue ?? 0xFFFFFFFF,
              ).withOpacity(0.9), // Dersin rengi!
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(Icons.class_, color: Colors.white),
                title: Text(
                  item.courseName ?? "Ders",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  "${item.startTime} - ${item.endTime}",
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Card _buildEmptyState() {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.celebration, color: Colors.green),
        title: Text("Bugün dersin yok!"),
        subtitle: Text("Dinlenmek için harika bir gün."),
      ),
    );
  }
}
