import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../profile_dashboard/user_profile_home_page.dart';

class AurumHomeContent extends StatelessWidget {
  const AurumHomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final aurumAppData = context.watch<AurumAppData>();

    return Stack(
      children: [
        // radial gold glow
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.8),
                radius: 1.2,
                colors: [const Color(0xFFD4AF37).withOpacity(0.05), Colors.transparent],
              ),
            ),
          ),
        ),

        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                aurumAppData.welcomeMessage,
                textAlign: TextAlign.center,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 56,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                aurumAppData.welcomeSubtitle,
                style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey[600]
                        : Colors.grey[400]),
              ),

              const SizedBox(height: 40),

              // Cards Grid
              AurumCardGrid(
                cards: aurumAppData.cardData,
              ),
            ],
          ),
        ),
      ],
    );
  }
}