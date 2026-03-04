/// MODELS
enum VehicleType { car, bike }

class Vehicle {
  final int id;
  String name;
  VehicleType type;
  int currentMileage;
  int reminderInterval; // e.g. every 5000 km
  int lastServiceMileage;
  DateTime? lastServiceDate;
  bool notified;

  Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.currentMileage,
    required this.reminderInterval,
    required this.lastServiceMileage,
    this.lastServiceDate,
    this.notified = false,
  });
}

enum MaintenanceType { oilChange, tireChange, other }

class MaintenanceLog {
  final int id;
  final int vehicleId;
  final MaintenanceType type;
  final int mileage;
  final DateTime date;
  final String? notes;

  MaintenanceLog({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.mileage,
    required this.date,
    this.notes,
  });
}