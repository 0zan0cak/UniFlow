import 'package:flutter/material.dart';
import '../models/course.dart';

class GPACalculatorCard extends StatelessWidget {
  final Course course;
  final TextEditingController targetCtrl, vizeCtrl, quizCtrl, hwCtrl, finalCtrl;

  const GPACalculatorCard({
    super.key,
    required this.course,
    required this.targetCtrl,
    required this.vizeCtrl,
    required this.quizCtrl,
    required this.hwCtrl,
    required this.finalCtrl,
  });

  @override
  Widget build(BuildContext context) {
    double target = double.tryParse(targetCtrl.text) ?? 50.0;
    double vize = double.tryParse(vizeCtrl.text) ?? 0;
    double quiz = double.tryParse(quizCtrl.text) ?? 0;
    double hw = double.tryParse(hwCtrl.text) ?? 0;
    double finalGrade = double.tryParse(finalCtrl.text) ?? 0;

    double currentScore =
        (vize * course.midtermWeight) +
        (quiz * course.quizWeight) +
        (hw * course.homeworkWeight);
    double needed = (target - currentScore) / course.finalWeight;
    double guncelOrtalama = currentScore + (finalGrade * course.finalWeight);

    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade800, Colors.indigo.shade500],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            "Güncel Ortalama: ${guncelOrtalama.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Colors.greenAccent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            needed <= 0
                ? "ŞİMDİDEN GEÇTİN! 🎉"
                : "Finalde Gereken: ${needed.toStringAsFixed(1)}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
