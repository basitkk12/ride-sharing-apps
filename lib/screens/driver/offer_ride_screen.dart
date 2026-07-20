import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/offer_ride_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class OfferRideScreen extends StatelessWidget {
  OfferRideScreen({super.key});

  final OfferRideController controller = Get.put(OfferRideController());
  final _fromController = TextEditingController();
  final _toController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text(
          'Offer a Ride',
          style:
              TextStyle(color: AppColors.textDark, fontSize: Responsive.sp(17)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Responsive.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // One Way / Round Trip toggle
              Obx(() => Row(
                    children: [
                      Expanded(
                        child: _tripTypeTab(
                          'One Way',
                          !controller.isRoundTrip.value,
                          () => controller.isRoundTrip.value = false,
                        ),
                      ),
                      SizedBox(width: Responsive.w(10)),
                      Expanded(
                        child: _tripTypeTab(
                          'Round Trip',
                          controller.isRoundTrip.value,
                          () => controller.isRoundTrip.value = true,
                        ),
                      ),
                    ],
                  )),
              SizedBox(height: Responsive.h(20)),

              // Pickup Location Section
              Text('From',
                  style: TextStyle(
                      fontSize: Responsive.sp(13), color: AppColors.textGrey)),
              SizedBox(height: Responsive.h(6)),
              TextField(
                controller: _fromController,
                onChanged: controller.onFromChanged,
                decoration: _fieldDecoration('Pickup city', Icons.my_location),
              ),
              Obx(() => _suggestionsList(controller.fromSuggestions, (place) {
                    controller.selectFrom(place);
                    _fromController.text = place.displayName;
                    FocusScope.of(context)
                        .unfocus(); // Close keyboard on selection
                  })),
              SizedBox(height: Responsive.h(16)),

              // Destination Location Section
              Text('To',
                  style: TextStyle(
                      fontSize: Responsive.sp(13), color: AppColors.textGrey)),
              SizedBox(height: Responsive.h(6)),
              TextField(
                controller: _toController,
                onChanged: controller.onToChanged,
                decoration: _fieldDecoration(
                    'Destination city', Icons.location_on_outlined),
              ),
              Obx(() => _suggestionsList(controller.toSuggestions, (place) {
                    controller.selectTo(place);
                    _toController.text = place.displayName;
                    FocusScope.of(context)
                        .unfocus(); // Close keyboard on selection
                  })),
              SizedBox(height: Responsive.h(16)),

              // Date and Time Pickers
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Date',
                            style: TextStyle(
                                fontSize: Responsive.sp(13),
                                color: AppColors.textGrey)),
                        SizedBox(height: Responsive.h(6)),
                        Obx(() => _pickerField(
                              Icons.calendar_today_outlined,
                              DateFormat('MMM d, yyyy')
                                  .format(controller.departureDate.value),
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: controller.departureDate.value,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 60)),
                                );
                                if (picked != null) {
                                  controller.departureDate.value = DateTime(
                                    picked.year,
                                    picked.month,
                                    picked.day,
                                    controller.departureDate.value.hour,
                                    controller.departureDate.value.minute,
                                  );
                                }
                              },
                            )),
                      ],
                    ),
                  ),
                  SizedBox(width: Responsive.w(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Time',
                            style: TextStyle(
                                fontSize: Responsive.sp(13),
                                color: AppColors.textGrey)),
                        SizedBox(height: Responsive.h(6)),
                        Obx(() => _pickerField(
                              Icons.access_time_rounded,
                              DateFormat('h:mm a')
                                  .format(controller.departureDate.value),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.fromDateTime(
                                      controller.departureDate.value),
                                );
                                if (picked != null) {
                                  final d = controller.departureDate.value;
                                  controller.departureDate.value = DateTime(
                                      d.year,
                                      d.month,
                                      d.day,
                                      picked.hour,
                                      picked.minute);
                                }
                              },
                            )),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.h(16)),

              // Seats & Price Section
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Seats Available',
                            style: TextStyle(
                                fontSize: Responsive.sp(13),
                                color: AppColors.textGrey)),
                        SizedBox(height: Responsive.h(6)),
                        Obx(() => Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline,
                                      color: AppColors.accentOrange),
                                  onPressed: () => controller.seats.value =
                                      (controller.seats.value > 1)
                                          ? controller.seats.value - 1
                                          : 1,
                                ),
                                Text(
                                  '${controller.seats.value}',
                                  style: TextStyle(
                                      fontSize: Responsive.sp(15),
                                      fontWeight: FontWeight.w700),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: AppColors.accentOrange),
                                  onPressed: () => controller.seats.value =
                                      (controller.seats.value < 8)
                                          ? controller.seats.value + 1
                                          : 8,
                                ),
                              ],
                            )),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price / Seat',
                            style: TextStyle(
                                fontSize: Responsive.sp(13),
                                color: AppColors.textGrey)),
                        SizedBox(height: Responsive.h(6)),
                        TextField(
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.pricePerSeat.value =
                              double.tryParse(v) ??
                                  controller.pricePerSeat.value,
                          decoration: _fieldDecoration(
                              'Rs. 1200', Icons.payments_outlined),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.h(28)),

              // Publish Button
              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: Obx(
                  () => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentOrange,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Responsive.w(12))),
                    ),
                    onPressed: controller.isPublishing.value
                        ? null
                        : () async {
                            final success = await controller.publishRide();
                            if (success) Get.back();
                          },
                    child: controller.isPublishing.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text(
                            'Publish Ride',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.sp(16),
                                fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tripTypeTab(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Responsive.w(10)),
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: Responsive.h(12)),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentOrange : AppColors.scaffoldGrey,
          borderRadius: BorderRadius.circular(Responsive.w(10)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textGrey,
            fontWeight: FontWeight.w600,
            fontSize: Responsive.sp(13),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.textGrey),
      filled: true,
      fillColor: AppColors.scaffoldGrey,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Responsive.w(12)),
          borderSide: BorderSide.none),
    );
  }

  Widget _pickerField(IconData icon, String text,
      {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Responsive.w(12)),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.w(12), vertical: Responsive.h(14)),
        decoration: BoxDecoration(
            color: AppColors.scaffoldGrey,
            borderRadius: BorderRadius.circular(Responsive.w(12))),
        child: Row(
          children: [
            Icon(icon, size: Responsive.w(16), color: AppColors.textGrey),
            SizedBox(width: Responsive.w(8)),
            Expanded(
                child:
                    Text(text, style: TextStyle(fontSize: Responsive.sp(13)))),
          ],
        ),
      ),
    );
  }

  Widget _suggestionsList(List places, void Function(dynamic) onSelect) {
    if (places.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: EdgeInsets.only(top: Responsive.h(6)),
      constraints: BoxConstraints(maxHeight: Responsive.h(200)),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(Responsive.w(12)),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: places.length,
        itemBuilder: (context, index) {
          final place = places[index];
          return ListTile(
            dense: true,
            leading:
                const Icon(Icons.place_outlined, color: AppColors.accentOrange),
            title: Text(
              place.displayName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: Responsive.sp(13)),
            ),
            onTap: () => onSelect(place),
          );
        },
      ),
    );
  }
}
