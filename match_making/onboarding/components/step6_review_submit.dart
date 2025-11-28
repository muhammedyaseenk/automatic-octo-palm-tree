import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/profile_controller.dart';
import '../../shared/aurum_theme.dart';

class Step6ReviewSubmit extends StatefulWidget {
  final ProfileController controller;
  final VoidCallback? onSubmit;
  final VoidCallback? onPrevious;

  const Step6ReviewSubmit({
    super.key,
    required this.controller,
    this.onSubmit,
    this.onPrevious,
  });

  @override
  State<Step6ReviewSubmit> createState() => _Step6ReviewSubmitState();
}

class _Step6ReviewSubmitState extends State<Step6ReviewSubmit> {
  bool _agreedToTerms = false;
  bool _agreedToRespectfulUse = false;
  bool _understoodMembership = false;

  @override
  Widget build(BuildContext context) {
    final profile = widget.controller.profileData;
    
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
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

              // Profile Summary
              _buildEditableSection('Basic Information', 0, [
                _buildDetailRow('Full Name', profile.fullName),
                _buildDetailRow('Age', profile.age?.toString() ?? ''),
                _buildDetailRow('Gender', profile.gender ?? ''),
                _buildDetailRow('Location', profile.location),
                if (profile.email?.isNotEmpty == true)
                  _buildDetailRow('Email', profile.email!),
                if (profile.phoneNumber?.isNotEmpty == true)
                  _buildDetailRow('Phone', '${profile.phoneCountryCode} ${profile.phoneNumber}'),
                if (profile.whatsAppPhoneNumber?.isNotEmpty == true)
                  _buildDetailRow('WhatsApp', '${profile.whatsAppPhoneCountryCode} ${profile.whatsAppPhoneNumber}'),
              ]),

              _buildEditableSection('Personal Details', 1, [
                if (profile.height?.isNotEmpty == true)
                  _buildDetailRow('Height', profile.height!),
                if (profile.education?.isNotEmpty == true)
                  _buildDetailRow('Education', profile.education!),
                if (profile.occupation?.isNotEmpty == true)
                  _buildDetailRow('Occupation', profile.occupation!),
                if (profile.religion?.isNotEmpty == true)
                  _buildDetailRow('Religion', profile.religion!),
                if (profile.caste?.isNotEmpty == true)
                  _buildDetailRow('Caste', profile.caste!),
                if (profile.maritalStatus?.isNotEmpty == true)
                  _buildDetailRow('Marital Status', profile.maritalStatus!),
              ]),

              if (profile.biography?.isNotEmpty == true)
                _buildEditableSection('Biography', 2, [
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

              _buildEditableSection('Preferences', 3, [
                if (profile.preferredAgeRange?.isNotEmpty == true)
                  _buildDetailRow('Age Range', profile.preferredAgeRange!),
                if (profile.preferredLocation?.isNotEmpty == true)
                  _buildDetailRow('Location', profile.preferredLocation!),
                if (profile.preferredEducation?.isNotEmpty == true)
                  _buildDetailRow('Education', profile.preferredEducation!),
                if (profile.preferredReligion?.isNotEmpty == true)
                  _buildDetailRow('Religion', profile.preferredReligion!),
              ]),

              if (profile.photos.isNotEmpty)
                _buildEditableSection('Photos', 4, [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: profile.photos.map((photo) => Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[200],
                      ),
                      child: const Icon(Icons.photo, color: Colors.grey),
                    )).toList(),
                  ),
                ]),

              const SizedBox(height: 32),

              // Terms and Agreements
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

              // Navigation Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onPrevious,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: gold600),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Previous',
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
                      onPressed: _canSubmit() ? () => widget.onSubmit?.call() : null,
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
    );
  }

  bool _canSubmit() {
    return _agreedToTerms && _agreedToRespectfulUse && _understoodMembership;
  }

  Widget _buildEditableSection(String title, int stepIndex, List<Widget> children) {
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
              onPressed: () => _editStep(stepIndex),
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

  void _editStep(int stepIndex) {
    widget.controller.goToStep(stepIndex);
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