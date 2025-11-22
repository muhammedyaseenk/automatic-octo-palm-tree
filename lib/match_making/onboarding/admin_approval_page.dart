import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../shared/aurum_theme.dart';

class AdminApprovalPage extends StatelessWidget {
  const AdminApprovalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: gold600.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.hourglass_empty, size: 64, color: gold600),
                ),
                const SizedBox(height: 32),
                Text(
                  'Profile Submitted!',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: gold900,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Thank you for creating your profile. Our team will review your information and verify your account within 24-48 hours.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'You will receive an email notification once your profile is approved.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => _simulateApproval(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold600,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                  child: Text(
                    'Simulate Approval (Demo)',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/'),
                  child: Text(
                    'Return to Home',
                    style: GoogleFonts.plusJakartaSans(
                      color: gold600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _simulateApproval(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Profile Approved!',
          style: GoogleFonts.cormorantGaramond(
            fontWeight: FontWeight.w600,
            color: gold900,
          ),
        ),
        content: Text(
          'Congratulations! Your profile has been verified. You can now access the platform.',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/dashboard');
            },
            style: ElevatedButton.styleFrom(backgroundColor: gold600),
            child: Text(
              'Enter Aurum',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}