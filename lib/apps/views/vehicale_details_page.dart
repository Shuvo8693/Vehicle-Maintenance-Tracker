import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_maintainace_tracker/apps/widgets/vehicle.dart';
import 'package:vehicle_maintainace_tracker/apps/widgets/vehicle_card.dart';
import 'package:vehicle_maintainace_tracker/apps/widgets/vehicle_details.dart';

import '../controller/vehicle_controller.dart';
import '../models/vehicle_and_maintanance_model.dart';

/// VEHICLE DETAIL PAGE
class VehicleDetailPage extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleDetailPage({super.key, required this.vehicle});

  @override
  State<VehicleDetailPage> createState() => _VehicleDetailPageState();
}

class _VehicleDetailPageState extends State<VehicleDetailPage> {
  final _mileageCtrl = TextEditingController();
  final _logMileageCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  MaintenanceType _selectedType = MaintenanceType.oilChange;

  @override
  void dispose() {
    _mileageCtrl.dispose();
    _logMileageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VehicleController>();
    final isDue = controller.isMaintenanceDue(widget.vehicle);
    final kmLeft = controller.kilometersUntilDue(widget.vehicle);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vehicle.name),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF020617), Color(0xFF0B1120)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              FrostedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.vehicle.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ChipV(
                          label: widget.vehicle.type == VehicleType.car
                              ? 'Car'
                              : 'Bike',
                        ),
                        const SizedBox(width: 8),
                        ChipV(label: '${widget.vehicle.currentMileage} km'),
                        const SizedBox(width: 8),
                        ChipV(
                          label:
                          'Every ${widget.vehicle.reminderInterval} km',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          isDue
                              ? Icons.warning_rounded
                              : Icons.check_circle_rounded,
                          color: isDue ? Colors.redAccent : Colors.greenAccent,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isDue
                              ? 'Maintenance due. Service asap.'
                              : '$kmLeft km remaining until next service.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Last service: ${controller.lastServiceDateText(widget.vehicle)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Next service at: ${controller.nextServiceMileageText(widget.vehicle)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _showUpdateMileageSheet(controller);
                      },
                      icon: const Icon(Icons.speed_rounded, size: 18),
                      label: const Text('Update Mileage'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _showAddLogSheet(controller);
                      },
                      icon: const Icon(Icons.add_task_rounded, size: 18),
                      label: const Text('Add Log'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Maintenance Logs',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[300],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Obx(() {
                  final list =
                  controller.logsForVehicle(widget.vehicle.id);
                  if (list.isEmpty) {
                    return const Center(
                      child: Text(
                        'No maintenance logs yet.\nAdd your first log.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final log = list[index];
                      return FrostedCard(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.cyanAccent.withOpacity(0.15),
                              ),
                              child: Icon(
                                _logIcon(log.type),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _logTitle(log.type),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat('dd MMM, yyyy')
                                        .format(log.date),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${log.mileage} km',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  if (log.notes?.isNotEmpty ?? false)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 4.0),
                                      child: Text(
                                        log.notes!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUpdateMileageSheet(VehicleController controller) {
    _mileageCtrl.text = widget.vehicle.currentMileage.toString();

    Get.bottomSheet(
      BottomSheetBase(
        title: 'Update Mileage',
        child: Column(
          children: [
            TextField(
              controller: _mileageCtrl,
              keyboardType: TextInputType.number,
              decoration:
              const InputDecoration(labelText: 'Current mileage'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final val = int.tryParse(_mileageCtrl.text);
                  if (val == null) {
                    Get.snackbar('Invalid', 'Please enter a number');
                    return;
                  }
                  controller.updateVehicleMileage(widget.vehicle.id, val);
                  Get.back();
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showAddLogSheet(VehicleController controller) {
    _logMileageCtrl.text =
        widget.vehicle.currentMileage.toString();
    _notesCtrl.clear();
    _selectedType = MaintenanceType.oilChange;

    Get.bottomSheet(
      BottomSheetBase(
        title: 'Add Maintenance Log',
        child: Column(
          children: [
            Row(
              children: [
                LogTypeChip(
                  label: 'Oil change',
                  isSelected: _selectedType == MaintenanceType.oilChange,
                  onTap: () {
                    setState(() {
                      _selectedType = MaintenanceType.oilChange;
                    });
                  },
                ),
                const SizedBox(width: 8),
                LogTypeChip(
                  label: 'Tire change',
                  isSelected: _selectedType == MaintenanceType.tireChange,
                  onTap: () {
                    setState(() {
                      _selectedType = MaintenanceType.tireChange;
                    });
                  },
                ),
                const SizedBox(width: 8),
                LogTypeChip(
                  label: 'Other',
                  isSelected: _selectedType == MaintenanceType.other,
                  onTap: () {
                    setState(() {
                      _selectedType = MaintenanceType.other;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _logMileageCtrl,
              keyboardType: TextInputType.number,
              decoration:
              const InputDecoration(labelText: 'Mileage at service'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final val = int.tryParse(_logMileageCtrl.text);
                  if (val == null) {
                    Get.snackbar('Invalid', 'Please enter a number');
                    return;
                  }
                  controller.addLog(
                    vehicleId: widget.vehicle.id,
                    type: _selectedType,
                    mileage: val,
                    notes: _notesCtrl.text.trim().isEmpty
                        ? null
                        : _notesCtrl.text.trim(),
                  );
                  Get.back();
                },
                child: const Text('Save Log'),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  IconData _logIcon(MaintenanceType type) {
    switch (type) {
      case MaintenanceType.oilChange:
        return Icons.oil_barrel_outlined;
      case MaintenanceType.tireChange:
        return Icons.tire_repair_rounded;
      case MaintenanceType.other:
        return Icons.build_rounded;
    }
  }

  String _logTitle(MaintenanceType type) {
    switch (type) {
      case MaintenanceType.oilChange:
        return 'Oil Change';
      case MaintenanceType.tireChange:
        return 'Tire Change';
      case MaintenanceType.other:
        return 'Other Service';
    }
  }
}