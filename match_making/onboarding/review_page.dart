import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../shared/aurum_theme.dart';
import 'models/profile_data.dart';
import 'controllers/profile_controller.dart';
import 'services/validation_service.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  bool _agreedToTerms = false;
  bool _agreedToRespectfulUse = false;
  bool _understoodMembership = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileController(),
      child: Consumer<ProfileController>(
        builder: (context, controller, child) {
          final profile = controller.profileData;
          
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: gold900),
                onPressed: () => Navigator.pushReplacementNamed(context, '/profile-creation'),
              ),
              title: Text(
                'Review Profile',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: gold900,
                ),
              ),
              centerTitle: true,
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Review & Submit',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: gold900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please review all your information before submitting for approval',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 32),

                      _buildEditableSection('Basic Information', [
                        _buildDetailRow('Full Name', profile.fullName),
                        _buildDetailRow('Age', profile.age?.toString() ?? ''),
                        _buildDetailRow('Gender', profile.gender ?? ''),
                        _buildDetailRow('Location', profile.location),
                        if (profile.email?.isNotEmpty == true)
                          _buildDetailRow('Email', profile.email!),
                        if (profile.phoneNumber?.isNotEmpty == true)
                          _buildDetailRow('Phone', '${profile.phoneCountryCode} ${profile.phoneNumber}'),
                      ]),

                      _buildEditableSection('Personal Details', [
                        if (profile.height?.isNotEmpty == true)
                          _buildDetailRow('Height', profile.height!),
                        if (profile.education?.isNotEmpty == true)
                          _buildDetailRow('Education', profile.education!),
                        if (profile.occupation?.isNotEmpty == true)
                          _buildDetailRow('Occupation', profile.occupation!),
                        if (profile.religion?.isNotEmpty == true)
                          _buildDetailRow('Religion', profile.religion!),
                        if (profile.maritalStatus?.isNotEmpty == true)
                          _buildDetailRow('Marital Status', profile.maritalStatus!),
                      ]),

                      if (profile.biography?.isNotEmpty == true)
                        _buildEditableSection('Biography', [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Text(
                              profile.biography!,
                              style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            ),
                          ),
                        ]),

                      _buildEditableSection('Preferences', [
                        if (profile.preferredAgeRange?.isNotEmpty == true)
                          _buildDetailRow('Age Range', profile.preferredAgeRange!),
                        if (profile.preferredLocation?.isNotEmpty == true)
                          _buildDetailRow('Location', profile.preferredLocation!),
                        if (profile.preferredEducation?.isNotEmpty == true)
                          _buildDetailRow('Education', profile.preferredEducation!),
                        if (profile.preferredReligion?.isNotEmpty == true)
                          _buildDetailRow('Religion', profile.preferredReligion!),
                      ]),

                      const SizedBox(height: 32),

                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: gold600.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: gold600.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Terms & Agreements',
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: gold900,
                              ),
                            ),
                            const SizedBox(height: 16),

                            _buildCheckbox(
                              value: _agreedToTerms,
                              onChanged: (value) => setState(() => _agreedToTerms = value ?? false),
                              text: 'I agree to the Terms and Conditions of Aurum matrimony platform',
                            ),

                            _buildCheckbox(
                              value: _agreedToRespectfulUse,
                              onChanged: (value) => setState(() => _agreedToRespectfulUse = value ?? false),
                              text: 'I commit to respectful interactions and will not humiliate any member. My purpose is meaningful matrimonial connections.',
                            ),

                            _buildCheckbox(
                              value: _understoodMembership,
                              onChanged: (value) => setState(() => _understoodMembership = value ?? false),
                              text: 'I understand this is a one-year membership platform. Profile sharing requires mutual consent. No hidden charges beyond membership fee.',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pushReplacementNamed(context, '/profile-creation'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: gold600),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: Text(
                                'Back to Edit',
                                style: GoogleFonts.plusJakartaSans(
                                  color: gold700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _canSubmit() ? () => _handleSubmit(controller) : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _canSubmit() ? gold600 : Colors.grey[400],
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: Text(
                                'Submit for Approval',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  bool _canSubmit() {
    return _agreedToTerms && _agreedToRespectfulUse && _understoodMembership;
  }

  void _handleSubmit(ProfileController controller) async {
    // Rate limiting check
    if (!ValidationService.checkRateLimit('submit_profile')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait before submitting again'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    try {
      await controller.submitProfile();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/admin-approval');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildEditableSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.pushReplacementNamed(context, '/profile-creation'),
              icon: Icon(Icons.edit, size: 16, color: gold600),
              label: Text(
                'Edit',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: gold600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: children.isEmpty 
            ? Text(
                'No information added yet',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckbox({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: gold600,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(!value),
              child: Text(
                text,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: Colors.grey[800],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}