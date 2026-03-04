import 'package:flutter/material.dart';

import '../models/vehicle_and_maintanance_model.dart';

/// VEHICLE CARD
class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final bool isDue;
  final int kmLeft;
  final String lastServiceDate;
  final String nextServiceMileage;

  const VehicleCard({super.key,
    required this.vehicle,
    required this.isDue,
    required this.kmLeft,
    required this.lastServiceDate,
    required this.nextServiceMileage,
  });

  @override
  Widget build(BuildContext context) {
    final icon = vehicle.type == VehicleType.car
        ? Icons.directions_car_rounded
        : Icons.two_wheeler_rounded;

    final typeLabel =
    vehicle.type == VehicleType.car ? 'Car' : 'Bike';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF020617)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: isDue ? Colors.redAccent.withOpacity(0.6) : Colors.white24,
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: isDue
                ? Colors.redAccent.withOpacity(0.3)
                : Colors.cyanAccent.withOpacity(0.15),
            blurRadius: 14,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDue
                    ? Colors.redAccent.withOpacity(0.15)
                    : Colors.cyanAccent.withOpacity(0.12),
              ),
              child: Icon(
                icon,
                size: 28,
                color: isDue ? Colors.redAccent : Colors.cyanAccent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ChipV(label: typeLabel),
                      const SizedBox(width: 8),
                      ChipV(label: '${vehicle.currentMileage} km'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Last service: $lastServiceDate',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Next at: $nextServiceMileage',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: isDue
                        ? Colors.redAccent.withOpacity(0.18)
                        : Colors.greenAccent.withOpacity(0.16),
                  ),
                  child: Text(
                    isDue ? 'DUE' : 'OK',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDue ? Colors.redAccent : Colors.greenAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isDue ? 'Service now' : '$kmLeft km left',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ChipV extends StatelessWidget {
  final String label;

  const ChipV({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white10,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, color: Colors.white70),
      ),
    );
  }
}