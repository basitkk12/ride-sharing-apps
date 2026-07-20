import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class DriverBottomNav extends StatelessWidget {
  final int currentIndex;
  const DriverBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: AppColors.accentOrange,
      unselectedItemColor: AppColors.textGrey,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        switch (index) {
          case 0:
            Get.offAllNamed(AppRoutes.driverDashboard);
            break;
          case 1:
            Get.toNamed(AppRoutes.myPostedRides);
            break;
          case 2:
            Get.toNamed(AppRoutes.rideRequests);
            break;
          case 3:
            Get.toNamed(AppRoutes.driverChatList);
            break;
          case 4:
            Get.toNamed(AppRoutes.earnings);
            break;
          case 5:
            Get.toNamed(AppRoutes.profile);
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.list_alt_rounded), label: 'My Rides'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_none_rounded), label: 'Requests'),
        BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), label: 'Chats'),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Earnings'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
      ],
    );
  }
}
