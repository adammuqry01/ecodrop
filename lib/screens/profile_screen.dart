import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final user = provider.currentUser;
    final totalCo2 = provider.calculateTotalCo2();
    final totalLogs = provider.logs.length;
    final totalWeight = provider.logs.fold(0.0, (sum, l) => sum + l.weightKg);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User Header Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Text(
                      user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'A',
                      style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFF2E7D32)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.fullName ?? 'Adam Muqri bin Hasni Kusaidi',
                    style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'adam.muqri@student.umt.edu.my',
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text('District: ${user?.district ?? 'Kuala Nerus'}', style: const TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.white,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Statistics Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('Total CO₂ Saved', '${totalCo2.toStringAsFixed(1)} kg', Icons.co2, Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard('Recycled Weight', '${totalWeight.toStringAsFixed(1)} kg', Icons.scale, Colors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard('Total Drop-offs', '$totalLogs', Icons.history, Colors.orange),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Account & App Settings Section
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person, color: Color(0xFF2E7D32)),
                    title: Text('Matric Number', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    trailing: Text('S76957', style: GoogleFonts.poppins(color: Colors.grey[700], fontWeight: FontWeight.bold)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.school, color: Color(0xFF2E7D32)),
                    title: Text('Institution / Course', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    subtitle: Text('UMT - CSM3114 Framework Based Mobile App', style: GoogleFonts.poppins(fontSize: 11)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.eco, color: Color(0xFF2E7D32)),
                    title: Text('SDG Alignment', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    subtitle: Text('Goal 11: Sustainable Cities & Communities', style: GoogleFonts.poppins(fontSize: 11)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_active, color: Color(0xFF2E7D32)),
                    title: Text('Eco-Reminders', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    trailing: Switch(
                      value: provider.ecoRemindersEnabled,
                      onChanged: (val) {
                        provider.toggleEcoReminders(val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(val ? 'Eco-Reminders enabled' : 'Eco-Reminders disabled'),
                            backgroundColor: const Color(0xFF2E7D32),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      activeColor: const Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  provider.logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text('Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
            const SizedBox(height: 4),
            Text(title, textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
