import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/app_models.dart';
import '../providers/app_provider.dart';

class AddLogScreen extends StatefulWidget {
  final RecyclingCenter? preselectedCenter;

  const AddLogScreen({super.key, this.preselectedCenter});

  @override
  State<AddLogScreen> createState() => _AddLogScreenState();
}

class _AddLogScreenState extends State<AddLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();

  String _selectedMaterial = 'Plastic';
  late RecyclingCenter _selectedCenter;

  final List<String> _materials = ['Plastic', 'Paper', 'Metal', 'Glass', 'E-Waste'];

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _selectedCenter = widget.preselectedCenter ?? provider.centers.first;
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  double get _estimatedCo2 {
    final weight = double.tryParse(_weightController.text) ?? 0.0;
    final provider = Provider.of<AppProvider>(context, listen: false);
    return weight * provider.getEmissionFactor(_selectedMaterial);
  }

  void _submitLog() {
    if (_formKey.currentState!.validate()) {
      final weight = double.parse(_weightController.text);
      final provider = Provider.of<AppProvider>(context, listen: false);

      provider.addLog(
        centerId: _selectedCenter.centerId,
        centerName: _selectedCenter.name,
        materialType: _selectedMaterial,
        weightKg: weight,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recycling logged successfully! CO₂ saved updated.'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Log Recycling Activity', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Record Drop-off',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1B5E20),
                    ),
                  ),
                  Text(
                    'Contribute to your personal and community carbon offset',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),

                  // Center Dropdown
                  Text('Recycling Center', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<RecyclingCenter>(
                    value: _selectedCenter,
                    isExpanded: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.location_on, color: Color(0xFF2E7D32)),
                    ),
                    items: provider.centers.map((center) {
                      return DropdownMenuItem(
                        value: center,
                        child: Text(center.name, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCenter = val);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Material Type Dropdown
                  Text('Material Category', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedMaterial,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.category, color: Color(0xFF2E7D32)),
                    ),
                    items: _materials.map((mat) {
                      return DropdownMenuItem(value: mat, child: Text(mat));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedMaterial = val);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Weight Input
                  Text('Weight (kg)', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: 'e.g. 3.5',
                      suffixText: 'kg',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.scale, color: Color(0xFF2E7D32)),
                    ),
                    onChanged: (val) => setState(() {}),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the weight';
                      }
                      final weight = double.tryParse(value);
                      if (weight == null || weight <= 0) {
                        return 'Please enter a valid weight greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Live CO2 Preview Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estimated CO₂ Saved:',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF1B5E20)),
                            ),
                            Text(
                              'Factor: ${provider.getEmissionFactor(_selectedMaterial)} kg CO₂e / kg',
                              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[700]),
                            ),
                          ],
                        ),
                        Text(
                          '${_estimatedCo2.toStringAsFixed(1)} kg',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitLog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        'Submit Recycling Log',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
