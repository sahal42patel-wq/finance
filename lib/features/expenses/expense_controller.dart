import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart'; // import kIsWeb
import '../auth/auth_controller.dart';
import '../../core/services/database_helper.dart';
import '../../core/services/encryption_service.dart';
import 'expense_model.dart';

final expenseListProvider =
    StateNotifierProvider<ExpenseController, List<Expense>>((ref) {
      final user = ref.watch(authProvider);
      return ExpenseController(user?.id);
    });

class ExpenseController extends StateNotifier<List<Expense>> {
  final String? userId;

  ExpenseController(this.userId) : super([]) {
    if (userId != null) loadExpenses();
  }

  Future<void> loadExpenses() async {
    if (kIsWeb || userId == null) return; // Web safety or no user
    try {
      await EncryptionService.instance.init(); // Ensure encryption is ready
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        'expenses',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'date DESC',
      );

      // Decrypt Data
      // Decrypt Data and Self-Heal
      final List<Expense> validExpenses = [];

      for (var e in result) {
        final mutableMap = Map<String, dynamic>.from(e);
        try {
          // Decrypt Title
          mutableMap['title'] = EncryptionService.instance.decryptData(
            e['title'] as String,
          );
          // Decrypt Amount
          final amountStr = EncryptionService.instance.decryptData(
            e['amount'] as String,
          );
          mutableMap['amount'] = double.parse(amountStr);

          validExpenses.add(Expense.fromMap(mutableMap));
        } catch (error) {
          debugPrint("CORRUPTED DATA FOUND: ${e['id']}. DELETING...");
          // Self-Healing: Delete the corrupted item immediately
          await db.delete('expenses', where: 'id = ?', whereArgs: [e['id']]);
        }
      }
      state = validExpenses;
    } catch (e) {
      debugPrint("DB Error: $e");
    }
  }

  Future<void> addExpense(Expense expense) async {
    if (kIsWeb) {
      state = [expense, ...state];
      return;
    }
    if (userId == null) return;

    await EncryptionService.instance.init();
    final db = await DatabaseHelper.instance.database;
    final data = expense.toMap();

    // Encrypt Sensitive Data
    data['title'] = EncryptionService.instance.encryptData(expense.title);
    data['amount'] = EncryptionService.instance.encryptData(
      expense.amount.toString(),
    );

    data['user_id'] = userId;

    await db.insert('expenses', data);
    await loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
    state = state.where((e) => e.id != id).toList();
  }
}
