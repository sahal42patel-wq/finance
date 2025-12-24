import 'dart:convert';
import 'dart:io';
import 'dart:developer' as developer;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

class BackupService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> exportData() async {
    final db = await _dbHelper.database;

    // 1. Fetch all data
    final users = await db.query('users');
    final expenses = await db.query('expenses');
    final goals = await db.query('goals');

    // 2. Create JSON structure
    final data = {
      'version': 1,
      'timestamp': DateTime.now().toIso8601String(),
      'users': users,
      'expenses': expenses,
      'goals': goals,
    };

    final jsonString = jsonEncode(data);

    // 3. Write to temporary file
    final directory = await getTemporaryDirectory();
    final dateStr = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${directory.path}/fintrack_backup_$dateStr.json');
    await file.writeAsString(jsonString);

    // 4. Share file
    // ignore: deprecated_member_use
    await Share.shareXFiles([XFile(file.path)], text: 'FinTrack Data Backup');
  }

  Future<bool> importData() async {
    try {
      // 1. Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) return false;

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      final Map<String, dynamic> data = jsonDecode(jsonString);

      // Validate simple structure
      if (!data.containsKey('users') || !data.containsKey('expenses')) {
        throw Exception("Invalid backup file format");
      }

      final db = await _dbHelper.database;

      await db.transaction((txn) async {
        // 2. Clear existing data
        await txn.delete('expenses');
        await txn.delete('goals');
        await txn.delete('users');

        // 3. Insert new data
        final users = List<Map<String, dynamic>>.from(data['users']);
        for (var u in users) {
          await txn.insert(
            'users',
            u,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        final expenses = List<Map<String, dynamic>>.from(data['expenses']);
        for (var e in expenses) {
          await txn.insert(
            'expenses',
            e,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        final goals = List<Map<String, dynamic>>.from(data['goals']);
        for (var g in goals) {
          await txn.insert(
            'goals',
            g,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });

      return true;
    } catch (e) {
      developer.log("Import failed: $e", name: "BackupService");
      return false;
    }
  }
}
