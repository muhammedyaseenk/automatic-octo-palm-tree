import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/emojione_monotone.dart';
import 'signup_page.dart';

class AurumLoginPage extends StatefulWidget {
  const AurumLoginPage({super.key});

  @override
  State<AurumLoginPage> createState() => _AurumLoginPageState();
}

class _AurumLoginPageState extends State<AurumLoginPage> {
  bool _showPassword = false;
  bool _isLoading = false;
  
  // Form controllers with security measures
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  // Security: Rate limiting
  int _loginAttempts = 0;
  DateTime? _lastAttempt;
  static const int maxAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 15);

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  @override
  void dispose() {
    // Security: Clear sensitive data from memory
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Load previously saved email for convenience
  Future<void> _loadSavedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('login_email');
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _emailController.text = savedEmail;
      }
    } catch (e) {
      // Ignore errors - not critical
    }
  }

  // Save email for future logins (email only, never password)
  Future<void> _saveEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('login_email', email);
    } catch (e) {
      // Ignore errors - not critical
    }
  }

  // Security: Input validation and sanitization
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    // Security: Email format validation with regex
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    // Security: Check for suspicious patterns
    if (value.contains('<') || value.contains('>') || value.contains('script')) {
      return 'Invalid email format';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  // Security: Rate limiting check
  bool _isRateLimited() {
    if (_lastAttempt != null && _loginAttempts >= maxAttempts) {
      final timeSinceLastAttempt = DateTime.now().difference(_lastAttempt!);
      if (timeSinceLastAttempt < lockoutDuration) {
        return true;
      } else {
        // Reset attempts after lockout period
        _loginAttempts = 0;
        _lastAttempt = null;
      }
    }
    return false;
  }

  // Security: Hash password before sending (client-side hashing for demo)
  String _hashPassword(String password) {
    // TODO: In production - Use proper salt + bcrypt on server side
    // This is just for demo - never rely on client-side hashing alone
    final bytes = utf8.encode(password + 'aurum_salt_2024');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _handleLogin() async {
    // Security: Rate limiting check
    if (_isRateLimited()) {
      final remainingTime = lockoutDuration - DateTime.now().difference(_lastAttempt!);
      _showSecurityDialog(
        'Account Temporarily Locked',
        'Too many failed attempts. Please try again in ${remainingTime.inMinutes} minutes.'
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Security: Sanitize inputs
      final email = _emailController.text.trim().toLowerCase();
      final password = _passwordController.text;
      
      // Security: Hash password
      final hashedPassword = _hashPassword(password);
      
      // TODO: In production - Implement secure authentication
      final loginResult = await _authenticateUser(email, hashedPassword);
      
      if (loginResult['success']) {
        // Save email for future convenience (never save password)
        await _saveEmail(email);
        
        // Security: Clear form data
        _emailController.clear();
        _passwordController.clear();
        
        // Security: Reset login attempts on success
        _loginAttempts = 0;
        _lastAttempt = null;
        
        // Navigate to dashboard
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } else {
        // Security: Increment failed attempts
        _loginAttempts++;
        _lastAttempt = DateTime.now();
        
        _showSecurityDialog(
          'Login Failed',
          loginResult['message'] ?? 'Invalid credentials'
        );
      }
    } catch (e) {
      _showSecurityDialog(
        'Error',
        'An unexpected error occurred. Please try again.'
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // TODO: In production - Implement secure server authentication
  Future<Map<String, dynamic>> _authenticateUser(String email, String hashedPassword) async {
    /*
    PRODUCTION IMPLEMENTATION REQUIRED:
    
    1. HTTPS API call to secure authentication endpoint
    2. Server-side password verification with bcrypt/Argon2
    3. JWT token generation with proper expiration
    4. Multi-factor authentication (MFA) support
    5. Device fingerprinting and anomaly detection
    6. Secure session management
    7. Account lockout policies
    8. Audit logging for security events
    9. CAPTCHA integration after failed attempts
    10. Biometric authentication support
    
    Security Headers Required:
    - Content-Security-Policy
    - X-Frame-Options: DENY
    - X-Content-Type-Options: nosniff
    - Strict-Transport-Security
    - X-XSS-Protection
    
    Database Security:
    - Encrypted password storage (bcrypt + salt)
    - Encrypted PII data at rest
    - Database connection encryption (TLS)
    - SQL injection prevention
    - Regular security audits
    
    Network Security:
    - Certificate pinning
    - Request/response encryption
    - API rate limiting
    - DDoS protection
    - Geo-blocking for suspicious locations
    */
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Dummy authentication - replace with real implementation
    if (email == 'demo@aurum.com' && hashedPassword.isNotEmpty) {
      return {
        'success': true,
        'token': 'dummy_jwt_token_here',
        'user': {
          'id': 'user_123',
          'email': email,
          'verified': true,
          'profile_complete': 85
        }
      };
    }
    
    return {
      'success': false,
      'message': 'Invalid email or password'
    };
  }

  Future<void> _handleForgotPassword() async {
    if (_emailController.text.isEmpty) {
      _showSecurityDialog(
        'Email Required',
        'Please enter your email address first.'
      );
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    if (_validateEmail(email) != null) {
      _showSecurityDialog(
        'Invalid Email',
        'Please enter a valid email address.'
      );
      return;
    }

    /*
    TODO: In production - Implement secure password reset
    
    1. Generate cryptographically secure reset token
    2. Store token with expiration (15-30 minutes)
    3. Send secure email with reset link
    4. Implement rate limiting for reset requests
    5. Log security events
    6. Verify user identity before reset
    7. Force password change on next login
    8. Invalidate all existing sessions
    9. Send notification to user about password reset
    10. Implement CAPTCHA for reset requests
    */
    
    _showSecurityDialog(
      'Password Reset',
      'If an account exists with this email, you will receive password reset instructions.'
    );
  }

  void _showSecurityDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGold = Color(0xFFD4AF37);
    const Color charcoal = Color(0xFF282828);
    const Color grey = Color(0xFFB0B0B0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Decorative side lines on wide screens
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 1024) {
                  return Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Center(
                          child: Container(
                            height: constraints.maxHeight / 2,
                            width: 1,
                            color: grey.withOpacity(0.3),
                          ),
                        ),
                      ),
                      const Expanded(flex: 2, child: SizedBox()),
                      Expanded(
                        flex: 1,
                        child: Center(
                          child: Container(
                            height: constraints.maxHeight / 2,
                            width: 1,
                            color: grey.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Aurum",
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: charcoal,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 1,
                                color: grey,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Iconify(
                              EmojioneMonotone.tulip,
                              color: primaryGold,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Text(
                          "Welcome Back",
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: charcoal,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Email field
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Email Address",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: charcoal,
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          enableSuggestions: false,
                          validator: _validateEmail,
                          style: GoogleFonts.poppins(
                            color: charcoal,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            hintText: "Enter your email",
                            hintStyle: GoogleFonts.poppins(
                              color: grey.withOpacity(0.8),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: grey, width: 1),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: primaryGold, width: 2),
                            ),
                            errorBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.red, width: 1),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 4),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Password field
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Password",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: charcoal,
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_showPassword,
                          autocorrect: false,
                          enableSuggestions: false,
                          validator: _validatePassword,
                          style: GoogleFonts.poppins(
                            color: charcoal,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            hintText: "Enter your password",
                            hintStyle: GoogleFonts.poppins(
                              color: grey.withOpacity(0.8),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: grey, width: 1),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: primaryGold, width: 2),
                            ),
                            errorBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.red, width: 1),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 4),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _showPassword = !_showPassword;
                                });
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _handleForgotPassword,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(50, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              "Forgot Password?",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: charcoal.withOpacity(0.8),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Login button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: primaryGold, width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              foregroundColor: primaryGold,
                              backgroundColor: Colors.transparent,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
                                    ),
                                  )
                                : Text(
                                    "Log In",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Sign up link
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/signup');
                          },
                          child: Text.rich(
                            TextSpan(
                              text: "Don't have an account? ",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: charcoal,
                              ),
                              children: [
                                TextSpan(
                                  text: "Sign Up",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: primaryGold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 60),

                        Text(
                          "Terms of Service  •  Privacy Policy",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: grey.withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}