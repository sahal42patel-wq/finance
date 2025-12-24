import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../features/expenses/expense_controller.dart';
import '../../features/expenses/expense_model.dart';
import 'gemini_service.dart';
import 'message_model.dart';

final chatProvider = StateNotifierProvider<AiController, List<ChatMessage>>((
  ref,
) {
  return AiController(ref);
});

final dailyTipProvider = FutureProvider<String>((ref) async {
  final expenses = ref.watch(expenseListProvider);
  if (expenses.isEmpty) return "Add expenses to get AI-powered tips!";

  // Use a simple caching strategy or just fetch:
  // For now, fetch every time expenses change (or could debounce)
  // To avoid spamming API, we might want to store this in a local var or service
  // But for this MVP, we will fetch.

  // However, `watch` on expenseList mean every add/delete triggers API call.
  // Maybe better to only trigger manually or on load.
  // Let's rely on manual refresh or initial load.

  // Actually, to prevent API quota usage on every keystroke/edit,
  // let's pass expenses only when explicitly asked.
  // But FutureProvider re-evaluates when dependencies change.

  final service = GeminiService();
  return await service.generateFinancialTip(expenses);
});

class AiController extends StateNotifier<List<ChatMessage>> {
  final Ref _ref;

  AiController(this._ref) : super([]);

  Future<void> sendMessage(String text) async {
    // Add user message
    state = [...state, ChatMessage(text: text, isUser: true)];

    // Get expenses (Decrypted)
    final expenses = _ref.read(expenseListProvider);

    try {
      final service = GeminiService();

      // Create context string
      final expenseContext = expenses
          .map(
            (e) =>
                "${e.title}: \$${e.amount} (${DateFormat('MM/dd').format(e.date)})",
          )
          .join(", ");

      final prompt =
          """
      You are a helpful financial assistant. Here is a list of the user's recent expenses:
      [$expenseContext]
      
      User Question: "$text"
      
      Answer based on the data provided. You are strictly a financial assistant for this app 'FinTrack'. 
      If the User Question is not related to their expenses, financial advice, or the app features, 
      you MUST reply with: "I can only answer questions about your expenses and financial data."
      Do NOT answer general knowledge questions (e.g., about history, science, generic code, etc.).
      Keep it concise.
      """;

      final response = await service.getAdvice(prompt);
      state = [...state, ChatMessage(text: response, isUser: false)];
    } catch (e) {
      // Fallback to local if offline or error
      final response = _generateLocalResponse(text.toLowerCase(), expenses);
      state = [
        ...state,
        ChatMessage(text: "Offline Mode: $response", isUser: false),
      ];
    }
  }

  String _generateLocalResponse(String query, List<Expense> expenses) {
    if (expenses.isEmpty) {
      return "You don't have any expenses yet. Add some first!";
    }

    // 1. Total Spending
    if (query.contains('total') ||
        query.contains('spent') ||
        query.contains('sum')) {
      final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
      return "Your total spending is ₹${total.toStringAsFixed(2)} across ${expenses.length} transactions.";
    }

    // 2. Highest Expense
    if (query.contains('high') ||
        query.contains('max') ||
        query.contains('expensive')) {
      final maxExpense = expenses.reduce(
        (curr, next) => curr.amount > next.amount ? curr : next,
      );
      return "Your highest expense is '${maxExpense.title}' for ₹${maxExpense.amount} on ${DateFormat('MMM d').format(maxExpense.date)}.";
    }

    // 3. Recent / List
    if (query.contains('recent') ||
        query.contains('last') ||
        query.contains('list')) {
      final recent = expenses
          .take(3)
          .map((e) => "- ${e.title}: ₹${e.amount}")
          .join("\n");
      return "Here are your latest expenses:\n$recent";
    }

    // 4. Count
    if (query.contains('count') || query.contains('how many')) {
      return "You have recorded ${expenses.length} expenses so far.";
    }

    // 5. Help / Greeting
    if (query.contains('hi') ||
        query.contains('hello') ||
        query.contains('help')) {
      return "Hi! I am your Offline Assistant. Ask me:\n- 'Total spent'\n- 'Highest expense'\n- 'Recent expenses'";
    }

    return "I didn't understand that. Try asking for 'total' or 'highest expense'.";
  }
}
