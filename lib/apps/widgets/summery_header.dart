import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vehicle_maintainace_tracker/apps/controller/vehicle_controller.dart';


/// SUMMARY HEADER
class SummaryHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VehicleController>();

    return Obx(() {
      final total = controller.vehicles.length;
      final due = controller.vehicles
          .where((v) => controller.isMaintenanceDue(v))
          .length;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF22D3EE), Color(0xFF6366F1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.speed_rounded, size: 32, color: Colors.black),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$total vehicle${total == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    due == 0
                        ? 'All good. No maintenance due.'
                        : '$due vehicle${due == 1 ? ' is' : 's are'} due for service.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

