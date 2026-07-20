import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Help & Support', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(Responsive.pagePadding),
          children: [
            Text('How can we help you?', style: TextStyle(fontSize: Responsive.sp(16), fontWeight: FontWeight.w700)),
            SizedBox(height: Responsive.h(16)),
            _tile(Icons.help_outline_rounded, 'FAQs', 'Answers to common questions'),
            _tile(Icons.chat_bubble_outline_rounded, 'Live Chat', 'Chat with our support team'),
            _tile(Icons.report_problem_outlined, 'Report a Problem', 'Let us know what went wrong'),
            _tile(Icons.email_outlined, 'Email Us', 'support@rideshare.app'),
            _tile(Icons.phone_outlined, 'Call Us', '+92 300 1234567'),
          ],
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String title, String subtitle) {
    return Padding(
      padding: EdgeInsets.only(bottom: Responsive.h(4)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: Responsive.w(4)),
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: TextStyle(fontSize: Responsive.sp(14), fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: Responsive.sp(12), color: AppColors.textGrey)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.border),
        onTap: () {},
      ),
    );
  }
}
