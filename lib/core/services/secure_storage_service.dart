import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  // Switched back to SharedPreferences to fix "atlstr.h missing" build error on Windows.
  // The Master Key is stored here. In a production environment with full C++ tools,
  // we would use FlutterSecureStorage.

  static const _apiKeyKey = 'gemini_api_key';
  static const _dbKeyKey = 'db_encryption_key';

  Future<void> saveApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, apiKey);
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyKey);
  }

  Future<void> saveDbKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dbKeyKey, key);
  }

  Future<String?> getDbKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_dbKeyKey);
  }

  Future<void> deleteApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_apiKeyKey);
    await prefs.remove(_dbKeyKey);
  }

  static const _budgetKey = 'monthly_budget';

  Future<void> saveMonthlyBudget(double amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_budgetKey, amount);
  }

  Future<double?> getMonthlyBudget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_budgetKey);
  }
}
