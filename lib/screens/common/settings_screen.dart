import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen({super.key});

  final RxBool pushNotifications = true.obs;
  final RxBool emailNotifications = true.obs;
  final RxBool darkMode = false.obs;
  final RxString language = 'English'.obs;

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Settings', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(Responsive.pagePadding),
          children: [
            Text('Notifications', style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey, fontWeight: FontWeight.w600)),
            SizedBox(height: Responsive.h(8)),
            Obx(() => _switchTile('Push Notifications', pushNotifications.value, (v) => pushNotifications.value = v)),
            Obx(() => _switchTile('Email Notifications', emailNotifications.value, (v) => emailNotifications.value = v)),
            SizedBox(height: Responsive.h(20)),

            Text('Appearance', style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey, fontWeight: FontWeight.w600)),
            SizedBox(height: Responsive.h(8)),
            Obx(() => _switchTile('Dark Mode', darkMode.value, (v) {
                  darkMode.value = v;
                  Get.snackbar('Coming soon', 'Dark mode theming will be available in a future update.');
                })),
            SizedBox(height: Responsive.h(20)),

            Text('General', style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey, fontWeight: FontWeight.w600)),
            SizedBox(height: Responsive.h(8)),
            Obx(() => ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: Responsive.w(4)),
                  leading: const Icon(Icons.language_rounded, color: AppColors.textGrey),
                  title: Text('Language', style: TextStyle(fontSize: Responsive.sp(14))),
                  trailing: Text(language.value, style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                  onTap: () => _showLanguagePicker(context),
                )),
            ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: Responsive.w(4)),
              leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.textGrey),
              title: Text('Privacy Policy', style: TextStyle(fontSize: Responsive.sp(14))),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.border),
              onTap: () {},
            ),
            ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: Responsive.w(4)),
              leading: const Icon(Icons.description_outlined, color: AppColors.textGrey),
              title: Text('Terms & Conditions', style: TextStyle(fontSize: Responsive.sp(14))),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.border),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: Responsive.w(4)),
      activeThumbColor: AppColors.primary,
      value: value,
      onChanged: onChanged,
      title: Text(label, style: TextStyle(fontSize: Responsive.sp(14))),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Urdu']
              .map((lang) => ListTile(
                    title: Text(lang),
                    onTap: () {
                      language.value = lang;
                      Navigator.pop(ctx);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }
}
