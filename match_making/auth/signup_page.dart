import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/emojione_monotone.dart';
import '../core/secure_api_client.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _whatsAppNumberController =
      TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _termsAccepted = false;
  bool _isLoading = false;

  String _selectedCountryCode = '+1'; // Default to US country code

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneNumberController.dispose();
    _whatsAppNumberController.dispose();
    super.dispose();
  }

  // -------- Validation helpers --------

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().split(' ').length < 2) {
      return 'Please enter your full name';
    }
    if (value.length > 80) {
      return 'Name is too long';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    if (value.contains('<') || value.contains('>') || value.contains('script')) {
      return 'Invalid email content';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'At least 8 characters required';
    }
    // You can add stronger rules here if you want.
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // -------- Signup handler --------

  Future<void> _handleCreateAccount() async {
    FocusScope.of(context).unfocus();

    if (!_termsAccepted) {
      _showDialog(
        'Terms Not Accepted',
        'Please agree to the Terms & Conditions to continue.',
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final fullName = _fullNameController.text.trim();
      final email = _emailController.text.trim().toLowerCase();
      final password = _passwordController.text;
      final phone = '${_selectedCountryCode}${_phoneNumberController.text.trim()}';
      final whatsapp = _whatsAppNumberController.text.trim().isNotEmpty
          ? '${_selectedCountryCode}${_whatsAppNumberController.text.trim()}'
          : null;

      final api = SecureApiClient();

      final response = await api.post('/auth/register', body: {
        'phone': phone, // Correct phone number
        'email': email.isNotEmpty ? email : null, // Optional email
        'password': password, // Required password
        'whatsapp': whatsapp, // Optional WhatsApp number
      });

      if (response.success) {
        // Optional: you could auto-login here by calling /auth/login,
        // but for clarity we send user back to Login.
        if (mounted) {
          _showDialog(
            'Account Created',
            'Your Aurum account has been created successfully. Please log in to continue.',
            onOk: () {
              Navigator.pop(context); // close dialog
              Navigator.pushReplacementNamed(context, '/login');
            },
          );
        }
      } else {
        if (response.error == 'Phone number already registered') {
          _showDialog(
            'Phone Number Exists',
            'The phone number you entered is already registered. Please use a different number or log in.',
          );
          return;
        }
        _showDialog(
          'Sign Up Failed',
          response.error ?? 'Unable to create account. Please try again.',
        );
      }
    } catch (e) {
      _showDialog(
        'Error',
        'An unexpected error occurred. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showDialog(String title, String message, {VoidCallback? onOk}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (onOk != null) onOk();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // -------- UI builders --------

  Widget _buildTextField(
    String label,
    String placeholder, {
    TextEditingController? controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            color: isDark
                ? const Color(0xFFB0B0B0)
                : const Color(0xFF6E6B66),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(
              fontSize: 14,
              color: isDark
                  ? const Color(0xFF666666)
                  : const Color(0xFFB0AAA0),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 0,
              vertical: 10,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(
                color: Color(0xFFD6D0C4),
                width: 1,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            errorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(
                color: Colors.red,
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(
    String label,
    String placeholder, {
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            color: isDark
                ? const Color(0xFFB0B0B0)
                : const Color(0xFF6E6B66),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: !isVisible,
          validator: validator,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(
              fontSize: 14,
              color: isDark
                  ? const Color(0xFF666666)
                  : const Color(0xFFB0AAA0),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                isVisible ? Icons.visibility_off : Icons.visibility,
                size: 20,
                color: isDark
                    ? const Color(0xFF888888)
                    : const Color(0xFFB0AAA0),
              ),
              onPressed: onToggle,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 0,
              vertical: 10,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(
                color: Color(0xFFD6D0C4),
                width: 1,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            errorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(
                color: Colors.red,
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Aurum',
                    style: TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: isDark
                              ? const Color(0xFF444444)
                              : const Color(0xFFD6D0C4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Iconify(
                        EmojioneMonotone.tulip,
                        color: Theme.of(context).primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: isDark
                              ? const Color(0xFF444444)
                              : const Color(0xFFD6D0C4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Begin Your Story',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: 40,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? const Color(0xFFF0F0F0)
                          : const Color(0xFF2C2A26),
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildTextField(
                    'Full Name',
                    'Enter your full name',
                    controller: _fullNameController,
                    validator: _validateFullName,
                  ),
                  const SizedBox(height: 20),

                  _buildTextField(
                    'Email Address',
                    'Enter your email address',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 20),

                  _buildPasswordField(
                    'Password',
                    'Create a secure password',
                    controller: _passwordController,
                    isVisible: _showPassword,
                    onToggle: () {
                      setState(() {
                        _showPassword = !_showPassword;
                      });
                    },
                    validator: _validatePassword,
                  ),
                  const SizedBox(height: 20),

                  _buildPasswordField(
                    'Confirm Password',
                    'Confirm your password',
                    controller: _confirmPasswordController,
                    isVisible: _showConfirmPassword,
                    onToggle: () {
                      setState(() {
                        _showConfirmPassword = !_showConfirmPassword;
                      });
                    },
                    validator: _validateConfirmPassword,
                  ),
                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _phoneNumberController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      hintText: 'Enter your phone number',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Phone number is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Checkbox(
                        value: _termsAccepted,
                        onChanged: (val) {
                          setState(() {
                            _termsAccepted = val ?? false;
                          });
                        },
                        activeColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            text: 'I agree to the ',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? const Color(0xFF999999)
                                  : const Color(0xFF6E6B66),
                            ),
                            children: [
                              TextSpan(
                                text: 'Terms & Conditions',
                                style: TextStyle(
                                  decoration: TextDecoration.underline,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleCreateAccount,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                          side: BorderSide(
                            color: Theme.of(context).primaryColor,
                            width: 1.5,
                          ),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              'Create Account',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFF1A1A1A)
                                    : const Color(0xFFF9F8F6),
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: Text.rich(
                      TextSpan(
                        text: 'Already a member? ',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? const Color(0xFF999999)
                              : const Color(0xFF6E6B66),
                        ),
                        children: [
                          TextSpan(
                            text: 'Sign In',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// // import 'package:flutter/material.dart';

// // // void main() {
// // //   runApp(const AurumApp());
// // // }

// // class AurumApp extends StatelessWidget {
// //   const AurumApp({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'Aurum - Create Account',
// //       theme: ThemeData(
// //         fontFamily: 'Plus Jakarta Sans',
// //         scaffoldBackgroundColor: const Color(0xFFF9F8F6), // background-light
// //         primaryColor: const Color(0xFFC0A062), // primary
// //         textTheme: const TextTheme(
// //           bodyMedium: TextStyle(color: Color(0xFF2C2A26)), // text-primary
// //         ),
// //       ),
// //       darkTheme: ThemeData(
// //         brightness: Brightness.dark,
// //         fontFamily: 'Plus Jakarta Sans',
// //         scaffoldBackgroundColor: const Color(0xFF1A1A1A), // background-dark
// //         primaryColor: const Color(0xFFC0A062),
// //         textTheme: const TextTheme(
// //           bodyMedium: TextStyle(color: Color(0xFFF0F0F0)), // text-primary-dark
// //         ),
// //       ),
// //       home: const CreateAccountPage(),
// //     );
// //   }
// // }

// // class CreateAccountPage extends StatefulWidget {
// //   const CreateAccountPage({super.key});

// //   @override
// //   State<CreateAccountPage> createState() => _CreateAccountPageState();
// // }

// // class _CreateAccountPageState extends State<CreateAccountPage> {
// //   bool showPassword = false;
// //   bool showConfirmPassword = false;
// //   bool termsAccepted = false;

// //   @override
// //   Widget build(BuildContext context) {
// //     final isDark = Theme.of(context).brightness == Brightness.dark;
// //     return Scaffold(
// //       body: SingleChildScrollView(
// //         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
// //         child: Center(
// //           child: ConstrainedBox(
// //             constraints: const BoxConstraints(maxWidth: 400),
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.center,
// //               children: [
// //                 Text(
// //                   'Aurum',
// //                   style: TextStyle(
// //                     fontFamily: 'Playfair Display',
// //                     fontSize: 28,
// //                     fontWeight: FontWeight.w500,
// //                     letterSpacing: 2,
// //                     color: Theme.of(context).primaryColor,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 40),
// //                 Row(
// //                   children: [
// //                     Expanded(
// //                       child: Container(
// //                         height: 1,
// //                         color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4),
// //                       ),
// //                     ),
// //                     const SizedBox(width: 12),
// //                     Icon(Icons.star, color: Theme.of(context).primaryColor, size: 20),
// //                     const SizedBox(width: 12),
// //                     Expanded(
// //                       child: Container(
// //                         height: 1,
// //                         color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 const SizedBox(height: 40),
// //                 Text(
// //                   'Begin Your Story',
// //                   textAlign: TextAlign.center,
// //                   style: TextStyle(
// //                     fontFamily: 'Playfair Display',
// //                     fontSize: 40,
// //                     fontWeight: FontWeight.w500,
// //                     color: isDark ? const Color(0xFFF0F0F0) : const Color(0xFF2C2A26),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 40),
// //                 _buildTextField('FULL NAME', 'Enter your full name'),
// //                 _buildTextField('EMAIL ADDRESS', 'Enter your email address', keyboardType: TextInputType.emailAddress),
// //                 _buildPasswordField('PASSWORD', 'Create a secure password', showPassword, (val) {
// //                   setState(() {
// //                     showPassword = val;
// //                   });
// //                 }),
// //                 _buildPasswordField('CONFIRM PASSWORD', 'Confirm your password', showConfirmPassword, (val) {
// //                   setState(() {
// //                     showConfirmPassword = val;
// //                   });
// //                 }),
// //                 Row(
// //                   children: [
// //                     Checkbox(
// //                       value: termsAccepted,
// //                       onChanged: (val) {
// //                         setState(() {
// //                           termsAccepted = val ?? false;
// //                         });
// //                       },
// //                       activeColor: Theme.of(context).primaryColor,
// //                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
// //                     ),
// //                     Expanded(
// //                       child: RichText(
// //                         text: TextSpan(
// //                           text: 'I agree to the ',
// //                           style: TextStyle(
// //                             fontSize: 14,
// //                             color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
// //                           ),
// //                           children: [
// //                             TextSpan(
// //                               text: 'Terms & Conditions',
// //                               style: TextStyle(
// //                                 decoration: TextDecoration.underline,
// //                                 color: Theme.of(context).primaryColor,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 const SizedBox(height: 24),
// //                 SizedBox(
// //                   width: double.infinity,
// //                   height: 56,
// //                   child: ElevatedButton(
// //                     onPressed: () {},
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Theme.of(context).primaryColor,
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(28),
// //                         side: BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
// //                       ),
// //                       textStyle: const TextStyle(
// //                         fontSize: 16,
// //                         fontWeight: FontWeight.w600,
// //                       ),
// //                     ),
// //                     child: Text(
// //                       'Create Account',
// //                       style: TextStyle(
// //                         color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9F8F6),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 24),
// //                 Text.rich(
// //                   TextSpan(
// //                     text: 'Already a member? ',
// //                     style: TextStyle(
// //                       fontSize: 14,
// //                       color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
// //                     ),
// //                     children: [
// //                       TextSpan(
// //                         text: 'Sign In',
// //                         style: TextStyle(
// //                           fontWeight: FontWeight.w600,
// //                           color: Theme.of(context).primaryColor,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                   textAlign: TextAlign.center,
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildTextField(String label, String placeholder, {TextInputType keyboardType = TextInputType.text}) {
// //     final isDark = WidgetsBinding.instance.window.platformBrightness == Brightness.dark;
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontSize: 12,
// //             fontWeight: FontWeight.w500,
// //             letterSpacing: 1,
// //             color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
// //           ),
// //         ),
// //         const SizedBox(height: 6),
// //         TextField(
// //           keyboardType: keyboardType,
// //           decoration: InputDecoration(
// //             hintText: placeholder,
// //             filled: true,
// //             fillColor: Colors.transparent,
// //             border: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(12),
// //               borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
// //             ),
// //             enabledBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(12),
// //               borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
// //             ),
// //             focusedBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(12),
// //               borderSide: BorderSide(color: const Color(0xFFC0A062)),
// //             ),
// //             contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildPasswordField(String label, String placeholder, bool show, Function(bool) onToggle) {
// //     final isDark = WidgetsBinding.instance.window.platformBrightness == Brightness.dark;
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontSize: 12,
// //             fontWeight: FontWeight.w500,
// //             letterSpacing: 1,
// //             color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
// //           ),
// //         ),
// //         const SizedBox(height: 6),
// //         Stack(
// //           children: [
// //             TextField(
// //               obscureText: !show,
// //               decoration: InputDecoration(
// //                 hintText: placeholder,
// //                 filled: true,
// //                 fillColor: Colors.transparent,
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                   borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
// //                 ),
// //                 enabledBorder: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                   borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
// //                 ),
// //                 focusedBorder: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                   borderSide: BorderSide(color: const Color(0xFFC0A062)),
// //                 ),
// //                 contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
// //               ),
// //             ),
// //             Positioned(
// //               right: 0,
// //               top: 0,
// //               bottom: 0,
// //               child: IconButton(
// //                 icon: const Icon(Icons.visibility, size: 24),
// //                 color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
// //                 onPressed: () {
// //                   onToggle(!show);
// //                 },
// //               ),
// //             ),
// //           ],
// //         ),
// //       ],
// //     );
// //   }
// // }


// // lib/match_making/create_account_page.dart
// import 'package:flutter/material.dart';
// import 'package:iconify_flutter/iconify_flutter.dart';
// import 'package:iconify_flutter/icons/emojione_monotone.dart';

// class CreateAccountPage extends StatefulWidget {
//   const CreateAccountPage({super.key});

//   @override
//   State<CreateAccountPage> createState() => _CreateAccountPageState();
// }

// class _CreateAccountPageState extends State<CreateAccountPage> {
//   bool showPassword = false;
//   bool showConfirmPassword = false;
//   bool termsAccepted = false;

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 400),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Text(
//                   'Aurum',
//                   style: TextStyle(
//                     fontFamily: 'Playfair Display',
//                     fontSize: 28,
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 2,
//                     color: Theme.of(context).primaryColor,
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Container(
//                         height: 1,
//                         color: isDark
//                             ? const Color(0xFF444444)
//                             : const Color(0xFFD6D0C4),
//                       ),
//                     ),

