import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

class EmailService {
  static String? get _username => dotenv.env['EMAIL_USERNAME'];
  static String? get _password => dotenv.env['EMAIL_PASSWORD'];

  static Future<void> sendOtp(String recipientEmail, String otp) async {
    if (kIsWeb) {
      debugPrint(
        'WEB DETECTED: SMTP not supported in browser. Simulating OTP: $otp',
      );
      throw Exception(
        'Browsers cannot send direct emails. View Console for OTP (Simulated).',
      );
    }

    final username = _username;
    final password = _password;

    if (username == null || password == null) {
      throw Exception('Email credentials not found in .env file.');
    }

    final smtpServer = gmail(username, password);

    final message = Message()
      ..from = Address(username, 'Finance Tracker App')
      ..recipients.add(recipientEmail)
      ..subject = 'Your Verification Code'
      ..text = 'Your OTP code is: $otp. Please do not share this code.';

    try {
      final sendReport = await send(message, smtpServer);
      debugPrint('Message sent: $sendReport');
    } on MailerException catch (e) {
      debugPrint('Message not sent.');
      for (var p in e.problems) {
        debugPrint('Problem: ${p.code}: ${p.msg}');
      }
      throw Exception('Failed to send OTP. Check internet or credentials.');
    }
  }
}
