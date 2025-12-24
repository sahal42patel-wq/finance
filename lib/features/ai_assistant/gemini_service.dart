import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../core/services/secure_storage_service.dart';

class GeminiService {
  final SecureStorageService _storageService = SecureStorageService();

  Future<String> getAdvice(String prompt) async {
    var apiKey = await _storageService.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      apiKey = dotenv.env['GEMINI_API_KEY'];
    }

    if (apiKey == null || apiKey.isEmpty) {
      return "Please set your Gemini API Key in Settings or .env file.";
    }

    try {
      final response = await http.post(
        Uri.parse(
          "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$apiKey",
        ),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": prompt},
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["candidates"] != null && data["candidates"].isNotEmpty) {
          return data["candidates"][0]["content"]["parts"][0]["text"] ??
              "No response text.";
        }
        return "No candidates returned.";
      } else {
        return "Error: ${response.statusCode} - ${response.body}";
      }
    } catch (e) {
      return "Failed to connect to Gemini: $e";
    }
  }

  Future<Map<String, dynamic>> analyzeBill(String imagePath) async {
    var apiKey = await _storageService.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      apiKey = dotenv.env['GEMINI_API_KEY'];
    }

    if (apiKey == null || apiKey.isEmpty) {
      return {
        'error':
            'Gemini API Key is missing. Please set it in Settings or .env file.',
      };
    }

    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        return {'error': 'Image file not found.'};
      }

      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse(
          "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$apiKey",
        ),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text":
                      "Analyze this receipt. Extract the merchant name, total amount, date, and category. For category, choose strictly from: ['Food', 'Transport', 'Entertainment', 'Shopping', 'Health', 'Other']. Return ONLY valid JSON with keys: merchant (string), amount (number), date (string, ISO format preferred), category (string). Do not start with markdown ticks.",
                },
                {
                  "inline_data": {
                    "mime_type": "image/jpeg",
                    "data": base64Image,
                  },
                },
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["candidates"] != null &&
            data["candidates"].isNotEmpty &&
            data["candidates"][0]["content"]["parts"].isNotEmpty) {
          final String text =
              data["candidates"][0]["content"]["parts"][0]["text"];
          // Clean possible markdown code blocks
          final cleanText = text
              .replaceAll('```json', '')
              .replaceAll('```', '')
              .trim();
          try {
            return jsonDecode(cleanText);
          } catch (e) {
            return {'error': 'Failed to parse AI response: $text'};
          }
        }
        return {'error': 'AI returned no candidates.'};
      } else {
        return {
          'error': 'Gemini Error ${response.statusCode}: ${response.body}',
        };
      }
    } catch (e) {
      debugPrint("Gemini Vision Error: $e");
      return {'error': 'Connection failed: $e'};
    }
  }

  Future<String> generateFinancialTip(List<dynamic> expenses) async {
    var apiKey = await _storageService.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      apiKey = dotenv.env['GEMINI_API_KEY'];
    }

    if (apiKey == null || apiKey.isEmpty) {
      return "Please set your Gemini API Key to get AI tips.";
    }

    if (expenses.isEmpty) {
      return "Track some expenses to get personalized AI tips!";
    }

    // Format expenses for the prompt
    final expenseSummary = expenses
        .take(10)
        .map((e) {
          return "${e.title}: \$${e.amount} (${e.category})";
        })
        .join(", ");

    final prompt =
        "Based on these recent expenses: [$expenseSummary], give me one single, short, 1-sentence specific financial tip or observation. Be friendly and encouraging. Don't use markdown.";

    return await getAdvice(prompt);
  }
}
