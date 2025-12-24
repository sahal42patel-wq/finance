import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../auth/auth_controller.dart';
import '../../core/services/database_helper.dart';
import '../../core/services/encryption_service.dart';
import 'goal_model.dart';

final goalListProvider = StateNotifierProvider<GoalController, List<Goal>>((
  ref,
) {
  final user = ref.watch(authProvider);
  return GoalController(user?.id);
});

class GoalController extends StateNotifier<List<Goal>> {
  final String? userId;

  GoalController(this.userId) : super([]) {
    if (userId != null) loadGoals();
  }

  Future<void> loadGoals() async {
    if (kIsWeb || userId == null) return;
    try {
      await EncryptionService.instance.init();
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        'goals',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      final List<Goal> validGoals = [];

      for (var e in result) {
        final mutableMap = Map<String, dynamic>.from(e);
        try {
          // Decrypt strings and parse numbers
          mutableMap['title'] = EncryptionService.instance.decryptData(
            e['title'] as String,
          );

          final targetStr = EncryptionService.instance.decryptData(
            e['target_amount'] as String,
          );
          mutableMap['target_amount'] = double.parse(targetStr);

          final savedStr = EncryptionService.instance.decryptData(
            e['saved_amount'] as String,
          );
          mutableMap['saved_amount'] = double.parse(savedStr);

          final monthlyStr = EncryptionService.instance.decryptData(
            e['monthly_contribution'] as String,
          );
          mutableMap['monthly_contribution'] = double.parse(monthlyStr);

          validGoals.add(Goal.fromMap(mutableMap));
        } catch (error) {
          debugPrint("CORRUPTED GOAL FOUND: ${e['id']}. DELETING...");
          // Self-Healing
          await db.delete('goals', where: 'id = ?', whereArgs: [e['id']]);
        }
      }
      state = validGoals;
    } catch (e) {
      debugPrint("DB Error: $e");
    }
  }

  Future<void> addGoal(Goal goal) async {
    if (userId == null) return;
    await EncryptionService.instance.init();
    final db = await DatabaseHelper.instance.database;
    final data = goal.toMap();

    // Encrypt Data
    data['title'] = EncryptionService.instance.encryptData(goal.title);
    data['target_amount'] = EncryptionService.instance.encryptData(
      goal.targetAmount.toString(),
    );
    data['saved_amount'] = EncryptionService.instance.encryptData(
      goal.savedAmount.toString(),
    );
    data['monthly_contribution'] = EncryptionService.instance.encryptData(
      goal.monthlyContribution.toString(),
    );

    data['user_id'] = userId;
    await db.insert('goals', data);
    state = [goal, ...state];
  }

  Future<void> deleteGoal(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
    state = state.where((e) => e.id != id).toList();
  }
}
