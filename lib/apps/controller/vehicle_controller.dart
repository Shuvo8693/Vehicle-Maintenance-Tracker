

import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_maintainace_tracker/apps/models/vehicle_and_maintanance_model.dart';
import 'package:vehicle_maintainace_tracker/apps/service/reminder_service.dart';

/// CONTROLLER (GetX)
class VehicleController extends GetxController {
  final vehicles = <Vehicle>[].obs;
  final logs = <MaintenanceLog>[].obs;

  int _vehicleIdCounter = 0;
  int _logIdCounter = 0;

  void addVehicle({
    required String name,
    required VehicleType type,
    required int currentMileage,
    required int reminderInterval,
  }) {
    final vehicle = Vehicle(
      id: _vehicleIdCounter++,
      name: name,
      type: type,
      currentMileage: currentMileage,
      reminderInterval: reminderInterval,
      lastServiceMileage: currentMileage,
      lastServiceDate: DateTime.now(),
    );
    vehicles.add(vehicle);
  }

  void updateVehicleMileage(int vehicleId, int newMileage) {
    final index = vehicles.indexWhere((v) => v.id == vehicleId);

    if (index != -1) {
      final vehicle = vehicles[index];

      vehicle.currentMileage = newMileage;

      vehicles[index] = vehicle;
      vehicles.refresh();

      // 🔥 CHECK SERVICE DUE
      if (isMaintenanceDue(vehicle) && !vehicle.notified) {
        vehicle.notified = true;

        ReminderService().showInstantReminder(
          id: vehicle.id + 1000,
          title: 'Maintenance Due 🚗',
          body:
          '${vehicle.name} reached service mileage (${nextServiceMileageText(vehicle)})',
        );
      }
    }
  }

  void addLog({
    required int vehicleId,
    required MaintenanceType type,
    required int mileage,
    String? notes,
  }) {
    final log = MaintenanceLog(
      id: _logIdCounter++,
      vehicleId: vehicleId,
      type: type,
      mileage: mileage,
      date: DateTime.now(),
      notes: notes,
    );
    logs.add(log);

    final vIndex = vehicles.indexWhere((v) => v.id == vehicleId);
    if (vIndex != -1) {
      final vehicle = vehicles[vIndex];
      vehicle.lastServiceMileage = mileage;
      vehicle.lastServiceDate = log.date;
      vehicle.notified = false;
      vehicles[vIndex] = vehicle;
      vehicles.refresh();
    }
  }

  List<MaintenanceLog> logsForVehicle(int vehicleId) {
    return logs.where((log) => log.vehicleId == vehicleId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  bool isMaintenanceDue(Vehicle v) {
    final diff = v.currentMileage - v.lastServiceMileage;
    return diff >= v.reminderInterval;
  }

  int kilometersUntilDue(Vehicle v) {
    final diff = v.currentMileage - v.lastServiceMileage;
    final remaining = v.reminderInterval - diff;
    return remaining < 0 ? 0 : remaining;
  }

  String lastServiceDateText(Vehicle v) {
    if (v.lastServiceDate == null) return 'No data';
    return DateFormat('dd MMM, yyyy').format(v.lastServiceDate!);
  }

  String nextServiceMileageText(Vehicle v) {
    final nextAt = v.lastServiceMileage + v.reminderInterval;
    return '$nextAt km';
  }

  String typeLabel(VehicleType type) {
    switch (type) {
      case VehicleType.car:
        return 'Car';
      case VehicleType.bike:
        return 'Bike';
    }
  }
}