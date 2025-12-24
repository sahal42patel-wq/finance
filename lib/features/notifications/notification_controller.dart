import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'notification_model.dart';

final notificationProvider =
    StateNotifierProvider<NotificationController, List<NotificationModel>>((
      ref,
    ) {
      return NotificationController();
    });

class NotificationController extends StateNotifier<List<NotificationModel>> {
  NotificationController() : super([]);

  void addNotification(String title, String message) {
    final now = DateTime.now();
    final timeStr = DateFormat('MMM d, h:mm a').format(now);

    final notification = NotificationModel(
      title: title,
      message: message,
      time: timeStr,
    );

    state = [notification, ...state];
  }

  void markAllAsRead() {
    state = state
        .map(
          (n) => NotificationModel(
            title: n.title,
            message: n.message,
            time: n.time,
            isUnread: false,
          ),
        )
        .toList();
  }
}
