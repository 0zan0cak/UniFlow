class ScheduleItem {
  int? id;
  int courseId;
  int dayIndex;
  String startTime;
  String endTime;
  String? courseName;
  int? colorValue;

  ScheduleItem({
    this.id,
    required this.courseId,
    required this.dayIndex,
    required this.startTime,
    required this.endTime,
    this.courseName,
    this.colorValue,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'day_index': dayIndex,
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  factory ScheduleItem.fromMap(Map<String, dynamic> map, {String? cName}) {
    return ScheduleItem(
      id: map['id'],
      courseId: map['course_id'],
      dayIndex: map['day_index'],
      startTime: map['start_time'],
      endTime: map['end_time'],
      courseName: cName ?? map['name'],
      colorValue: map['color_value'],
    );
  }
}
