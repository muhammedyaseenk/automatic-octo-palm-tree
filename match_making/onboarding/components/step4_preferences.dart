import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/profile_controller.dart';
import '../../shared/aurum_theme.dart';

class Step4Preferences extends StatefulWidget {
  final ProfileController controller;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const Step4Preferences({
    super.key,
    required this.controller,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<Step4Preferences> createState() => _Step4PreferencesState();
}

class _Step4PreferencesState extends State<Step4Preferences> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  late final TextEditingController _minAgeController;
  late final TextEditingController _maxAgeController;
  late final TextEditingController _preferredLocationController;

  // Selected values
  String? _selectedPreferredReligion;
  String? _selectedPreferredEducation;

  final List<String> _religions = [
    'Any',
    'Hindu',
    'Muslim',
    'Christian',
    'Sikh',
    'Buddhist',
    'Jain',
    'Parsi',
    'Jewish',
    'Other',
    'No Religion',
  ];

  final List<String> _educationLevels = [
    'Any',
    'High School',
    'Bachelor\'s Degree',
    'Master\'s Degree',
    'PhD/Doctorate',
    'Professional Degree',
    'Diploma/Certificate',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadExistingData();
  }

  void _initializeControllers() {
    _minAgeController = TextEditingController();
    _maxAgeController = TextEditingController();
    _preferredLocationController = TextEditingController();

    // Add listeners for real-time updates
    _minAgeController.addListener(_updateData);
    _maxAgeController.addListener(_updateData);
    _preferredLocationController.addListener(_updateData);
  }

  void _loadExistingData() {
    final profile = widget.controller.profileData;
    
    _minAgeController.text = profile.minAge?.toString() ?? '';
    _maxAgeController.text = profile.maxAge?.toString() ?? '';
    _preferredLocationController.text = profile.preferredLocation ?? '';
    
    _selectedPreferredReligion = profile.preferredReligion;
    _selectedPreferredEducation = profile.preferredEducation;
  }

  void _updateData() {
    widget.controller.updatePreferences(
      minAge: int.tryParse(_minAgeController.text),
      maxAge: int.tryParse(_maxAgeController.text),
      preferredLocation: _preferredLocationController.text.isEmpty ? null : _preferredLocationController.text,
      preferredReligion: _selectedPreferredReligion,
      preferredEducation: _selectedPreferredEducation,
    );
  }

  @override
  void dispose() {
    _minAgeController.dispose();
    _maxAgeController.dispose();
    _preferredLocationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              widget.controller.getStepTitle(3),
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.controller.getStepDescription(3),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Age Range Preference
            Text(
              'Preferred Age Range *',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _minAgeController,
                    label: 'Min Age',
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value?.isEmpty == true) return 'Min age is required';
                      final age = int.tryParse(value!);
                      if (age == null || age < 18 || age > 80) {
                        return 'Age must be 18-80';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _maxAgeController,
                    label: 'Max Age',
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value?.isEmpty == true) return 'Max age is required';
                      final maxAge = int.tryParse(value!);
                      final minAge = int.tryParse(_minAgeController.text);
                      if (maxAge == null || maxAge < 18 || maxAge > 80) {
                        return 'Age must be 18-80';
                      }
                      if (minAge != null && maxAge < minAge) {
                        return 'Max age must be ≥ min age';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Preferred Location
            _buildTextField(
              controller: _preferredLocationController,
              label: 'Preferred Location (Optional)',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 20),

            // Preferred Religion
            _buildDropdown(
              value: _selectedPreferredReligion,
              label: 'Preferred Religion (Optional)',
              icon: Icons.temple_hindu,
              items: _religions,
              onChanged: (value) {
                setState(() {
                  _selectedPreferredReligion = value;
                });
                _updateData();
              },
            ),
            const SizedBox(height: 20),

            // Preferred Education
            _buildDropdown(
              value: _selectedPreferredEducation,
              label: 'Preferred Education Level (Optional)',
              icon: Icons.school,
              items: _educationLevels,
              onChanged: (value) {
                setState(() {
                  _selectedPreferredEducation = value;
                });
                _updateData();
              },
            ),

            const SizedBox(height: 32),

            // Information Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: gold600.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: gold300.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: gold600, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'About Preferences',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: gold900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'These preferences help us show you more compatible matches. You can always update them later in your settings.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Error message
            if (widget.controller.errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[600], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.controller.errorMessage!,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.red[700],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Navigation Buttons
            Row(
              children: [
                if (widget.onPrevious != null)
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
                if (widget.onPrevious != null) const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _updateData();
                        widget.onNext?.call();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold600,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Next',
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
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: gold900,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          decoration: InputDecoration(
            hintText: 'Enter $label',
            prefixIcon: Icon(icon, color: gold600),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: gold600, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String label,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: gold900,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          validator: validator,
          decoration: InputDecoration(
            hintText: 'Select $label',
            prefixIcon: Icon(icon, color: gold600),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: gold600, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: GoogleFonts.plusJakartaSans(fontSize: 14),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}