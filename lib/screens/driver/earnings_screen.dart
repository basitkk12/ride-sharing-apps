import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/ride_model.dart';
import '../../services/driver_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import '../../widgets/driver_bottom_nav.dart';

class EarningsScreen extends StatelessWidget {
  EarningsScreen({super.key});

  final DriverService _driverService = DriverService();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      bottomNavigationBar: const DriverBottomNav(currentIndex: 4),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text('Earnings', style: TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17))),
      ),
      body: SafeArea(
        child: StreamBuilder<List<RideModel>>(
          stream: _driverService.streamEarningsHistory(),
          builder: (context, snapshot) {
            final rides = snapshot.data ?? [];
            final weeklyTotals = _weeklyTotals(rides);
            final totalThisWeek = weeklyTotals.fold<double>(0, (sum, v) => sum + v);

            return SingleChildScrollView(
              padding: EdgeInsets.all(Responsive.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('This Week', style: TextStyle(fontSize: Responsive.sp(13), color: AppColors.textGrey)),
                  SizedBox(height: Responsive.h(4)),
                  Text('Rs. ${totalThisWeek.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: Responsive.sp(28), fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  SizedBox(height: Responsive.h(20)),

                  // Simple custom bar chart — no charting package required.
                  SizedBox(
                    height: Responsive.h(140),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(7, (i) {
                        final maxVal = weeklyTotals.reduce((a, b) => a > b ? a : b).clamp(1, double.infinity);
                        final barHeight = (weeklyTotals[i] / maxVal) * Responsive.h(100);
                        final dayLabel = DateFormat('E').format(DateTime.now().subtract(Duration(days: 6 - i))).substring(0, 2);
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: barHeight < 4 ? 4 : barHeight,
                                margin: EdgeInsets.symmetric(horizontal: Responsive.w(4)),
                                decoration: BoxDecoration(
                                  color: AppColors.accentOrange,
                                  borderRadius: BorderRadius.circular(Responsive.w(4)),
                                ),
                              ),
                              SizedBox(height: Responsive.h(6)),
                              Text(dayLabel, style: TextStyle(fontSize: Responsive.sp(10), color: AppColors.textGrey)),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(height: Responsive.h(28)),

                  Text('Recent Rides', style: TextStyle(fontSize: Responsive.sp(15), fontWeight: FontWeight.w700)),
                  SizedBox(height: Responsive.h(12)),
                  if (rides.isEmpty)
                    Text('No completed rides yet.', style: TextStyle(color: AppColors.textGrey, fontSize: Responsive.sp(13)))
                  else
                    ...rides.take(10).map((ride) => Padding(
                          padding: EdgeInsets.only(bottom: Responsive.h(10)),
                          child: Container(
                            padding: EdgeInsets.all(Responsive.w(14)),
                            decoration: BoxDecoration(color: AppColors.scaffoldGrey, borderRadius: BorderRadius.circular(Responsive.w(14))),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${ride.pickup.address} → ${ride.dropoff.address}',
                                          maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: Responsive.sp(13))),
                                      Text(DateFormat('MMM d').format(ride.rideDate),
                                          style: TextStyle(fontSize: Responsive.sp(11), color: AppColors.textGrey)),
                                    ],
                                  ),
                                ),
                                Text('Rs. ${ride.fare.toStringAsFixed(0)}',
                                    style: TextStyle(color: AppColors.accentOrange, fontWeight: FontWeight.w700, fontSize: Responsive.sp(13))),
                              ],
                            ),
                          ),
                        )),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Sums completed-ride fares into the last 7 days, oldest first.
  List<double> _weeklyTotals(List<RideModel> rides) {
    final now = DateTime.now();
    final totals = List<double>.filled(7, 0);
    for (final ride in rides) {
      final diff = now.difference(DateTime(ride.rideDate.year, ride.rideDate.month, ride.rideDate.day)).inDays;
      if (diff >= 0 && diff < 7) {
        totals[6 - diff] += ride.fare;
      }
    }
    return totals;
  }
}
