import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('About App', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(Responsive.pagePadding),
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: Responsive.w(70),
                    height: Responsive.w(70),
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: Icon(Icons.location_on_rounded, color: Colors.white, size: Responsive.w(36)),
                  ),
                  SizedBox(height: Responsive.h(12)),
                  Text('RideShare', style: TextStyle(fontSize: Responsive.sp(18), fontWeight: FontWeight.w700)),
                  SizedBox(height: Responsive.h(4)),
                  Text('Version 1.0.0', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13))),
                ],
              ),
            ),
            SizedBox(height: Responsive.h(28)),
            Text(
              'A smart ride-sharing app that connects riders and drivers, '
              'helping people commute safely, affordably, and sustainably.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(14)),
            ),
            SizedBox(height: Responsive.h(28)),
            Text('1. Information We Collect', style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(14))),
            SizedBox(height: Responsive.h(6)),
            Text(
              'We collect information you provide to us such as your name, phone number, and location data.',
              style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13)),
            ),
            SizedBox(height: Responsive.h(16)),
            Text('2. How We Use Information', style: TextStyle(fontWeight: FontWeight.w700, fontSize: Responsive.sp(14))),
            SizedBox(height: Responsive.h(6)),
            Text(
              'We use your information to provide and improve our services, including matching riders with drivers.',
              style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13)),
            ),
          ],
        ),
      ),
    );
  }
}
