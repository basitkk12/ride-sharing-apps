import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class NotificationItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  const NotificationItem({required this.icon, required this.title, required this.subtitle, required this.time});
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _items = [
    NotificationItem(icon: Icons.check_circle_outline, title: 'Ride request accepted', subtitle: 'Your ride has been confirmed.', time: '2h ago'),
    NotificationItem(icon: Icons.message_outlined, title: 'New message', subtitle: 'You sent a message to your driver.', time: '5h ago'),
    NotificationItem(icon: Icons.star_border_rounded, title: 'Trip completed', subtitle: 'Rate your last ride.', time: '1d ago'),
  ];

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Notifications', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
        actions: [TextButton(onPressed: () {}, child: const Text('Clear All'))],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.all(Responsive.pagePadding),
          itemCount: _items.length,
          separatorBuilder: (_, __) => SizedBox(height: Responsive.h(10)),
          itemBuilder: (context, index) {
            final item = _items[index];
            return Container(
              padding: EdgeInsets.all(Responsive.w(14)),
              decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(14))),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: Responsive.w(20),
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Icon(item.icon, color: AppColors.primary, size: Responsive.w(20)),
                  ),
                  SizedBox(width: Responsive.w(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(13.5))),
                        SizedBox(height: Responsive.h(2)),
                        Text(item.subtitle, style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(12))),
                      ],
                    ),
                  ),
                  Text(item.time, style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(10.5))),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
