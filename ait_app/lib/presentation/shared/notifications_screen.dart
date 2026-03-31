import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifProvider = context.watch<NotificationProvider>();
    final notifications = notifProvider.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.notifications),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: AppStrings.markAllRead,
            onPressed: () {
               final user = context.read<AuthProvider>().user;
               if (user != null && user.id != null) {
                  notifProvider.markAllAsRead(user.id!);
               }
            },
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
            final user = context.read<AuthProvider>().user;
            if (user != null && user.id != null) {
              await notifProvider.loadNotifications(user.id!);
            }
        },
        child: notifProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined, size: 60, color: AppColors.textSecondary.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text(AppStrings.noNotifications, style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                       final n = notifications[index];
                       return Dismissible(
                         key: Key(n.id.toString()),
                         direction: DismissDirection.endToStart,
                         background: Container(
                           alignment: Alignment.centerRight,
                           padding: const EdgeInsets.only(right: 20),
                           color: AppColors.error,
                           child: const Icon(Icons.delete, color: Colors.white),
                         ),
                         onDismissed: (_) {
                           notifProvider.deleteNotification(n.id!);
                         },
                         child: Container(
                           color: n.isRead ? Colors.transparent : AppColors.primary.withOpacity(0.05),
                           child: ListTile(
                             onTap: () {
                               if (!n.isRead) notifProvider.markAsRead(n.id!);
                             },
                             leading: CircleAvatar(
                               backgroundColor: AppColors.primary.withOpacity(0.1),
                               child: const Icon(Icons.notifications, color: AppColors.primary, size: 20),
                             ),
                             title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                             subtitle: Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 const SizedBox(height: 4),
                                 Text(n.message),
                                 const SizedBox(height: 4),
                                 Text(
                                    DateFormatter.timeAgo(DateFormatter.parseDate(n.createdAt)), 
                                    style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                 ),
                               ],
                             ),
                             isThreeLine: true,
                           ),
                         ),
                       );
                    },
                  ),
      ),
    );
  }
}
