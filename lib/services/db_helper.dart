import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uniflow/models/schedule_item.dart';
import '../models/course.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  initDb() async {
    String path = join(await getDatabasesPath(), 'uniflow_v1.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE courses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            attendance_limit INTEGER,
            current_attendance INTEGER,
            midterm_grade REAL,
            final_grade REAL,
            quiz_grade REAL,
            homework_grade REAL,
            midterm_weight REAL,
            final_weight REAL,
            quiz_weight REAL,
            homework_weight REAL,
            target_grade REAL,
            color_value INTEGER
            )
          ''');
        await db.execute('''
          CREATE TABLE schedule (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER,
            day_index INTEGER,
            start_time TEXT,
            end_time TEXT,
            FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE
            )
          ''');
        await db.execute('''
          CREATE TABLE attendance_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER,
            absent_date TEXT,
            FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // Belirli bir dersin programını getirmek için
  Future<List<ScheduleItem>> getScheduleForCourse(int courseId) async {
    var dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'schedule',
      where: 'course_id = ?',
      whereArgs: [courseId],
    );
    return maps.map((item) => ScheduleItem.fromMap(item)).toList();
  }

  // Programdan bir saati silmek için
  Future<int> deleteSchedule(int id) async {
    var dbClient = await db;
    return await dbClient.delete('schedule', where: 'id = ?', whereArgs: [id]);
  }

  // Tarihçeli devamsızlık ekleme
  Future<void> addAttendanceLog(int courseId, {String? customDate}) async {
    var dbClient = await db;
    String finalDate =
        customDate ??
        DateTime.now().toString().split(' ')[0]; // Sadece YYYY-MM-DD
    await dbClient.insert('attendance_logs', {
      'course_id': courseId,
      'absent_date': finalDate,
    });
  }

  // Bir dersin tüm devamsızlık tarihlerini getir
  Future<List<String>> getAttendanceLogs(int courseId) async {
    var dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'attendance_logs',
      where: 'course_id = ?',
      whereArgs: [courseId],
    );
    return maps.map((e) => e['absent_date'] as String).toList();
  }

  Future<int> insertSchedule(ScheduleItem item) async {
    var dbClient = await db;
    return await dbClient.insert('schedule', item.toMap());
  }

  Future<List<ScheduleItem>> getScheduleForDay(int dayIndex) async {
    var dbClient = await db;
    // SQL JOIN kullanarak dersin adını da alıyoruz
    final List<Map<String, dynamic>> maps = await dbClient.rawQuery(
      '''
    SELECT s.*, c.name , c.color_value
    FROM schedule s
    JOIN courses c ON s.course_id = c.id
    WHERE s.day_index = ?
    ORDER BY s.start_time ASC
  ''',
      [dayIndex],
    );

    return maps.map((item) => ScheduleItem.fromMap(item)).toList();
  }

  Future<int> insertCourse(Course course) async {
    var dbClient = await db;
    return await dbClient.insert('courses', course.toMap());
  }

  Future<List<Course>> getAllCourses() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query('courses');
    return maps.map((item) => Course.fromMap(item)).toList();
  }

  Future<int> updateCourse(Course course) async {
    var dbClient = await db;
    return await dbClient.update(
      'courses',
      course.toMap(),
      where: 'id = ?',
      whereArgs: [course.id],
    );
  }

  Future<int> deleteCourse(int id) async {
    var dbClient = await db;
    return await dbClient.delete('courses', where: 'id = ?', whereArgs: [id]);
  }
}
