import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ReminderService().init();
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Dhaka')); // change if needed// initialize local notifications
  runApp(const MyApp());
}

/// MAIN APP
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(VehicleController()); // register controller globally

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maintenance Tracker',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050816),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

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

  Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.currentMileage,
    required this.reminderInterval,
    required this.lastServiceMileage,
    this.lastServiceDate,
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

    // Optional: schedule a local reminder for the next service date (e.g. 3 months)
    ReminderService().scheduleSimpleReminder(
      id: vehicle.id,
      title: 'Maintenance reminder',
      body: 'Time to check ${vehicle.name} (${_typeLabel(vehicle.type)})',
      scheduledDate: DateTime.now().add(const Duration(days: 90)),
    );
  }

  void updateVehicleMileage(int vehicleId, int newMileage) {
    final index = vehicles.indexWhere((v) => v.id == vehicleId);
    if (index != -1) {
      vehicles[index].currentMileage = newMileage;
      vehicles.refresh();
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
      vehicles[vIndex] = vehicle;
      vehicles.refresh();
    }
  }

  List<MaintenanceLog> logsForVehicle(int vehicleId) {
    return logs
        .where((log) => log.vehicleId == vehicleId)
        .toList()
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

  String _typeLabel(VehicleType type) {
    switch (type) {
      case VehicleType.car:
        return 'Car';
      case VehicleType.bike:
        return 'Bike';
    }
  }
}

/// REMINDER SERVICE (local notifications)
class ReminderService {
  static final ReminderService _instance = ReminderService._internal();
  factory ReminderService() => _instance;
  ReminderService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSInit = DarwinInitializationSettings();
    const settings =
    InitializationSettings(android: androidInit, iOS: iOSInit);

    await _plugin.initialize(settings);
  }

  Future<void> scheduleSimpleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final tz.TZDateTime tzTime = tz.TZDateTime.from(scheduledDate, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'maintenance_channel_id',
      'Maintenance Reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,                         // <-- FIXED (uses TZDateTime)
      details,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }
}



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
              child: _SummaryHeader(),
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
                        Get.to(
                              () => VehicleDetailPage(vehicle: vehicle),
                          transition: Transition.rightToLeftWithFade,
                          duration: const Duration(milliseconds: 250),
                        );
                      },
                      child: _VehicleCard(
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

/// SUMMARY HEADER
class _SummaryHeader extends StatelessWidget {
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

/// VEHICLE CARD
class _VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final bool isDue;
  final int kmLeft;
  final String lastServiceDate;
  final String nextServiceMileage;

  const _VehicleCard({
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
                      _Chip(label: typeLabel),
                      const SizedBox(width: 8),
                      _Chip(label: '${vehicle.currentMileage} km'),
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

class _Chip extends StatelessWidget {
  final String label;

  const _Chip({required this.label});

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

/// ADD VEHICLE PAGE
class AddVehiclePage extends StatefulWidget {
  const AddVehiclePage({super.key});

  @override
  State<AddVehiclePage> createState() => _AddVehiclePageState();
}

class _AddVehiclePageState extends State<AddVehiclePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mileageCtrl = TextEditingController();
  final _intervalCtrl = TextEditingController(text: '900');

  VehicleType _selectedType = VehicleType.car;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mileageCtrl.dispose();
    _intervalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VehicleController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Vehicle'),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _FrostedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Vehicle Info',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: _inputDecoration('Vehicle name'),
                        validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _mileageCtrl,
                              keyboardType: TextInputType.number,
                              decoration: _inputDecoration('Current mileage'),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Required';
                                }
                                if (int.tryParse(v) == null) {
                                  return 'Enter a number';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _intervalCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                              _inputDecoration('Reminder every (km)'),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Required';
                                }
                                if (int.tryParse(v) == null) {
                                  return 'Enter a number';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _TypeChip(
                            label: 'Car',
                            isSelected: _selectedType == VehicleType.car,
                            icon: Icons.directions_car_rounded,
                            onTap: () {
                              setState(() {
                                _selectedType = VehicleType.car;
                              });
                            },
                          ),
                          const SizedBox(width: 10),
                          _TypeChip(
                            label: 'Bike',
                            isSelected: _selectedType == VehicleType.bike,
                            icon: Icons.two_wheeler_rounded,
                            onTap: () {
                              setState(() {
                                _selectedType = VehicleType.bike;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      backgroundColor: const Color(0xFF22D3EE),
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        controller.addVehicle(
                          name: _nameCtrl.text.trim(),
                          type: _selectedType,
                          currentMileage: int.parse(_mileageCtrl.text),
                          reminderInterval:
                          int.parse(_intervalCtrl.text),
                        );
                        Get.back();
                        Get.snackbar(
                          'Vehicle added',
                          'Mileage-based reminder has been set.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                    },
                    child: const Text(
                      'Save Vehicle',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white10,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final IconData icon;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.isSelected,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: isSelected ? Colors.cyanAccent.withOpacity(0.2) : Colors.white10,
          border: Border.all(
            color: isSelected ? Colors.cyanAccent : Colors.white24,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrostedCard extends StatelessWidget {
  final Widget child;

  const _FrostedCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.65),
            blurRadius: 20,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: child,
    );
  }
}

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
              _FrostedCard(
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
                        _Chip(
                          label: widget.vehicle.type == VehicleType.car
                              ? 'Car'
                              : 'Bike',
                        ),
                        const SizedBox(width: 8),
                        _Chip(label: '${widget.vehicle.currentMileage} km'),
                        const SizedBox(width: 8),
                        _Chip(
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
                      return _FrostedCard(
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
      _BottomSheetBase(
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
      _BottomSheetBase(
        title: 'Add Maintenance Log',
        child: Column(
          children: [
            Row(
              children: [
                _LogTypeChip(
                  label: 'Oil change',
                  isSelected: _selectedType == MaintenanceType.oilChange,
                  onTap: () {
                    setState(() {
                      _selectedType = MaintenanceType.oilChange;
                    });
                  },
                ),
                const SizedBox(width: 8),
                _LogTypeChip(
                  label: 'Tire change',
                  isSelected: _selectedType == MaintenanceType.tireChange,
                  onTap: () {
                    setState(() {
                      _selectedType = MaintenanceType.tireChange;
                    });
                  },
                ),
                const SizedBox(width: 8),
                _LogTypeChip(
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

class _BottomSheetBase extends StatelessWidget {
  final String title;
  final Widget child;

  const _BottomSheetBase({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 16,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF020617),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: Colors.white24,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _LogTypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LogTypeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: isSelected ? Colors.cyanAccent.withOpacity(0.2) : Colors.white10,
          border: Border.all(
            color: isSelected ? Colors.cyanAccent : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white),
        ),
      ),
    );
  }
}
