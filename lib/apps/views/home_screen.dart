import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vehicle_maintainace_tracker/apps/controller/vehicle_controller.dart';
import 'package:vehicle_maintainace_tracker/apps/views/vehicale_details_page.dart';
import 'package:vehicle_maintainace_tracker/apps/views/vehicale_page.dart';
import 'package:vehicle_maintainace_tracker/apps/widgets/summery_header.dart';
import 'package:vehicle_maintainace_tracker/apps/widgets/vehicle_card.dart';

/// HOME PAGE
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VehicleController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vehicle Maintenance',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF020617)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SummaryHeader(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                if (controller.vehicles.isEmpty) {
                  return const Center(
                    child: Text(
                      'No vehicles added yet.\nTap + to add one.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.separated(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: controller.vehicles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final vehicle = controller.vehicles[index];
                    final isDue = controller.isMaintenanceDue(vehicle);
                    final kmLeft = controller.kilometersUntilDue(vehicle);

                    return GestureDetector(
                      onTap: () {
                        Get.to(() => VehicleDetailPage(vehicle: vehicle),
                          transition: Transition.rightToLeftWithFade,
                          duration: const Duration(milliseconds: 250),
                        );
                      },
                      child: VehicleCard(
                        vehicle: vehicle,
                        isDue: isDue,
                        kmLeft: kmLeft,
                        lastServiceDate: controller.lastServiceDateText(vehicle),
                        nextServiceMileage:
                        controller.nextServiceMileageText(vehicle),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.to(() => const AddVehiclePage(),
            transition: Transition.downToUp,
            duration: const Duration(milliseconds: 220),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Vehicle'),
      ),
    );
  }
}