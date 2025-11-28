import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/profile_controller.dart';
import '../../shared/aurum_theme.dart';

class Step3Biography extends StatefulWidget {
  final ProfileController controller;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const Step3Biography({
    super.key,
    required this.controller,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<Step3Biography> createState() => _Step3BiographyState();
}

class _Step3BiographyState extends State<Step3Biography> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  late final TextEditingController _biographyController;
  late final TextEditingController _lookingForController;

  // Selected interests
  List<String> _selectedInterests = [];

  final List<String> _availableInterests = [
    'Reading',
    'Traveling',
    'Cooking',
    'Music',
    'Dancing',
    'Sports',
    'Fitness',
    'Photography',
    'Art',
    'Movies',
    'Technology',
    'Nature',
    'Yoga',
    'Meditation',
    'Writing',
    'Gaming',
    'Fashion',
    'Food',
    'Adventure',
    'Learning',
  ];

  final int _maxBioChars = 1500;
  final int _minBioChars = 50;
  final int _maxLookingForChars = 500;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadExistingData();
  }

  void _initializeControllers() {
    _biographyController = TextEditingController();
    _lookingForController = TextEditingController();

    // Add listeners for real-time updates
    _biographyController.addListener(_updateData);
    _lookingForController.addListener(_updateData);
  }

  void _loadExistingData() {
    final profile = widget.controller.profileData;
    
    _biographyController.text = profile.biography;
    _lookingForController.text = profile.lookingFor ?? '';
    _selectedInterests = List<String>.from(profile.interests);
  }

  void _updateData() {
    widget.controller.updateBiography(
      biography: _biographyController.text,
      interests: _selectedInterests,
      lookingFor: _lookingForController.text.isEmpty ? null : _lookingForController.text,
    );
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        _selectedInterests.add(interest);
      }
    });
    _updateData();
  }

  @override
  void dispose() {
    _biographyController.dispose();
    _lookingForController.dispose();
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
              widget.controller.getStepTitle(2),
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.controller.getStepDescription(2),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Biography Section
            Text(
              'About Me *',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _biographyController,
              maxLength: _maxBioChars,
              maxLines: 8,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please tell us about yourself';
                }
                if (value.length < _minBioChars) {
                  return 'Please write at least $_minBioChars characters';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText: 'Tell us about yourself, your values, interests, and what makes you unique...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: Colors.grey[500],
                  fontSize: 14,
                ),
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
                contentPadding: const EdgeInsets.all(16),
                counterStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              style: GoogleFonts.plusJakartaSans(fontSize: 14),
              onChanged: (value) => setState(() {}),
            ),

            const SizedBox(height: 24),

            // Interests Section
            Text(
              'Your Interests',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select up to 10 interests that describe you',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableInterests.map((interest) {
                final isSelected = _selectedInterests.contains(interest);
                return FilterChip(
                  label: Text(
                    interest,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isSelected ? Colors.white : gold700,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: _selectedInterests.length < 10 || isSelected
                      ? (selected) => _toggleInterest(interest)
                      : null,
                  backgroundColor: Colors.grey[100],
                  selectedColor: gold600,
                  checkmarkColor: Colors.white,
                  side: BorderSide(
                    color: isSelected ? gold600 : Colors.grey[300]!,
                  ),
                );
              }).toList(),
            ),

            if (_selectedInterests.length >= 10)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Maximum 10 interests selected',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.orange[600],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // Looking For Section
            Text(
              'What I\'m Looking For (Optional)',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: gold900,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _lookingForController,
              maxLength: _maxLookingForChars,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Describe what you\'re looking for in a partner...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: Colors.grey[500],
                  fontSize: 14,
                ),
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
                contentPadding: const EdgeInsets.all(16),
                counterStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              style: GoogleFonts.plusJakartaSans(fontSize: 14),
            ),

            const SizedBox(height: 24),

            // Tips Card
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
                      Icon(Icons.lightbulb_outline, color: gold600, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Tips for a great profile',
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
                    '• Be authentic and genuine\n'
                    '• Share your passions and values\n'
                    '• Mention what makes you unique\n'
                    '• Be positive and optimistic\n'
                    '• Avoid negative language',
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

            // Character count indicator
            if (_biographyController.text.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _biographyController.text.length >= _minBioChars
                      ? Colors.green[50]
                      : Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _biographyController.text.length >= _minBioChars
                        ? Colors.green[200]!
                        : Colors.orange[200]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _biographyController.text.length >= _minBioChars
                          ? Icons.check_circle_outline
                          : Icons.info_outline,
                      color: _biographyController.text.length >= _minBioChars
                          ? Colors.green[600]
                          : Colors.orange[600],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _biographyController.text.length >= _minBioChars
                            ? 'Great! Your biography looks good.'
                            : 'Write ${_minBioChars - _biographyController.text.length} more characters to continue.',
                        style: GoogleFonts.plusJakartaSans(
                          color: _biographyController.text.length >= _minBioChars
                              ? Colors.green[700]
                              : Colors.orange[700],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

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
}