class TaskGroup {
  int? id;
  int courseId;
  String title;
  int targetCount;

  TaskGroup({
    this.id,
    required this.courseId,
    required this.title,
    required this.targetCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'target_count': targetCount,
    };
  }

  factory TaskGroup.fromMap(Map<String, dynamic> map) {
    return TaskGroup(
      id: map['id'],
      courseId: map['course_id'],
      title: map['title'],
      targetCount: map['target_count'],
    );
  }
}
