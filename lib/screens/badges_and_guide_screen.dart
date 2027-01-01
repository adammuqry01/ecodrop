import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_provider.dart';

class BadgesAndGuideScreen extends StatelessWidget {
  const BadgesAndGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final badges = provider.badges;

    return Scaffold(
      appBar: AppBar(
        title: Text('Eco-Badges & Sorting Guide', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Sustainability Badges',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: badges.length,
              itemBuilder: (context, index) {
                final badge = badges[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: badge.unlocked ? Colors.green.shade100 : Colors.grey.shade300,
                          child: Icon(
                            badge.iconName == 'eco'
                                ? Icons.eco
                                : badge.iconName == 'bolt'
                                    ? Icons.bolt
                                    : badge.iconName == 'recycling'
                                        ? Icons.recycling
                                        : Icons.military_tech,
                            color: badge.unlocked ? const Color(0xFF2E7D32) : Colors.grey,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          badge.title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          badge.description,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 9, color: Colors.grey[600]),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: badge.unlocked ? Colors.green.shade50 : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge.unlocked ? 'UNLOCKED' : badge.requirementText,
                            style: GoogleFonts.poppins(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: badge.unlocked ? const Color(0xFF2E7D32) : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Recyclable Sorting Reference Guide',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 12),
            _buildGuideCard(
              'Plastic (PET / HDPE)',
              'Bottles, containers, jugs. Rinse thoroughly and remove caps before drop-off.',
              Icons.local_drink,
              '~1.5 kg CO₂e saved per kg',
            ),
            _buildGuideCard(
              'Paper & Cardboard',
              'Newspapers, cardboard boxes, magazines. Keep dry and flatten boxes.',
              Icons.newspaper,
              '~1.3 kg CO₂e saved per kg',
            ),
            _buildGuideCard(
              'Metal & Aluminum',
              'Beverage cans, tin cans, foil. Clean residue and crush to save space.',
              Icons.kitchen,
              '~9.0 kg CO₂e saved per kg',
            ),
            _buildGuideCard(
              'Glass',
              'Bottles and jars (clear and colored). Remove corks/caps and rinse.',
              Icons.wine_bar,
              '~0.5 kg CO₂e saved per kg',
            ),
            _buildGuideCard(
              'E-Waste',
              'Old phones, chargers, batteries, small electronics. Do not dispose in general trash.',
              Icons.bolt,
              '~4.2 kg CO₂e saved per kg',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideCard(String title, String desc, IconData icon, String co2Info) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.green.shade50,
              child: Icon(icon, color: const Color(0xFF2E7D32)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF1B5E20))),
                  const SizedBox(height: 2),
                  Text(desc, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700])),
                  const SizedBox(height: 6),
                  Text(co2Info, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF2E7D32))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
