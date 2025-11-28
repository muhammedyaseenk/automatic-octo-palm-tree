import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/enterprise_auth_controller.dart';
import 'controllers/enterprise_match_controller.dart';
import 'core/secure_http_client.dart';

/// Enterprise Integration Hub for Aurum Matrimony Platform
/// This file demonstrates the complete integration of enterprise-grade controllers
/// with the existing application architecture while preserving all original code

class EnterpriseIntegrationHub extends StatefulWidget {
  @override
  _EnterpriseIntegrationHubState createState() => _EnterpriseIntegrationHubState();
}

class _EnterpriseIntegrationHubState extends State<EnterpriseIntegrationHub> {
  @override
  void initState() {
    super.initState();
    // Initialize enterprise systems
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeEnterpriseSystems();
    });
  }

  Future<void> _initializeEnterpriseSystems() async {
    final authController = context.read<EnterpriseAuthController>();
    final matchController = context.read<EnterpriseMatchController>();
    
    // Initialize authentication system
    await authController.initialize();
    // Initialize SecureHttpClient so enterprise services can attach tokens
    await SecureHttpClient.instance.initialize();
    
    // Initialize matching system if authenticated
    if (authController.isAuthenticated) {
      await matchController.initialize();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EnterpriseAuthController>(
      builder: (context, auth, child) {
        // Handle different authentication states
        switch (auth.state) {
          case EnterpriseAuthState.loading:
            return _buildLoadingScreen();
          
          case EnterpriseAuthState.unauthenticated:
            return EnterpriseLoginScreen();
          
          case EnterpriseAuthState.mfaRequired:
            return EnterpriseMFAScreen();
          
          case EnterpriseAuthState.authenticated:
            return EnterpriseMainScreen();
          
          case EnterpriseAuthState.suspended:
            return _buildSuspendedScreen();
          
          case EnterpriseAuthState.error:
            return _buildErrorScreen(auth.errorMessage ?? 'Unknown error');
          
          default:
            return _buildLoadingScreen();
        }
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initializing Aurum Matrimony...'),
          ],
        ),
      ),
    );
  }

  Widget _buildSuspendedScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.security, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('Account Suspended', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Please contact support for assistance.'),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.read<EnterpriseAuthController>().logout(),
              child: Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String error) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('Error', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.read<EnterpriseAuthController>().initialize(),
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Enterprise Login Screen with advanced security features
class EnterpriseLoginScreen extends StatefulWidget {
  @override
  _EnterpriseLoginScreenState createState() => _EnterpriseLoginScreenState();
}

class _EnterpriseLoginScreenState extends State<EnterpriseLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Aurum Matrimony'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo and branding
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.favorite, size: 64, color: Colors.red),
                      SizedBox(height: 16),
                      Text(
                        'Welcome to Aurum',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Premium Matrimony Platform',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 48),
                
                // Email field
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Email is required';
                    if (!value!.contains('@')) return 'Invalid email format';
                    return null;
                  },
                ),
                
                SizedBox(height: 16),
                
                // Password field
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Password is required';
                    return null;
                  },
                ),
                
                SizedBox(height: 16),
                
                // Remember me and forgot password
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) => setState(() => _rememberMe = value ?? false),
                    ),
                    Text('Remember me'),
                    Spacer(),
                    TextButton(
                      onPressed: _showForgotPasswordDialog,
                      child: Text('Forgot Password?'),
                    ),
                  ],
                ),
                
                SizedBox(height: 24),
                
                // Login button
                Consumer<EnterpriseAuthController>(
                  builder: (context, auth, child) {
                    return ElevatedButton(
                      onPressed: auth.state == EnterpriseAuthState.loading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: auth.state == EnterpriseAuthState.loading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text('Login', style: TextStyle(fontSize: 16)),
                    );
                  },
                ),
                
                SizedBox(height: 16),
                
                // Biometric login (if available)
                Consumer<EnterpriseAuthController>(
                  builder: (context, auth, child) {
                    if (!auth.biometricEnabled) return SizedBox.shrink();
                    
                    return OutlinedButton.icon(
                      onPressed: _handleBiometricLogin,
                      icon: Icon(Icons.fingerprint),
                      label: Text('Login with Biometric'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 24),
                
                // Register link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account? "),
                    TextButton(
                      onPressed: _showRegisterScreen,
                      child: Text('Register'),
                    ),
                  ],
                ),
                
                // Error display
                Consumer<EnterpriseAuthController>(
                  builder: (context, auth, child) {
                    if (auth.errorMessage == null) return SizedBox.shrink();
                    
                    return Container(
                      margin: EdgeInsets.only(top: 16),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        border: Border.all(color: Colors.red[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error, color: Colors.red),
                          SizedBox(width: 8),
                          Expanded(child: Text(auth.errorMessage!, style: TextStyle(color: Colors.red[700]))),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    final authController = context.read<EnterpriseAuthController>();
    final success = await authController.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    
    if (success) {
      // Login successful, navigation handled by consumer
    } else if (authController.state == EnterpriseAuthState.mfaRequired) {
      // MFA required, will be handled by main consumer
    }
  }

  Future<void> _handleBiometricLogin() async {
    final authController = context.read<EnterpriseAuthController>();
    await authController.authenticateWithBiometric();
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Forgot Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your email to receive password reset instructions.'),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle password reset
            },
            child: Text('Send Reset Link'),
          ),
        ],
      ),
    );
  }

  void _showRegisterScreen() {
    // Navigate to registration screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EnterpriseRegisterScreen()),
    );
  }
}

