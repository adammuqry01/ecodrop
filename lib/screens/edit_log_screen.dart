import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/app_models.dart';
import '../providers/app_provider.dart';

class EditLogScreen extends StatefulWidget {
  final RecyclingLog log;

  const EditLogScreen({super.key, required this.log});

  @override
  State<EditLogScreen> createState() => _EditLogScreenState();
}

class _EditLogScreenState extends State<EditLogScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _weightController;

  late String _selectedMaterial;
  late RecyclingCenter _selectedCenter;

  final List<String> _materials = ['Plastic', 'Paper', 'Metal', 'Glass', 'E-Waste'];

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(text: widget.log.weightKg.toString());
    _selectedMaterial = widget.log.materialType;

    final provider = Provider.of<AppProvider>(context, listen: false);
    _selectedCenter = provider.centers.firstWhere(
      (c) => c.centerId == widget.log.centerId,
      orElse: () => provider.centers.first,
    );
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

  void _submitEdit() {
    if (_formKey.currentState!.validate()) {
      final weight = double.parse(_weightController.text);
      final provider = Provider.of<AppProvider>(context, listen: false);

      provider.updateLog(
        logId: widget.log.logId,
        centerId: _selectedCenter.centerId,
        centerName: _selectedCenter.name,
        materialType: _selectedMaterial,
        weightKg: weight,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recycling log updated successfully!'),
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
        title: Text('Edit Recycling Log', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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
                    'Modify Entry',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1B5E20),
                    ),
                  ),
                  Text(
                    'Update details for your recycling drop-off',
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
                              'Updated CO₂ Saved:',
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
                      onPressed: _submitEdit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        'Save Changes',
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
