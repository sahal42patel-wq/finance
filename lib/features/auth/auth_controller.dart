import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/database_helper.dart';
import '../../core/services/email_service.dart';
import 'user_model.dart';

final authProvider = StateNotifierProvider<AuthController, User?>((ref) {
  return AuthController();
});

class AuthController extends StateNotifier<User?> {
  AuthController() : super(null);

  String? _pendingOtp;
  User? _pendingRegistrationUser;

  // New Registration Flow
  Future<String> registerInit(
    String email,
    String password,
    String name,
  ) async {
    // 1. Check if user already exists
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isNotEmpty) {
      throw Exception('Email already registered');
    }

    // 2. Generate OTP
    final otp = _generateOtp();
    _pendingOtp = otp;

    // 3. Store pending user data
    _pendingRegistrationUser = User(
      id: const Uuid().v4(),
      email: email,
      name: name,
      password: _hashPassword(password), // Hashed
    );

    // 4. Send OTP via Email
    await EmailService.sendOtp(email, otp);

    // Return empty string (Token not exposed to UI)
    return '';
  }

  bool verifyOtp(String inputOtp) {
    if (_pendingOtp == inputOtp && _pendingRegistrationUser != null) {
      _finalizeRegistration();
      return true;
    }
    return false;
  }

  Future<void> _finalizeRegistration() async {
    if (_pendingRegistrationUser == null) return;

    final db = await DatabaseHelper.instance.database;
    await db.insert('users', _pendingRegistrationUser!.toMap());

    state = _pendingRegistrationUser; // Log in

    // Cleanup
    _pendingOtp = null;
    _pendingRegistrationUser = null;
  }

  Future<void> login(String email, String password) async {
    final db = await DatabaseHelper.instance.database;

    // 1. Check if user exists check
    final userMaps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (userMaps.isEmpty) {
      throw Exception('User not found');
    }

    final userMap = userMaps.first;
    final storedPassword = userMap['password'] as String;
    final inputHash = _hashPassword(password);

    // 2. Check password
    if (storedPassword == inputHash) {
      // Correct Hash
      state = User.fromMap(userMap);
    } else if (storedPassword == password) {
      // Lazy Migration: Plain text matches
      // Update DB with hash immediately
      await db.update(
        'users',
        {'password': inputHash},
        where: 'id = ?',
        whereArgs: [userMap['id']],
      );
      // Log in with updated data
      final updatedUserMap = Map<String, dynamic>.from(userMap);
      updatedUserMap['password'] = inputHash;
      state = User.fromMap(updatedUserMap);
    } else {
      throw Exception('Invalid Credentials');
    }
  }

  void logout() {
    state = null;
  }

  // Forgot Password Flow
  Future<String> forgotPasswordInit(String email) async {
    final db = await DatabaseHelper.instance.database;

    // 1. Check if user exists
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isEmpty) {
      throw Exception('User not found');
    }

    // 2. Generate OTP
    final otp = _generateOtp();
    _pendingOtp = otp;

    // Store email temporarily for verification step
    _pendingRegistrationUser = User(
      id: '', // Temporary
      email: email,
      name: '', // Temporary
      password: '', // Temporary
    );

    // 3. Send OTP via Email
    await EmailService.sendOtp(email, otp);

    return '';
  }

  Future<void> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    if (_pendingOtp != otp) {
      throw Exception('Invalid OTP');
    }

    if (_pendingRegistrationUser?.email != email) {
      throw Exception('Email mismatch during reset');
    }

    final db = await DatabaseHelper.instance.database;
    final hashedPassword = _hashPassword(newPassword);

    // Update password
    await db.update(
      'users',
      {'password': hashedPassword},
      where: 'email = ?',
      whereArgs: [email],
    );

    // Cleanup
    _pendingOtp = null;
    _pendingRegistrationUser = null;
  }

  String _generateOtp() {
    // Simple 6-digit OTP
    return (100000 + DateTime.now().millisecondsSinceEpoch % 900000).toString();
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
