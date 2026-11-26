import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class ParameterInspectionScreen extends StatefulWidget {
  const ParameterInspectionScreen({super.key});

  @override
  State<ParameterInspectionScreen> createState() => _ParameterInspectionScreenState();
}

class _ParameterInspectionScreenState extends State<ParameterInspectionScreen> {
  final _pressureController = TextEditingController(text: '9.8');
  final _temperatureController = TextEditingController(text: '78.5');
  final _voltageController = TextEditingController(text: '412');
  final _currentController = TextEditingController(text: '168');
  final _vibrationController = TextEditingController(text: '2.4');

  @override
  void dispose() {
    _pressureController.dispose();
    _temperatureController.dispose();
    _voltageController.dispose();
    _currentController.dispose();
    _vibrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Parameter Readings', subtitle: 'Quantitative Data Readings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            CustomTextField(
              label: 'Discharge Pressure (Bar)',
              controller: _pressureController,
              keyboardType: TextInputType.number,
              helperText: 'Standard range: 9.0 - 10.5 Bar',
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Operating Temperature (°C)',
              controller: _temperatureController,
              keyboardType: TextInputType.number,
              helperText: 'Max limit: 95.0 °C',
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Line Voltage (V)',
              controller: _voltageController,
              keyboardType: TextInputType.number,
              helperText: 'Rated: 415 V ± 5%',
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Motor Current (Amperes)',
              controller: _currentController,
              keyboardType: TextInputType.number,
              helperText: 'Rated full load: 180 A',
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Vibration Amplitude (mm/s RMS)',
              controller: _vibrationController,
              keyboardType: TextInputType.number,
              helperText: 'ISO 10816 Limit: < 4.5 mm/s',
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Next: Overall Equipment Condition',
              icon: Icons.arrow_forward,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.officerOverallCondition),
            ),
          ],
        ),
      ),
    );
  }
}
