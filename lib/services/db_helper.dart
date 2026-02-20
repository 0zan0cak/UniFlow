import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uniflow/models/schedule_item.dart';
import '../models/course.dart';
import '../models/task_group.dart';
import '../models/task_item.dart';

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
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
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
            duration INTEGER,
            FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE task_groups (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER,
            title TEXT,
            target_count INTEGER,
            FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE task_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            group_id INTEGER,
            title TEXT,
            task_date TEXT,
            is_completed INTEGER DEFAULT 0,
            score REAL,
            notes TEXT,
            deadline TEXT,
            FOREIGN KEY (group_id) REFERENCES task_groups (id) ON DELETE CASCADE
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
  Future<void> addAttendanceLog(
    int courseId,
    int duration, {
    String? customDate,
  }) async {
    var dbClient = await db;
    String finalDate =
        customDate ??
        DateTime.now().toString().split(' ')[0]; // Sadece YYYY-MM-DD
    await dbClient.insert('attendance_logs', {
      'course_id': courseId,
      'absent_date': finalDate,
      'duration': duration,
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

  //--------------Tasks---------
  // Görev Gruplarını Çek (Örn: OOP dersine ait tüm grupları getir)
  Future<List<TaskGroup>> getTaskGroups(int courseId) async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'task_groups',
      where: 'course_id = ?',
      whereArgs: [courseId],
    );
    return maps.map((m) => TaskGroup.fromMap(m)).toList();
  }

  // Grubun içindeki maddeleri çek (Örn: 'Quizler' grubundaki 10 quizi getir)
  Future<List<TaskItem>> getTaskItems(int groupId) async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'task_items',
      where: 'group_id = ?',
      whereArgs: [groupId],
    );
    return maps.map((m) => TaskItem.fromMap(m)).toList();
  }

  // Bir görevi tamamlandı/tamamlanmadı olarak güncelle (Toggle)
  Future<void> updateTaskStatus(int taskId, bool status) async {
    final dbClient = await db;
    await dbClient.update(
      'task_items',
      {'is_completed': status ? 1 : 0},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  Future<void> updateTaskItem(TaskItem item) async {
    final dbClient = await db;
    await dbClient.update(
      'task_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // --- Yeni Görev Grubu Ekle (Insert) ---
  Future<int> insertTaskGroup(TaskGroup group) async {
    final dbClient = await db;
    return await dbClient.insert('task_groups', group.toMap());
  }

  // --- Yeni Görev Maddesi Ekle (Insert) ---
  Future<int> insertTaskItem(TaskItem item) async {
    final dbClient = await db;
    return await dbClient.insert('task_items', item.toMap());
  }

  Future<int> deleteTaskGroup(int groupId) async {
    var dbClient = await db;
    return await dbClient.delete(
      'task_groups',
      where: 'id = ?',
      whereArgs: [groupId],
    );
  }

  Future<List<Map<String, dynamic>>> getAllTasksWithCourseNames() async {
    final dbClient = await db;
    return await dbClient.rawQuery('''
    SELECT ti.*, tg.title as group_title, c.name as course_name, c.color_value
    FROM task_items ti
    JOIN task_groups tg ON ti.group_id = tg.id
    JOIN courses c ON tg.course_id = c.id
    ORDER BY ti.is_completed ASC
  ''');
  }
}
