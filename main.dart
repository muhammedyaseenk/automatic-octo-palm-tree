import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'match_making/routes.dart';
import 'match_making/controllers/match_controller.dart';
import 'match_making/controllers/auth_controller.dart';
import 'match_making/controllers/notification_controller.dart';
import 'match_making/controllers/message_controller.dart';
import 'match_making/controllers/user_controller.dart';
import 'match_making/core/secure_http_client.dart';
import 'match_making/core/token_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load tokens from device storage into memory
  await TokenStore.instance.initialize();
  
  // 2. Validate tokens and cleanup expired/invalid ones (production safeguard)
  await TokenStore.instance.validateAndCleanup();
  
  // 3. Initialize HTTP client (reads from TokenStore)
  await SecureHttpClient.instance.initialize();
  
  // 4. Initialize auth controller for UI state
  final authController = AuthController();
  await authController.initialize();

  runApp(AurumApp(initialAuthController: authController));
}

class AurumApp extends StatelessWidget {
  final AuthController? initialAuthController;

  const AurumApp({super.key, this.initialAuthController});

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFFB48C4C);
    final backgroundLight = const Color(0xFFFCFCFC);
    final backgroundDark = const Color(0xFF1A1A1A);
    final textPrimaryLight = const Color(0xFF1A1A1A);
    final textPrimaryDark = const Color(0xFFFCFCFC);
    final textSecondaryLight = const Color(0xFF666666);
    final textSecondaryDark = const Color(0xFF999999);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => initialAuthController ?? AuthController()),
        ChangeNotifierProvider(create: (_) => MatchController()),
        ChangeNotifierProvider(create: (_) => NotificationController()),
        ChangeNotifierProvider(create: (_) => MessageController()),
        ChangeNotifierProvider(create: (_) => UserController()),
      ],
      child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aurum',

      // THEME
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: backgroundLight,
        primaryColor: primary,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: textPrimaryLight,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: textPrimaryLight,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.cormorantGaramond(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            color: textPrimaryLight,
          ),
          displayMedium: GoogleFonts.cormorantGaramond(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: textPrimaryLight,
          ),
          bodyLarge: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            color: textPrimaryLight,
          ),
          bodyMedium: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: textSecondaryLight,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimaryLight),
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundDark,
        primaryColor: primary,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: textPrimaryDark,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: textPrimaryDark,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.cormorantGaramond(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            color: textPrimaryDark,
          ),
          displayMedium: GoogleFonts.cormorantGaramond(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: textPrimaryDark,
          ),
          bodyLarge: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            color: textPrimaryDark,
          ),
          bodyMedium: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: textSecondaryDark,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimaryDark),
        ),
      ),

        // ROUTES
        // initialRoute: '/review', // Testing review
        initialRoute: '/', // Home
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}



