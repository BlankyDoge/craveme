import 'package:equatable/equatable.dart';

class NotificationModel extends Equatable {
  final String title;
  final String message;
  final DateTime time;

  const NotificationModel({
    required this.title,
    required this.message,
    required this.time,
  });

  @override
  List<Object?> get props => [title, message, time];
}
