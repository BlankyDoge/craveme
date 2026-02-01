import 'package:flutter/material.dart';
import '/models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  final List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;

  void addNotification(String title, String message) {
    _notifications.insert(0, NotificationModel(title: title, message: message, time: DateTime.now()));
    notifyListeners();
  }
}
