class TaskItem {
  int? id;
  int groupId;
  String title;
  String taskDate;
  bool isCompleted;
  double? score;
  String? notes;
  String? deadline;

  TaskItem({
    this.id,
    required this.groupId,
    required this.title,
    required this.taskDate,
    this.isCompleted = false,
    this.score,
    this.notes,
    this.deadline,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'title': title,
      'task_date': taskDate,
      'is_completed': isCompleted ? 1 : 0,
      'score': score,
      'notes': notes,
      'deadline': deadline,
    };
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'],
      groupId: map['group_id'],
      title: map['title'],
      taskDate: map['task_date'] ?? "",
      isCompleted: map['is_completed'] == 1,
      score: map['score'],
      notes: map['notes'],
      deadline: map['deadline'],
    );
  }
}
