import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔔 Dummy notification (nanti bisa dari Firebase / FCM)
    final List<_NotificationItem> notifications = [
      _NotificationItem(
        title: 'Resep Baru!',
        message: 'Coba resep Ayam Goreng Crispy terbaru.',
        time: '5 menit lalu',
      ),
      _NotificationItem(
        title: 'Favoritmu',
        message: 'Resep favoritmu sedang trending!',
        time: '1 jam lalu',
      ),
      _NotificationItem(
        title: 'Pantry Mode',
        message: 'Kamu bisa buat 3 resep dari bahanmu.',
        time: 'Hari ini',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔔 TITLE
          Text('Notifikasi', style: Theme.of(context).textTheme.headlineLarge),

          const SizedBox(height: 16),

          /// 📋 LIST
          Expanded(
            child: notifications.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada notifikasi',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = notifications[index];

                      return ListTile(
                        leading: const Icon(Icons.notifications_outlined),
                        title: Text(item.title),
                        subtitle: Text(item.message),
                        trailing: Text(
                          item.time,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// 🧱 MODEL INTERNAL (cukup di screen ini)
class _NotificationItem {
  final String title;
  final String message;
  final String time;

  _NotificationItem({
    required this.title,
    required this.message,
    required this.time,
  });
}
