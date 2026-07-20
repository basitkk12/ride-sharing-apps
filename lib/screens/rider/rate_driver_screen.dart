import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/ride_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class RateDriverScreen extends StatelessWidget {
  RateDriverScreen({super.key});

  final RideService _rideService = RideService();
  final RxDouble rating = 5.0.obs;
  final _reviewController = TextEditingController();
  final RxBool isSubmitting = false.obs;

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final String rideId = Get.arguments as String;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Rate your driver',
            style: TextStyle(
                color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(Responsive.pagePadding),
          child: Column(
            children: [
              CircleAvatar(
                radius: Responsive.w(40),
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Icon(Icons.person,
                    color: AppColors.primary, size: Responsive.w(40)),
              ),
              SizedBox(height: Responsive.h(12)),
              Text('Ali Khan',
                  style: TextStyle(
                      fontSize: Responsive.sp(17),
                      fontWeight: FontWeight.w700)),
              SizedBox(height: Responsive.h(20)),
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1;
                      return IconButton(
                        iconSize: Responsive.w(36),
                        icon: Icon(
                          rating.value >= starValue
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: AppColors.accentYellow,
                        ),
                        onPressed: () => rating.value = starValue.toDouble(),
                      );
                    }),
                  )),
              SizedBox(height: Responsive.h(8)),
              Obx(() => Text(_ratingLabel(rating.value),
                  style: TextStyle(
                      color: AppColors.textGrey, fontSize: Responsive.sp(13)))),
              SizedBox(height: Responsive.h(24)),
              TextField(
                controller: _reviewController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Write a review (optional)',
                  filled: true,
                  fillColor: AppColors.scaffoldGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Responsive.w(12)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: Obx(
                  () => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Responsive.w(12))),
                    ),
                    onPressed: isSubmitting.value
                        ? null
                        : () async {
                            isSubmitting.value = true;
                            await _rideService.rateDriver(
                              rideId,
                              rating: rating.value,
                              review: _reviewController.text.trim(),
                            );
                            isSubmitting.value = false;
                            Get.back();
                            Get.snackbar('Thank you!',
                                'Your review has been submitted.');
                          },
                    child: isSubmitting.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text('Submit Review',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.sp(16),
                                fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ratingLabel(double value) {
    switch (value.toInt()) {
      case 5:
        return 'Excellent!';
      case 4:
        return 'Very comfortable';
      case 3:
        return 'Good';
      case 2:
        return 'Okay';
      default:
        return 'Not great';
    }
  }
}
