import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import 'add_log_screen.dart';
import 'centers_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final user = provider.currentUser;
    final totalCo2 = provider.calculateTotalCo2();
    final treeEquivalent = (totalCo2 / 8.5).toStringAsFixed(1); // ~8.5kg CO2 absorbed per tree/year
    final monthlyTarget = 50.0; // 50kg CO2 target
    final progress = (totalCo2 / monthlyTarget).clamp(0.0, 1.0);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                    ),
                    Text(
                      user?.fullName.split(' ').first ?? 'Eco Warrior',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1B5E20),
                      ),
                    ),
                  ],
                ),
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFF2E7D32),
                  child: Text(
                    (user?.fullName.isNotEmpty == true) ? user!.fullName[0].toUpperCase() : 'E',
                    style: GoogleFonts.poppins(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Carbon Savings Hero Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF4CAF50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Carbon Offset (SDG 11)',
                        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                      ),
                      const Icon(Icons.co2, color: Colors.white70),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${totalCo2.toStringAsFixed(1)} kg CO₂e',
                    style: GoogleFonts.poppins(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.lightGreenAccent),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly Target: ${monthlyTarget.toStringAsFixed(0)} kg',
                        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '🌱 Equiv. to $treeEquivalent trees planted',
                        style: GoogleFonts.poppins(
                          color: Colors.lightGreenAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddLogScreen()),
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: Text('Log Recycling', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CentersListScreen()),
                      );
                    },
                    icon: const Icon(Icons.location_on_outlined, color: Color(0xFF2E7D32)),
                    label: Text('Find Centers', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF2E7D32))),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Community Impact Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.groups, size: 40, color: Color(0xFF2E7D32)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kuala Nerus & KT Community Impact',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF1B5E20)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Over 1,420 kg of waste recycled this month, saving 2,150 kg of CO₂ across 14 campus hubs!',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recent Logs Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activity',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20)),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text('View All', style: GoogleFonts.poppins(color: const Color(0xFF2E7D32))),
                ),
              ],
            ),
            const SizedBox(height: 8),
            provider.logs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text('No recycling logs yet. Start logging today!', style: GoogleFonts.poppins(color: Colors.grey)),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: provider.logs.length > 3 ? 3 : provider.logs.length,
                    itemBuilder: (context, index) {
                      final log = provider.logs[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 1,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.shade100,
                            child: Icon(
                              log.materialType == 'Plastic'
                                  ? Icons.local_drink
                                  : log.materialType == 'Metal'
                                      ? Icons.kitchen
                                      : log.materialType == 'Paper'
                                          ? Icons.newspaper
                                          : Icons.bolt,
                              color: const Color(0xFF2E7D32),
                            ),
                          ),
                          title: Text(log.materialType, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                          subtitle: Text('${log.centerName}\n${DateFormat('dd MMM yyyy').format(log.createdAt)}', style: GoogleFonts.poppins(fontSize: 12)),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${log.weightKg} kg', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text('+${log.co2SavedKg.toStringAsFixed(1)} kg CO₂', style: GoogleFonts.poppins(color: const Color(0xFF2E7D32), fontSize: 11, fontWeight: FontWeight.w600)),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
