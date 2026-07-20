import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Profile', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: uid == null ? null : FirebaseFirestore.instance.collection('users').doc(uid).get(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data();
            final name = data?['fullName'] ?? FirebaseAuth.instance.currentUser?.displayName ?? 'User';
            final email = data?['email'] ?? FirebaseAuth.instance.currentUser?.email ?? '';
            final phone = data?['phone'] ?? '';

            return ListView(
              padding: EdgeInsets.all(Responsive.pagePadding),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: Responsive.w(40),
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        child: Icon(Icons.person, color: AppColors.primary, size: Responsive.w(40)),
                      ),
                      SizedBox(height: Responsive.h(12)),
                      Text(name, style: TextStyle(fontSize: Responsive.sp(18), fontWeight: FontWeight.w700)),
                      SizedBox(height: Responsive.h(4)),
                      if (phone.toString().isNotEmpty)
                        Text(phone, style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                      if (email.toString().isNotEmpty)
                        Text(email, style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                    ],
                  ),
                ),
                SizedBox(height: Responsive.h(28)),

                _menuTile(Icons.edit_outlined, 'Edit Profile', () => Get.toNamed(AppRoutes.editProfile)),
                _menuTile(Icons.receipt_long_outlined, 'My Bookings', () => Get.toNamed(AppRoutes.rideHistory)),
                _menuTile(Icons.notifications_none_rounded, 'Notifications', () => Get.toNamed(AppRoutes.notifications)),
                _menuTile(Icons.settings_outlined, 'Settings', () => Get.toNamed(AppRoutes.settings)),
                _menuTile(Icons.help_outline_rounded, 'Help & Support', () => Get.toNamed(AppRoutes.helpSupport)),
                _menuTile(Icons.info_outline_rounded, 'About App', () => Get.toNamed(AppRoutes.aboutApp)),
                SizedBox(height: Responsive.h(12)),

                _menuTile(
                  Icons.logout_rounded,
                  'Logout',
                  () => _confirmLogout(context),
                  color: AppColors.danger,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _menuTile(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return Padding(
      padding: EdgeInsets.only(bottom: Responsive.h(4)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: Responsive.w(4)),
        leading: Icon(icon, color: color ?? AppColors.textGrey),
        title: Text(label, style: TextStyle(fontSize: Responsive.sp(14), color: color ?? AppColors.textDark, fontWeight: FontWeight.w500)),
        trailing: color == null ? const Icon(Icons.chevron_right_rounded, color: AppColors.border) : null,
        onTap: onTap,
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await FirebaseAuth.instance.signOut();
              Get.offAllNamed(AppRoutes.login);
            },
            child: const Text('Logout', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
