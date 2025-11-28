import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/profile_controller.dart';
import '../../shared/aurum_theme.dart';

class Step2PersonalDetails extends StatefulWidget {
  final ProfileController controller;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const Step2PersonalDetails({
    super.key,
    required this.controller,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<Step2PersonalDetails> createState() => _Step2PersonalDetailsState();
}

class _Step2PersonalDetailsState extends State<Step2PersonalDetails> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  late final TextEditingController _heightController;
  late final TextEditingController _occupationController;
  late final TextEditingController _educationController;
  late final TextEditingController _casteController;

  // Selected values
  String? _selectedReligion;
  String? _selectedMaritalStatus;

  final List<String> _religions = [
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

  final List<String> _maritalStatuses = [
    'Never Married',
    'Divorced',
    'Widowed',
    'Separated',
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadExistingData();
  }

  void _initializeControllers() {
    _heightController = TextEditingController();
    _occupationController = TextEditingController();
    _educationController = TextEditingController();
    _casteController = TextEditingController();

    // Add listeners for real-time updates
    _heightController.addListener(_updateData);
    _occupationController.addListener(_updateData);
    _educationController.addListener(_updateData);
    _casteController.addListener(_updateData);
  }

  void _loadExistingData() {
    final profile = widget.controller.profileData;
    
    _heightController.text = profile.height ?? '';
    _occupationController.text = profile.occupation ?? '';
    _educationController.text = profile.education ?? '';
    _casteController.text = profile.caste ?? '';
    
    _selectedReligion = profile.religion;
    _selectedMaritalStatus = profile.maritalStatus;
  }

  void _updateData() {
    widget.controller.updatePersonalDetails(
      height: _heightController.text.isEmpty ? null : _heightController.text,
      occupation: _occupationController.text.isEmpty ? null : _occupationController.text,
      education: _educationController.text.isEmpty ? null : _educationController.text,
      religion: _selectedReligion,
      caste: _casteController.text.isEmpty ? null : _casteController.text,
      maritalStatus: _selectedMaritalStatus,
    );
  }

  @override
  void dispose() {
    _heightController.dispose();
    _occupationController.dispose();
    _educationController.dispose();
    _casteController.dispose();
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
              widget.controller.getStepTitle(1),
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.controller.getStepDescription(1),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Height
            _buildTextField(
              controller: _heightController,
              label: 'Height (cm)',
              icon: Icons.height,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final height = int.tryParse(value);
                  if (height == null || height < 120 || height > 250) {
                    return 'Height must be between 120-250 cm';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Occupation
            _buildTextField(
              controller: _occupationController,
              label: 'Occupation *',
              icon: Icons.work,
              validator: (value) => value?.isEmpty == true ? 'Occupation is required' : null,
            ),
            const SizedBox(height: 20),

            // Education
            _buildTextField(
              controller: _educationController,
              label: 'Education *',
              icon: Icons.school,
              validator: (value) => value?.isEmpty == true ? 'Education is required' : null,
            ),
            const SizedBox(height: 20),

            // Religion
            _buildDropdown(
              value: _selectedReligion,
              label: 'Religion *',
              icon: Icons.temple_hindu,
              items: _religions,
              onChanged: (value) {
                setState(() {
                  _selectedReligion = value;
                });
                _updateData();
              },
              validator: (value) => value == null ? 'Religion is required' : null,
            ),
            const SizedBox(height: 20),

            // Caste (Optional)
            _buildTextField(
              controller: _casteController,
              label: 'Caste (Optional)',
              icon: Icons.family_restroom,
            ),
            const SizedBox(height: 20),

            // Marital Status
            _buildDropdown(
              value: _selectedMaritalStatus,
              label: 'Marital Status *',
              icon: Icons.favorite,
              items: _maritalStatuses,
              onChanged: (value) {
                setState(() {
                  _selectedMaritalStatus = value;
                });
                _updateData();
              },
              validator: (value) => value == null ? 'Marital status is required' : null,
            ),

            const SizedBox(height: 32),

            // Additional Information Card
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
                        'Why we ask for this information',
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
                    'This information helps us find better matches for you based on compatibility factors that matter to you and your potential partners.',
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