import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// DATA MODEL
class ProfileData {
  String fullName;
  int? age;
  String? gender;
  String location;
  String? email;
  String? phoneNumber;
  String? phoneCountryCode;
  String? whatsAppPhoneNumber;
  String? whatsAppPhoneCountryCode;

  ProfileData({
    this.fullName = '',
    this.age,
    this.gender,
    this.location = '',
    this.email,
    this.phoneNumber,
    this.phoneCountryCode,
    this.whatsAppPhoneNumber,
    this.whatsAppPhoneCountryCode,
  });
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurum Profile Creation',
      theme: ThemeData(useMaterial3: true),
      home: const CreateProfileScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _whatsAppNumberController = TextEditingController();

  ProfileData _profileData = ProfileData();
  String? _selectedCountryCode;
  String? _selectedWhatsAppCountryCode;

  final List<Map<String, String>> _countryCodes = const [{'display': '🇮🇳 +91', 'value': '+91'}, // India
  ];

  @override
  void initState() {
    super.initState();

    // Default country codes to India if not already set in profileData
    _profileData.phoneCountryCode ??= '+91';
    _profileData.whatsAppPhoneCountryCode ??= '+91';

    _fullNameController.text = _profileData.fullName;
    _ageController.text = _profileData.age?.toString() ?? '';
    _locationController.text = _profileData.location;
    _emailController.text = _profileData.email ?? '';
    _phoneNumberController.text = _profileData.phoneNumber ?? '';
    _whatsAppNumberController.text = _profileData.whatsAppPhoneNumber ?? '';

    // Initialize selected dropdown values from profileData (now with defaults)
    _selectedCountryCode = _profileData.phoneCountryCode;
    _selectedWhatsAppCountryCode = _profileData.whatsAppPhoneCountryCode;

    _fullNameController.addListener(() {
      _profileData.fullName = _fullNameController.text;
    });

    _ageController.addListener(() {
      _profileData.age = int.tryParse(_ageController.text);
    });

    _locationController.addListener(() {
      _profileData.location = _locationController.text;
    });

    _emailController.addListener(() {
      _profileData.email =
          _emailController.text.isEmpty ? null : _emailController.text;
    });

    _phoneNumberController.addListener(() {
      _profileData.phoneNumber =
          _phoneNumberController.text.isEmpty ? null : _phoneNumberController.text;
    });

    _whatsAppNumberController.addListener(() {
      _profileData.whatsAppPhoneNumber =
          _whatsAppNumberController.text.isEmpty
              ? null
              : _whatsAppNumberController.text;
    });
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
    const primary = Color(0xFFE7A713);
    const backgroundLight = Color(0xFFF8F7F6);
    const foregroundLight = Color(0xFF181611);
    const borderLight = Color(0xFFE6E2DB);
    const mutedLight = Color(0xFF897D61);

    // Prepare items list for phone country code dropdown
    List<Map<String, String>> phoneCountryCodesForDropdown = List<Map<String, String>>.from(_countryCodes);
    if (_selectedCountryCode != null &&
        !_countryCodes.any((country) => country['value'] == _selectedCountryCode)) {
      phoneCountryCodesForDropdown.add({'display': 'Custom: $_selectedCountryCode', 'value': _selectedCountryCode!});
    }

    // Prepare items list for WhatsApp country code dropdown
    List<Map<String, String>> whatsAppCountryCodesForDropdown = List<Map<String, String>>.from(_countryCodes);
    if (_selectedWhatsAppCountryCode != null &&
        !_countryCodes.any((country) => country['value'] == _selectedWhatsAppCountryCode)) {
      whatsAppCountryCodesForDropdown.add({'display': 'Custom: $_selectedWhatsAppCountryCode', 'value': _selectedWhatsAppCountryCode!});
    }

    return Scaffold(
      backgroundColor: backgroundLight,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TITLE
                        Center(
                          child: Text(
                            "Aurum",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: foregroundLight,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        Center(
                          child: Text(
                            "Begin Your Journey",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: foregroundLight,
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // STEP BAR
                        Text(
                          "Step 1 of 4",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: foregroundLight,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            height: 8,
                            color: borderLight,
                            child: const Row(
                              children: [
                                Expanded(flex: 25, child: ColoredBox(color: primary)),
                                Expanded(flex: 75, child: SizedBox()),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                        Container(height: 1, color: borderLight),
                        const SizedBox(height: 20),

                        // FULL NAME
                        const CustomLabel(text: "Full Name", color: foregroundLight),
                        CustomTextField(
                          controller: _fullNameController,
                          placeholder: "e.g., Alex Taylor",
                          textColor: foregroundLight,
                          borderColor: borderLight,
                          verticalPadding: 10,
                        ),
                        const SizedBox(height: 16),

                        // AGE + GENDER
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CustomLabel(text: "Age", color: foregroundLight),
                                  CustomTextField(
                                    controller: _ageController,
                                    placeholder: "e.g., 32",
                                    textColor: foregroundLight,
                                    borderColor: borderLight,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    verticalPadding: 10,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CustomLabel(
                                      text: "Gender", color: foregroundLight),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: borderLight),
                                    ),
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      decoration: const InputDecoration(
                                        isDense: true,
                                        border: InputBorder.none,
                                      ),
                                      hint: Text(
                                        "Select",
                                        style: GoogleFonts.plusJakartaSans(
                                          color: mutedLight,
                                          fontSize: 14,
                                        ),
                                      ),
                                      value: _profileData.gender,
                                      items: <String>[
                                        "Male",
                                        "Female",
                                        "Non-binary",
                                        "Other",
                                        "Prefer not to say",
                                      ].map<DropdownMenuItem<String>>((String gender) {
                                        return DropdownMenuItem<String>(
                                          value: gender,
                                          child: Text(
                                            gender,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              color: foregroundLight,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (String? value) {
                                        setState(() {
                                          _profileData.gender = value;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // LOCATION
                        const CustomLabel(text: "Location", color: foregroundLight),
                        CustomTextField(
                          controller: _locationController,
                          placeholder: "e.g., New York, NY",
                          textColor: foregroundLight,
                          borderColor: borderLight,
                          verticalPadding: 10,
                        ),

                        const SizedBox(height: 16),

                        // EMAIL
                        const CustomLabel(
                            text: "Email Address (Optional)",
                            color: foregroundLight),
                        CustomTextField(
                          controller: _emailController,
                          placeholder: "e.g., alex.taylor@example.com",
                          textColor: foregroundLight,
                          borderColor: borderLight,
                          keyboardType: TextInputType.emailAddress,
                          verticalPadding: 10,
                        ),

                        const SizedBox(height: 16),

                        // PHONE
                        const CustomLabel(
                            text: "Phone Number", color: foregroundLight),
                        Row(
                          children: [
                            Container(
                              width: 120,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderLight),
                              ),
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                value: _selectedCountryCode,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                                hint: Text(
                                  "Code",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: mutedLight,
                                    fontSize: 14,
                                  ),
                                ),
                                items: phoneCountryCodesForDropdown.map<DropdownMenuItem<String>>((country) {
                                  return DropdownMenuItem<String>(
                                    value: country['value'],
                                    child: Text(
                                      country['display']!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        color: foregroundLight,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (String? value) {
                                  setState(() {
                                    _selectedCountryCode = value;
                                    _profileData.phoneCountryCode = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CustomTextField(
                                controller: _phoneNumberController,
                                placeholder: "e.g., 555-123-4567",
                                textColor: foregroundLight,
                                borderColor: borderLight,
                                keyboardType: TextInputType.phone,
                                verticalPadding: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9\-]')),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // WHATSAPP NUMBER
                        const CustomLabel(
                            text: "WhatsApp Number (Optional)",
                            color: foregroundLight),
                        Row(
                          children: [
                            Container(
                              width: 120,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderLight),
                              ),
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                value: _selectedWhatsAppCountryCode,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                                hint: Text(
                                  "Code",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: mutedLight,
                                    fontSize: 14,
                                  ),
                                ),
                                items: whatsAppCountryCodesForDropdown.map<DropdownMenuItem<String>>((country) {
                                  return DropdownMenuItem<String>(
                                    value: country['value'],
                                    child: Text(
                                      country['display']!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        color: foregroundLight,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (String? value) {
                                  setState(() {
                                    _selectedWhatsAppCountryCode = value;
                                    _profileData.whatsAppPhoneCountryCode = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CustomTextField(
                                controller: _whatsAppNumberController,
                                placeholder: "e.g., 555-123-4567",
                                textColor: foregroundLight,
                                borderColor: borderLight,
                                keyboardType: TextInputType.phone,
                                verticalPadding: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9\-]')),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // NEXT BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      if (_profileData.fullName.isEmpty ||
                          _profileData.phoneNumber == null ||
                          _selectedCountryCode == null ||
                          _profileData.phoneNumber!.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Please complete all mandatory fields.")),
                        );
                        return;
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Submitted: ${_profileData.fullName}, Phone: ${_profileData.phoneCountryCode}${_profileData.phoneNumber}",
                          ),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Next",
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            color: backgroundLight,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, color: backgroundLight),
                      ],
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
}

// LABEL WIDGET
class CustomLabel extends StatelessWidget {
  final String text;
  final Color color;

  const CustomLabel({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// CLEANER & SMALLER TEXT FIELD
class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String placeholder;
  final Color textColor;
  final Color borderColor;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final double verticalPadding; // controls height

  const CustomTextField({
    super.key,
    this.controller,
    required this.placeholder,
    required this.textColor,
    required this.borderColor,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.verticalPadding = 10, // default smaller height
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.plusJakartaSans(fontSize: 15, color: textColor),
      decoration: InputDecoration(
        isDense: true,
        hintText: placeholder,
        hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: verticalPadding,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE7A713), width: 2),
        ),
      ),
    );
  }
}