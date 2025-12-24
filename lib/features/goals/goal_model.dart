import 'package:uuid/uuid.dart';

class Goal {
  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime targetDate;
  final double monthlyIncome; // For AI calculation
  final double monthlyContribution; // Calculated or manual

  Goal({
    String? id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.targetDate,
    this.monthlyIncome = 0,
    this.monthlyContribution = 0,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'target_amount': targetAmount,
      'saved_amount': savedAmount,
      'target_date': targetDate.toIso8601String(),
      'monthly_contribution': monthlyContribution,
    };
  }

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'],
      title: map['title'],
      targetAmount: map['target_amount'],
      savedAmount: map['saved_amount'],
      targetDate: DateTime.parse(map['target_date']),
      monthlyContribution: map['monthly_contribution'],
    );
  }
}
