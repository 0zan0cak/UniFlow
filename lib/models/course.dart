class Course {
  int? id;
  String name;
  int attendanceLimit;
  int currentAttendance;

  double? midtermGrade;
  double? finalGrade;
  double? quizGrade;
  double? homeworkGrade;

  double midtermWeight;
  double finalWeight;
  double quizWeight;
  double homeworkWeight;

  double? targetGrade;
  int colorValue;

  Course({
    this.id,
    required this.name,
    required this.attendanceLimit,
    this.currentAttendance = 0,
    this.midtermGrade,
    this.finalGrade,
    this.quizGrade,
    this.homeworkGrade,
    this.midtermWeight = 0.3,
    this.finalWeight = 0.4,
    this.quizWeight = 0.3,
    this.homeworkWeight = 0,
    this.targetGrade,
    this.colorValue = 0xFF448AFF,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'attendance_limit': attendanceLimit,
      'current_attendance': currentAttendance,
      'midterm_grade': midtermGrade,
      'final_grade': finalGrade,
      'quiz_grade': quizGrade,
      'homework_grade': homeworkGrade,
      'midterm_weight': midtermWeight,
      'final_weight': finalWeight,
      'quiz_weight': quizWeight,
      'homework_weight': homeworkWeight,
      'target_grade': targetGrade,
      'color_value': colorValue,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'],
      name: map['name'],
      attendanceLimit: map['attendance_limit'],
      currentAttendance: map['current_attendance'],
      midtermGrade: map['midterm_grade'],
      finalGrade: map['final_grade'],
      quizGrade: map['quiz_grade'],
      homeworkGrade: map['homework_grade'],
      midtermWeight: map['midterm_weight'] ?? .3,
      finalWeight: map['final_weight'] ?? .4,
      quizWeight: map['quiz_weight'] ?? .3,
      homeworkWeight: map['homework_weight'] ?? 0.0,
      targetGrade: map['target_grade'],
      colorValue: map['color_value'] ?? 0xFF448AFF,
    );
  }
}