/// Enterprise MFA Screen
class EnterpriseMFAScreen extends StatefulWidget {
  @override
  _EnterpriseMFAScreenState createState() => _EnterpriseMFAScreenState();
}

class _EnterpriseMFAScreenState extends State<EnterpriseMFAScreen> {
  final _codeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Two-Factor Authentication')),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.security, size: 64, color: Colors.blue),
            SizedBox(height: 24),
            Text(
              'Enter Verification Code',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Please enter the 6-digit code from your authenticator app.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            SizedBox(height: 32),
            TextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, letterSpacing: 8),
              maxLength: 6,
              decoration: InputDecoration(
                hintText: '000000',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            SizedBox(height: 24),
            Consumer<EnterpriseAuthController>(
              builder: (context, auth, child) {
                return ElevatedButton(
                  onPressed: auth.state == EnterpriseAuthState.loading ? null : _verifyCode,
                  child: auth.state == EnterpriseAuthState.loading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Verify'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _verifyCode() async {
    final authController = context.read<EnterpriseAuthController>();
    await authController.verifyMFA(_codeController.text);
  }
}

/// Enterprise Main Screen with advanced features
class EnterpriseMainScreen extends StatefulWidget {
  @override
  _EnterpriseMainScreenState createState() => _EnterpriseMainScreenState();
}

class _EnterpriseMainScreenState extends State<EnterpriseMainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Aurum Matrimony'),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: _showAdvancedSearch,
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Profile'),
                  onTap: () => Navigator.pop(context),
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.security),
                  title: Text('Security'),
                  onTap: () => Navigator.pop(context),
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  onTap: () {
                    Navigator.pop(context);
                    context.read<EnterpriseAuthController>().logout();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          EnterpriseMatchesTab(),
          EnterpriseShortlistTab(),
          EnterpriseChatTab(),
          EnterpriseProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Matches'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Shortlist'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  void _showAdvancedSearch() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => EnterpriseAdvancedSearchSheet(),
    );
  }
}

/// Placeholder screens for demonstration
class EnterpriseMatchesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<EnterpriseMatchController>(
      builder: (context, matches, child) {
        if (matches.isLoading && matches.matches.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: matches.matches.length,
          itemBuilder: (context, index) {
            final match = matches.matches[index];
            return Card(
              margin: EdgeInsets.all(8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: match.profileImage != null 
                    ? NetworkImage(match.profileImage!) 
                    : null,
                  child: match.profileImage == null 
                    ? Text(match.firstName[0]) 
                    : null,
                ),
                title: Text(match.displayName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${match.age} years • ${match.occupation}'),
                    Text(match.location),
                    if (match.matchScore != null)
                      Text('Match: ${match.matchScore}%', 
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(
                    match.isShortlisted ? Icons.favorite : Icons.favorite_border,
                    color: match.isShortlisted ? Colors.red : null,
                  ),
                  onPressed: () async {
                    if (match.isShortlisted) {
                      await matches.removeFromShortlist(match.userId);
                    } else {
                      await matches.addToShortlist(match.userId);
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// Placeholder classes for other screens
class EnterpriseShortlistTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Text('Shortlist Tab'));
}

class EnterpriseChatTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Text('Chat Tab'));
}

class EnterpriseProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Text('Profile Tab'));
}

class EnterpriseRegisterScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Register')),
    body: Center(child: Text('Registration Screen')),
  );
}

class EnterpriseAdvancedSearchSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: MediaQuery.of(context).size.height * 0.8,
    child: Column(
      children: [
        AppBar(title: Text('Advanced Search'), automaticallyImplyLeading: false),
        Expanded(child: Center(child: Text('Advanced Search Filters'))),
      ],
    ),
  );
}

/// Enterprise App Provider Setup
class EnterpriseAurumApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Enterprise controllers
        ChangeNotifierProvider(create: (_) => EnterpriseAuthController()),
        ChangeNotifierProvider(create: (_) => EnterpriseMatchController()),
        
        // NOTE: Original controllers are preserved and can be used alongside
        // ChangeNotifierProvider(create: (_) => AuthController()), // Original auth controller
        // ChangeNotifierProvider(create: (_) => MatchController()), // Original match controller
      ],
      child: MaterialApp(
        title: 'Aurum Matrimony - Enterprise',
        theme: ThemeData(
          primarySwatch: Colors.red,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: EnterpriseIntegrationHub(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}