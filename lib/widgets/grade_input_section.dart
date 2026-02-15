import 'package:flutter/material.dart';

class GradeInputSection extends StatelessWidget {
  final TextEditingController targetCtrl, vizeCtrl, quizCtrl, hwCtrl, finalCtrl;

  const GradeInputSection({
    super.key,
    required this.targetCtrl,
    required this.vizeCtrl,
    required this.quizCtrl,
    required this.hwCtrl,
    required this.finalCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: targetCtrl,
              decoration: const InputDecoration(
                labelText: "Hedef Geçme Notu",
                prefixIcon: Icon(Icons.flag),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: vizeCtrl,
                    decoration: const InputDecoration(labelText: "Vize"),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: quizCtrl,
                    decoration: const InputDecoration(labelText: "Quiz"),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: hwCtrl,
                    decoration: const InputDecoration(labelText: "Homework"),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: finalCtrl,
                    decoration: const InputDecoration(labelText: "Final"),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
