import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:country_code_picker/country_code_picker.dart';
import '../controllers/profile_controller.dart';
import '../models/profile_data.dart';
import '../../shared/aurum_theme.dart';

class Step1BasicInfo extends StatefulWidget {
  final ProfileController controller;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const Step1BasicInfo({
    super.key,
    required this.controller,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<Step1BasicInfo> createState() => _Step1BasicInfoState();
}

class _Step1BasicInfoState extends State<Step1BasicInfo> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  late final TextEditingController _fullNameController;
  late final TextEditingController _ageController;
  late final TextEditingController _locationController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneNumberController;
  late final TextEditingController _whatsAppNumberController;

  // Selected values
  String? _selectedGender;
  String _selectedCountryCode = '+91';
  String _selectedWhatsAppCountryCode = '+91';

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadExistingData();
  }

  void _initializeControllers() {
    _fullNameController = TextEditingController();
    _ageController = TextEditingController();
    _locationController = TextEditingController();
    _emailController = TextEditingController();
    _phoneNumberController = TextEditingController();
    _whatsAppNumberController = TextEditingController();

    // Add listeners for real-time updates
    _fullNameController.addListener(_updateData);
    _ageController.addListener(_updateData);
    _locationController.addListener(_updateData);
    _emailController.addListener(_updateData);
    _phoneNumberController.addListener(_updateData);
    _whatsAppNumberController.addListener(_updateData);
  }

  void _loadExistingData() {
    final profile = widget.controller.profileData;
    
    _fullNameController.text = profile.fullName;
    _ageController.text = profile.age?.toString() ?? '';
    _locationController.text = profile.location;
    _emailController.text = profile.email ?? '';
    _phoneNumberController.text = profile.phoneNumber ?? '';
    _whatsAppNumberController.text = profile.whatsAppPhoneNumber ?? '';
    
    _selectedGender = profile.gender;
    _selectedCountryCode = profile.phoneCountryCode ?? '+91';
    _selectedWhatsAppCountryCode = profile.whatsAppPhoneCountryCode ?? '+91';
  }

  void _updateData() {
    widget.controller.updateBasicInfo(
      fullName: _fullNameController.text,
      age: int.tryParse(_ageController.text),
      gender: _selectedGender,
      location: _locationController.text,
      email: _emailController.text.isEmpty ? null : _emailController.text,
      phoneNumber: _phoneNumberController.text.isEmpty ? null : _phoneNumberController.text,
      phoneCountryCode: _selectedCountryCode,
      whatsAppPhoneNumber: _whatsAppNumberController.text.isEmpty ? null : _whatsAppNumberController.text,
      whatsAppPhoneCountryCode: _selectedWhatsAppCountryCode,
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    _whatsAppNumberController.dispose();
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
              widget.controller.getStepTitle(0),
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.controller.getStepDescription(0),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Full Name
            _buildTextField(
              controller: _fullNameController,
              label: 'Full Name *',
              icon: Icons.person,
              validator: (value) => value?.isEmpty == true ? 'Name is required' : null,
            ),
            const SizedBox(height: 20),

            // Age and Gender Row
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _ageController,
                    label: 'Age *',
                    icon: Icons.cake,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value?.isEmpty == true) return 'Age is required';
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
                  child: _buildDropdown(
                    value: _selectedGender,
                    label: 'Gender *',
                    icon: Icons.wc,
                    items: ['Male', 'Female', 'Non-binary', 'Other'],
                    onChanged: (value) {
                      setState(() {
                        _selectedGender = value;
                      });
                      _updateData();
                    },
                    validator: (value) => value == null ? 'Gender is required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Location
            _buildTextField(
              controller: _locationController,
              label: 'Location *',
              icon: Icons.location_on,
              validator: (value) => value?.isEmpty == true ? 'Location is required' : null,
            ),
            const SizedBox(height: 20),

            // Email
            _buildTextField(
              controller: _emailController,
              label: 'Email Address (Optional)',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (!RegExp(r'^[\w.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Enter a valid email';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Phone Number
            Text(
              'Phone Number *',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                    color: Colors.grey[50],
                  ),
                  child: CountryCodePicker(
                    onChanged: (country) {
                      setState(() {
                        _selectedCountryCode = country.dialCode!;
                      });
                      _updateData();
                    },
                    initialSelection: 'IN',
                    favorite: const ['+91', 'IN', '+1', 'US'],
                    showCountryOnly: false,
                    showOnlyCountryWhenClosed: false,
                    alignLeft: false,
                    textStyle: GoogleFonts.plusJakartaSans(fontSize: 14),
                    dialogTextStyle: GoogleFonts.plusJakartaSans(fontSize: 14),
                    searchStyle: GoogleFonts.plusJakartaSans(fontSize: 14),
                    dialogSize: const Size(350, 500),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _phoneNumberController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9\-]')),
                    ],
                    decoration: InputDecoration(
                      hintText: 'Phone number',
                      prefixIcon: Icon(Icons.phone, color: gold600),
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
                    validator: (value) => value?.isEmpty == true ? 'Phone is required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // WhatsApp Number
            Text(
              'WhatsApp Number (Optional)',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                    color: Colors.grey[50],
                  ),
                  child: CountryCodePicker(
                    onChanged: (country) {
                      setState(() {
                        _selectedWhatsAppCountryCode = country.dialCode!;
                      });
                      _updateData();
                    },
                    initialSelection: 'IN',
                    favorite: const ['+91', 'IN', '+1', 'US'],
                    showCountryOnly: false,
                    showOnlyCountryWhenClosed: false,
                    alignLeft: false,
                    textStyle: GoogleFonts.plusJakartaSans(fontSize: 14),
                    dialogTextStyle: GoogleFonts.plusJakartaSans(fontSize: 14),
                    searchStyle: GoogleFonts.plusJakartaSans(fontSize: 14),
                    dialogSize: const Size(350, 500),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _whatsAppNumberController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9\-]')),
                    ],
                    decoration: InputDecoration(
                      hintText: 'WhatsApp number',
                      prefixIcon: Icon(Icons.chat, color: gold600),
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
                ),
              ],
            ),

            const SizedBox(height: 32),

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
          isExpanded: true,
          decoration: InputDecoration(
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
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}