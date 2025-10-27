import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Weight controllers and unit
  final TextEditingController _weightController = TextEditingController();
  bool _weightUnitIsKg = true; // true for kg, false for lb

  // Height controllers and unit
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _heightFeetController = TextEditingController();
  final TextEditingController _heightInchController = TextEditingController();
  int _heightUnit = 0; // 0: cm, 1: m, 2: ft+in

  double? _bmi;
  String? _bmiCategory;

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _heightFeetController.dispose();
    _heightInchController.dispose();
    super.dispose();
  }

  void _convertInches() {
    if (_heightUnit == 2 && _heightInchController.text.isNotEmpty) {
      int inches = int.tryParse(_heightInchController.text) ?? 0;
      if (inches >= 12) {
        int feetToAdd = inches ~/ 12;
        int remainingInches = inches % 12;
        int currentFeet = int.tryParse(_heightFeetController.text) ?? 0;
        _heightFeetController.text = (currentFeet + feetToAdd).toString();
        _heightInchController.text = remainingInches.toString();
      }
    }
  }

  void _calculateBMI() {
    // Validate weight input
    String weightText = _weightController.text.trim();
    if (weightText.isEmpty) {
      _showErrorSnackBar('Please enter your weight');
      return;
    }

    double? weight = double.tryParse(weightText);
    if (weight == null || weight <= 0) {
      _showErrorSnackBar('Please enter a valid weight');
      return;
    }

    // Convert weight to kg if in lb
    if (!_weightUnitIsKg) {
      weight = weight * 0.453592; // Convert lb to kg
    }

    // Validate and get height
    double heightInMeters;

    if (_heightUnit == 0) {
      // cm
      String heightText = _heightController.text.trim();
      if (heightText.isEmpty) {
        _showErrorSnackBar('Please enter your height in cm');
        return;
      }
      double? heightCm = double.tryParse(heightText);
      if (heightCm == null || heightCm <= 0) {
        _showErrorSnackBar('Please enter a valid height in cm');
        return;
      }
      heightInMeters = heightCm / 100;
    } else if (_heightUnit == 1) {
      // m
      String heightText = _heightController.text.trim();
      if (heightText.isEmpty) {
        _showErrorSnackBar('Please enter your height in m');
        return;
      }
      double? heightM = double.tryParse(heightText);
      if (heightM == null || heightM <= 0) {
        _showErrorSnackBar('Please enter a valid height in m');
        return;
      }
      heightInMeters = heightM;
    } else {
      // ft + in
      String feetText = _heightFeetController.text.trim();
      String inchText = _heightInchController.text.trim();

      if (feetText.isEmpty && inchText.isEmpty) {
        _showErrorSnackBar('Please enter your height in ft and in');
        return;
      }

      int feet = int.tryParse(feetText) ?? 0;
      int inches = int.tryParse(inchText) ?? 0;

      if (feet == 0 && inches == 0) {
        _showErrorSnackBar('Please enter a valid height in ft and in');
        return;
      }

      if (feet < 0 || inches < 0) {
        _showErrorSnackBar('Height cannot be negative');
        return;
      }

      // Convert ft+in to meters
      double totalInches = (feet * 12.0) + inches;
      heightInMeters = totalInches * 0.0254;
    }

    // Calculate BMI
    double bmi = weight / (heightInMeters * heightInMeters);
    String category = _getBMICategory(bmi);

    setState(() {
      _bmi = bmi;
      _bmiCategory = category;
    });
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) {
      return 'Underweight';
    } else if (bmi < 25) {
      return 'Normal';
    } else if (bmi < 30) {
      return 'Overweight';
    } else {
      return 'Obese';
    }
  }

  Color _getBMIColor() {
    if (_bmi == null) return Colors.grey;
    if (_bmi! < 18.5) return Colors.blue;
    if (_bmi! < 25) return Colors.green;
    if (_bmi! < 30) return Colors.orange;
    return Colors.red;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _resetBMI() {
    setState(() {
      _bmi = null;
      _bmiCategory = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'BMI Calculator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Weight Section
            _buildSectionCard(
              title: 'Weight',
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'lb',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 15),
                      Switch(
                        value: _weightUnitIsKg,
                        onChanged: (value) {
                          setState(() {
                            _weightUnitIsKg = value;
                            _resetBMI();
                          });
                        },
                        activeColor: Colors.blue,
                      ),
                      const SizedBox(width: 15),
                      const Text(
                        'kg',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter weight in ${_weightUnitIsKg ? 'kg' : 'lb'}',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.fitness_center),
                      suffixText: _weightUnitIsKg ? 'kg' : 'lb',
                    ),
                    onChanged: (_) => _resetBMI(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Height Section
            _buildSectionCard(
              title: 'Height',
              child: Column(
                children: [
                  // Unit selector
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('cm')),
                      ButtonSegment(value: 1, label: Text('m')),
                      ButtonSegment(value: 2, label: Text('ft+in')),
                    ],
                    selected: {_heightUnit},
                    onSelectionChanged: (Set<int> newSelection) {
                      setState(() {
                        _heightUnit = newSelection.first;
                        _heightController.clear();
                        _heightFeetController.clear();
                        _heightInchController.clear();
                        _resetBMI();
                      });
                    },
                  ),
                  const SizedBox(height: 15),
                  // Height input based on unit
                  if (_heightUnit == 0 || _heightUnit == 1)
                    TextField(
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Enter height in ${_heightUnit == 0 ? 'cm' : 'm'}',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.height),
                        suffixText: _heightUnit == 0 ? 'cm' : 'm',
                      ),
                      onChanged: (_) => _resetBMI(),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _heightFeetController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Feet',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              suffixText: 'ft',
                            ),
                            onChanged: (_) => _resetBMI(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _heightInchController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Inches',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              suffixText: 'in',
                            ),
                            onChanged: (_) {
                              _resetBMI();
                              _convertInches();
                            },
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Calculate Button
            ElevatedButton(
              onPressed: _calculateBMI,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: const Text(
                'Calculate BMI',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 30),

            // BMI Result
            if (_bmi != null)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: _getBMIColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getBMIColor(), width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      'Your BMI',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 15),
                    Chip(
                      label: Text(
                        _bmi!.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: _getBMIColor(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _bmiCategory!,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _getBMIColor(),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }
}
