import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/emojione_monotone.dart';

// import 'signup_page.dart';
import '../core/secure_api_client.dart';
import '../core/credential_storage_service.dart';

class AurumLoginPage extends StatefulWidget {
  const AurumLoginPage({super.key});

  @override
  State<AurumLoginPage> createState() => _AurumLoginPageState();
}

class _AurumLoginPageState extends State<AurumLoginPage> {
  bool _showPassword = false;
  bool _isLoading = false;
  bool _rememberMe = false;
  bool _showAutoLoginPrompt = false;
  StoredCredentials? _storedCredentials;

  // Form controllers
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Credential storage
  final _credentialStorage = CredentialStorageService();

  // Client-side rate limiting
  int _loginAttempts = 0;
  DateTime? _lastAttempt;
  static const int maxAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 15);

  @override
  void initState() {
    super.initState();
    _loadSavedIdentifier();
    _checkForStoredCredentials();
  }

  /// Check if stored credentials exist and Remember Me is enabled
  Future<void> _checkForStoredCredentials() async {
    try {
      final credentials = await _credentialStorage.getStoredCredentials();
      if (credentials != null && mounted) {
        setState(() {
          _storedCredentials = credentials;
          _showAutoLoginPrompt = true;
          _rememberMe = true;
        });
      }
    } catch (e) {
      print('Error checking stored credentials: $e');
    }
  }

  /// Auto-login with stored credentials
  Future<void> _autoLogin() async {
    if (_storedCredentials == null) return;

    setState(() {
      _isLoading = true;
      _showAutoLoginPrompt = false;
    });

    try {
      final loginResult = await _authenticateUser(
        _storedCredentials!.phone,
        _storedCredentials!.password,
      );

      if (loginResult['success'] == true) {
        // Clear sensitive data
        _passwordController.clear();

        // Reset rate limiting on success
        _loginAttempts = 0;
        _lastAttempt = null;

        // Navigate to authenticated area
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } else {
        // Auto-login failed, show error and let user enter manually
        if (mounted) {
          _showSecurityDialog(
            'Auto-Login Failed',
            'Your saved credentials are no longer valid. Please log in again.\n\nError: ${loginResult['message']}',
          );
          // Clear invalid credentials
          await _credentialStorage.clearCredentials();
        }
      }
    } catch (e) {
      _showSecurityDialog(
        'Error',
        'Auto-login encountered an error: ${e.toString()}',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Dismiss auto-login prompt without logging in
  void _dismissAutoLoginPrompt() {
    setState(() {
      _showAutoLoginPrompt = false;
      _rememberMe = false;
    });
  }

  @override
  void dispose() {
    // Clear sensitive data from memory
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Load previously saved identifier (phone or email).
  Future<void> _loadSavedIdentifier() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('login_identifier');
      if (saved != null && saved.isNotEmpty) {
        _identifierController.text = saved;
      }
    } catch (_) {
      // Non-critical, ignore.
    }
  }

  /// Save identifier for future logins.
  Future<void> _saveIdentifier(String identifier) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('login_identifier', identifier);
    } catch (_) {
      // Non-critical, ignore.
    }
  }

  /// Validate phone or email. Returns null if valid, otherwise error string.
  String? _validateIdentifier(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone or email is required';
    }

    // final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}\$');
    // final phoneRegex = RegExp(r'^\+?[0-9]{7,15}\$');
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');


    // Accept either a valid email or a phone number with 7-15 digits (optional +)
    if (!emailRegex.hasMatch(value) && !phoneRegex.hasMatch(value)) {
      return 'Enter a valid phone number or email';
    }

    // Simple injection guard
    if (value.contains('<') || value.contains('>') || value.toLowerCase().contains('script')) {
      return 'Invalid input format';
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

  /// Simple in-memory rate limiting (client-side only).
  bool _isRateLimited() {
    if (_lastAttempt != null && _loginAttempts >= maxAttempts) {
      final timeSinceLastAttempt = DateTime.now().difference(_lastAttempt!);
      if (timeSinceLastAttempt < lockoutDuration) {
        return true;
      } else {
          // Reset after lockout.
        _loginAttempts = 0;
        _lastAttempt = null;
      }
    }
    return false;
  }

  Future<void> _handleLogin() async {
    // Rate limit check
    if (_isRateLimited()) {
      final remainingTime =
          lockoutDuration - DateTime.now().difference(_lastAttempt!);
      _showSecurityDialog(
        'Account Temporarily Locked',
        'Too many failed attempts. Please try again in ${remainingTime.inMinutes} minutes.',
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
      // Sanitize inputs
      final identifier = _identifierController.text.trim().toLowerCase();
      final password = _passwordController.text;

      // For enterprise security, we send the password over HTTPS
      // and let the backend handle hashing & verification.
      final loginResult = await _authenticateUser(identifier, password);

      if (loginResult['success'] == true) {
        // Save identifier for convenience
        await _saveIdentifier(identifier);

        // Save credentials if Remember Me is checked
        if (_rememberMe) {
          await _credentialStorage.saveCredentials(
            phone: identifier,
            password: password,
            rememberMe: true,
          );
        } else {
          // Clear stored credentials if Remember Me is unchecked
          await _credentialStorage.clearCredentials();
        }

        // Clear sensitive fields from memory
        _identifierController.clear();
        _passwordController.clear();

        // Reset rate limiting on success
        _loginAttempts = 0;
        _lastAttempt = null;

        // Navigate to authenticated area
        if (mounted) {
          // Ensure this route exists in your AppRouter
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } else {
        _loginAttempts++;
        _lastAttempt = DateTime.now();

        _showSecurityDialog(
          'Login Failed',
          loginResult['message'] ?? 'Invalid credentials',
        );
      }
    } catch (e) {
      _showSecurityDialog(
        'Error',
        'An unexpected error occurred. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Production authentication using BackendApiService and FastAPI backend.
  Future<Map<String, dynamic>> _authenticateUser(
    String identifier,
    String password,
  ) async {
    /*
      Backend contract (FastAPI):

      POST /api/v1/auth/login
      Body: {
        "phone": "<string>",         // primary identifier in backend
        "password": "<string>"       // raw password, hashed server-side (bcrypt/Argon2)
      }

      Response: {
        "access_token": "...",
        "refresh_token": "...",
        "token_type": "bearer",
        "user": { ...UserRead... }
      }
    */

    final apiService = SecureApiClient();

    // Decide what to send as `phone` — the backend expects `phone` as primary identifier.
    // If identifier looks like an email, still send as-is in `phone` (backend accepts string),
    // but prefer phone format when possible. This keeps compatibility while moving to phone-first.
    final phoneValue = identifier;

    final response = await apiService.post(
      '/auth/login',
      body: {
        'phone': phoneValue,
        'password': password,
      },
    );

    if (response.success) {
      final data = response.data;

      await apiService.saveTokens(
        data['access_token'],
        data['refresh_token'],
      );

      return {
        'success': true,
        'message': 'Login successful',
        'user': data['user'],
      };
    } else {
      return {
        'success': false,
        'message': response.error ?? 'Authentication failed',
      };
    }
  }

  Future<void> _handleForgotPassword() async {
    if (_identifierController.text.isEmpty) {
      _showSecurityDialog(
        'Phone/Email Required',
        'Please enter your phone number or email address first.',
      );
      return;
    }

    final identifier = _identifierController.text.trim().toLowerCase();
    if (_validateIdentifier(identifier) != null) {
      _showSecurityDialog(
        'Invalid Input',
        'Please enter a valid phone number or email address.',
      );
      return;
    }

    // **TODO: Wire this to /auth/forgot-password endpoint via BackendApiService**//
    _showSecurityDialog(
      'Password Reset',
      'If an account exists with this email, you will receive password reset instructions.',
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

    // If showing auto-login prompt, show only that (don't show main form)
    if (_showAutoLoginPrompt && _storedCredentials != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: _buildAutoLoginPrompt(),
        ),
      );
    }

    // Otherwise, show the normal login form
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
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

                        // Phone or Email field
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Phone or Email",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: charcoal,
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: _identifierController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          enableSuggestions: false,
                          validator: _validateIdentifier,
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
                              borderSide:
                                  BorderSide(color: primaryGold, width: 2),
                            ),
                            errorBorder: const UnderlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.red, width: 1),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 4,
                            ),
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
                              borderSide:
                                  BorderSide(color: primaryGold, width: 2),
                            ),
                            errorBorder: const UnderlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.red, width: 1),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 4,
                            ),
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

                        // Remember Me checkbox and Forgot Password link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (value) {
                                    setState(() {
                                      _rememberMe = value ?? false;
                                    });
                                  },
                                  activeColor: primaryGold,
                                  side: BorderSide(
                                    color: _rememberMe ? primaryGold : grey,
                                    width: 1.5,
                                  ),
                                ),
                                Text(
                                  "Remember Me",
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: charcoal,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: _handleForgotPassword,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(50, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                "Forgot Password?",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: charcoal.withOpacity(0.8),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Login button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: primaryGold,
                                width: 1.5,
                              ),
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
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        primaryGold,
                                      ),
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

  /// Build auto-login prompt dialog
  Widget _buildAutoLoginPrompt() {
    const Color primaryGold = Color(0xFFD4AF37);
    const Color charcoal = Color(0xFF282828);
    const Color grey = Color(0xFFB0B0B0);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.security,
                color: primaryGold,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                "Welcome Back!",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: charcoal,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "We found saved login credentials for:",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: charcoal.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: primaryGold.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  _storedCredentials?.phone ?? 'Unknown',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: charcoal,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Would you like to log in automatically?",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: charcoal,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Cancel button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _dismissAutoLoginPrompt,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: grey,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        foregroundColor: charcoal,
                      ),
                      child: Text(
                        "Use Different Account",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Auto-login button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _autoLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGold,
                        foregroundColor: charcoal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              "Log In",
                              style: GoogleFonts.poppins(
                                fontSize: 12,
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
}