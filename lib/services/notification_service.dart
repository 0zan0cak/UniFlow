import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    // ÇÖZÜM 1: 'settings' artık isimlendirilmiş bir parametre olarak verilmeli
    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Bildirime tıklandığında yapılacak işlemler
      },
    );

    // Android 13+ izinleri için
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    // HEDEF: Seçilen saatten 3 saat öncesini hesapla
    final now = tz.TZDateTime.now(tz.local);

    // Teslim vaktini kütüphane formatına çevir ve 3 saat çıkar
    final reminderTime = tz.TZDateTime.from(
      scheduledDate,
      tz.local,
    ).subtract(const Duration(hours: 3));

    // 3. Eğer hesaplanan vakit geçmişteyse kurma
    if (reminderTime.isBefore(now)) {
      return;
    }

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: reminderTime, // 3 saat öncesine kuruldu
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'uniflow_task_channel_v3',
          'Anlık Bildirimler',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelNotification(int id) async => await _plugin.cancel(id: id);
}
