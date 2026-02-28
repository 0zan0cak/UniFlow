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

  Widget _buildGreetingCard(BuildContext context) {
    // 1. Saate göre selamlama mantığı
    final hour = DateTime.now().hour;
    String greeting = "İyi Geceler 🦉";
    if (hour >= 6 && hour < 12)
      greeting = "Günaydın ☀️";
    else if (hour >= 12 && hour < 18)
      greeting = "İyi Günler 🌤️";
    else if (hour >= 18 && hour < 24)
      greeting = "İyi Akşamlar 🌙";

    // 2. Ekstra paket kurmadan Türkçe tarih formatı
    final now = DateTime.now();
    final months = [
      "Oca",
      "Şub",
      "Mar",
      "Nis",
      "May",
      "Haz",
      "Tem",
      "Ağu",
      "Eyl",
      "Eki",
      "Kas",
      "Ara",
    ];
    final days = ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"];
    String dateText =
        "${now.day} ${months[now.month - 1]} ${days[now.weekday - 1]}";

    // 3. Tema kontrolü
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 30),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E1E1E)
            : Theme.of(context).colorScheme.primary.withOpacity(0.08),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateText,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: isDark ? Colors.grey[400] : Colors.indigo[300],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "$greeting, Şampiyon!", // İsmini veritabanından
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "GTU'da harika bir gün seni bekliyor. Odaklanmaya hazır mısın?",
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.grey[400] : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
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
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreetingCard(context),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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

                      const SizedBox(height: 25),

                      // Program listesinin üstüne bir başlık ekledim, daha şık durur
                      Text(
                        "Bugünün Programı",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildTodaysSchedule(),

                      const SizedBox(height: 25),
                      _buildTaskSummaryCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
