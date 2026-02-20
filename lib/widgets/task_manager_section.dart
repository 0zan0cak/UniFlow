import 'package:flutter/material.dart';
import '../models/task_group.dart';
import '../models/task_item.dart';

class TaskManagerSection extends StatelessWidget {
  final List<TaskGroup> groups;
  final Map<int, List<TaskItem>> groupItems;
  final Color courseColor;
  final Function(TaskItem, bool) onTaskToggle;
  final Function(TaskItem) onTaskEdit;
  final VoidCallback onAddGroup;

  const TaskManagerSection({
    super.key,
    required this.groups,
    required this.groupItems,
    required this.courseColor,
    required this.onTaskToggle,
    required this.onAddGroup,
    required this.onTaskEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Görev ve Takip",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            IconButton(
              onPressed: onAddGroup,
              icon: const Icon(Icons.add_task, color: Colors.indigo),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (groups.isEmpty)
          _buildEmptyState()
        else
          ...groups.map((group) => _buildGroupCard(group)),
      ],
    );
  }

  Widget _buildGroupCard(TaskGroup group) {
    final items = groupItems[group.id] ?? [];
    int completed = items.where((i) => i.isCompleted).length;
    double progress = group.targetCount > 0 ? completed / group.targetCount : 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        leading: CircularProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[800],
          color: courseColor,
        ),
        title: Text(
          group.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("$completed / ${group.targetCount} Tamamlandı"),
        children: items
            .map(
              (item) => ListTile(
                onTap: () => onTaskEdit(item),
                title: Text(item.title),
                subtitle: Text(
                  item.score != null
                      ? "Not: ${item.score}"
                      : (item.notes ?? "Detay yok"),
                ),
                trailing: Checkbox(
                  value: item.isCompleted,
                  activeColor: courseColor,
                  onChanged: (val) => onTaskToggle(item, val!),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Text(
        "Bu ders için henüz bir Quiz, Ödev veya Etkinlik grubu oluşturmadın.",
        textAlign: TextAlign.center,
      ),
    );
  }
}
