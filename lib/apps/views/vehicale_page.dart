
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vehicle_maintainace_tracker/apps/controller/vehicle_controller.dart';
import 'package:vehicle_maintainace_tracker/apps/models/vehicle_and_maintanance_model.dart';
import 'package:vehicle_maintainace_tracker/apps/widgets/vehicle.dart';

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
                FrostedCard(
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
                          TypeChip(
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
                          TypeChip(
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